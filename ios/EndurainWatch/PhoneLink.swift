import Foundation
import Observation
import WatchConnectivity

/// Watch end of the link to the Endurain iPhone app.
///
/// Every finished workout is kept in a durable outbox and sent with
/// `WCSession.transferFile`, which the system delivers in the background even
/// when the phone is out of range at the time. A delivered workout stays in
/// the outbox until the phone confirms Endurain stored it, so a session the
/// phone cannot store yet (for example one it could not read) is never lost
/// on the watch. A delivered workout still unconfirmed after
/// [redeliveryDelay] is sent again, because the phone may have failed to keep
/// the file it received. A workout the phone never confirms is resent with an
/// exponential backoff (doubling up to [maxRedeliveryDelay]) rather than at a
/// fixed rate, and dropped [retention] after it was saved, as on Wear OS; by
/// then the phone has long had its own copy.
///
/// The phone's auto-pause setting arrives as the application context, also
/// while the app is not running, and is kept in `UserDefaults` for the next
/// workout to start with, with the phone's split of each activity type, its
/// favorite activity types and the account signed in on the phone. The units
/// the phone app shows arrive with it and go to the `WorkoutGlance`.
///
/// Main-actor isolated for SwiftUI. WatchConnectivity calls the delegate on a
/// background queue, so the delegate methods and the transfer logic are
/// nonisolated: they only touch `WCSession`, the self-locking outbox and
/// `UserDefaults`.
@MainActor
@Observable
final class PhoneLink: NSObject, WCSessionDelegate {
    static let shared = PhoneLink()

    /// How long a delivered workout waits for the phone's confirmation
    /// before it is sent again. Doubles with every further unconfirmed
    /// delivery, up to [maxRedeliveryDelay].
    nonisolated static let redeliveryDelay: TimeInterval = 10 * 60

    /// Longest wait between two deliveries of an unconfirmed workout.
    nonisolated static let maxRedeliveryDelay: TimeInterval = 24 * 60 * 60

    /// A failed transfer is retried after this long, or sooner when the phone
    /// becomes reachable.
    nonisolated static let retryDelay: TimeInterval = 60

    /// How long an unconfirmed workout is kept (`RETENTION_MILLIS` in the
    /// Wear OS `PhoneLink`).
    nonisolated static let retention: TimeInterval = 90 * 24 * 60 * 60

    /// Workouts not yet confirmed by the phone.
    private(set) var waitingCount = 0

    /// The four activity types the start screen lists first: the phone's
    /// favorites as last received (`WatchProtocol.keyFavoriteActivityTypes`),
    /// or `WatchActivityType.defaultFavorites` before the phone has sent them.
    private(set) var favoriteActivityTypes: [WatchActivityType]

    @ObservationIgnored nonisolated let outbox: HandoffFileStore
    /// Shows the waiting count in the complications.
    @ObservationIgnored nonisolated private let glance: WorkoutGlanceStore

    // `UserDefaults` is documented as thread-safe but is not marked Sendable.
    @ObservationIgnored nonisolated(unsafe) private let defaults: UserDefaults
    nonisolated private static let autoPauseSettingsKey = "autoPauseSettings"

    init(
        outbox: HandoffFileStore = HandoffFileStore(directory: PhoneLink.defaultOutboxDirectory()),
        defaults: UserDefaults = .standard,
        glance: WorkoutGlanceStore = .shared
    ) {
        self.outbox = outbox
        self.defaults = defaults
        self.glance = glance
        favoriteActivityTypes = WatchActivityType.favorites(
            payload: Self.storedSettings(in: defaults)?.favoriteActivityTypes
        )
        super.init()
    }

    /// The phone's auto-pause setting as last received, or
    /// `WatchAutoPauseSettings.disabled` before the phone has sent one.
    nonisolated var autoPauseSettings: WatchAutoPauseSettings {
        return defaults.dictionary(forKey: Self.autoPauseSettingsKey)
            .flatMap(WatchProtocol.autoPauseSettings(in:))
            ?? .disabled
    }

    /// The phone's split of each activity type as last received
    /// (`WatchProtocol.keySplitIntervals`), or nil before the phone has sent
    /// them.
    nonisolated var splitIntervals: String? {
        return Self.storedSettings(in: defaults)?.splitIntervals
    }

    /// The account signed in on the phone as last received, or nil while none
    /// is or before the phone has said.
    nonisolated var account: WatchAccount? {
        return Self.storedSettings(in: defaults)?.account
    }

    /// The settings last received, or nil before the phone has sent any.
    nonisolated private static func storedSettings(in defaults: UserDefaults) -> WatchSettings? {
        return defaults.dictionary(forKey: autoPauseSettingsKey).flatMap(WatchProtocol.settings(in:))
    }

    /// Keeps the settings in a received application context. One that cannot
    /// be read (from a newer phone app, or without the setting) leaves the
    /// previous settings in place, and one without units the previous units.
    /// The favorites go to the start screen, and the units to the glance,
    /// which the widgets read as well, from the main actor like every other
    /// glance write.
    nonisolated func receive(applicationContext: [String: Any]) {
        guard let settings = WatchProtocol.settings(in: applicationContext) else {
            return
        }
        defaults.set(WatchProtocol.settingsContext(settings), forKey: Self.autoPauseSettingsKey)
        let favorites = WatchActivityType.favorites(payload: settings.favoriteActivityTypes)
        let usesMiles = settings.measurementSystem.map { $0 == WatchProtocol.measurementSystemImperial }
        Task { @MainActor [weak self, glance] in
            self?.favoriteActivityTypes = favorites
            if let usesMiles {
                glance.saveUsesMiles(usesMiles)
            }
        }
    }

    nonisolated static func defaultOutboxDirectory() -> URL {
        return WatchStorage.applicationSupportDirectory
            .appendingPathComponent("watch_outbox", isDirectory: true)
    }

    func activate() {
        refreshWaitingCount()
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    /// Keeps [data] in the outbox and starts sending it. Nonisolated, so the
    /// write runs where the caller is: the workout manager's writer queue.
    nonisolated func enqueue(_ data: Data, sessionId: String) throws {
        try outbox.save(data, sessionId: sessionId)
        refreshWaitingCount()
        sendPending()
    }

    /// Starts a transfer for every workout not yet delivered, or delivered
    /// but unconfirmed past its backoff (see [redeliveryDelay]), and not
    /// already on its way.
    nonisolated func sendPending() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        let inFlight = Set(session.outstandingFileTransfers.compactMap { transfer in
            transfer.file.metadata?[WatchProtocol.keySessionId] as? String
        })
        let entries = outbox.entriesToTransfer(
            baseDelay: Self.redeliveryDelay,
            maxDelay: Self.maxRedeliveryDelay
        )
        for entry in entries where !inFlight.contains(entry.sessionId) {
            session.transferFile(
                entry.url,
                metadata: WatchProtocol.handoffMetadata(sessionId: entry.sessionId)
            )
        }
        refreshWaitingCount()
    }

    /// Drops the workouts saved more than [retention] before [now], and
    /// stops any transfer of them still on its way. Called once the session
    /// is active at launch, as Wear OS prunes its outbox at launch.
    nonisolated func pruneExpired(now: Date = Date()) {
        let expired = Set(outbox.pruneSavedBefore(now.addingTimeInterval(-Self.retention)))
        guard !expired.isEmpty else { return }
        if WCSession.isSupported(), WCSession.default.activationState == .activated {
            for transfer in WCSession.default.outstandingFileTransfers {
                if let sessionId = transfer.file.metadata?[WatchProtocol.keySessionId] as? String,
                   expired.contains(sessionId) {
                    transfer.cancel()
                }
            }
        }
        refreshWaitingCount()
    }

    nonisolated private func refreshWaitingCount() {
        let count = ((try? outbox.entries()) ?? []).count
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.waitingCount = count
            self.glance.saveWaitingCount(count)
        }
    }

    // MARK: - WCSessionDelegate

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        // Picks up a context that arrived while this app was not running.
        receive(applicationContext: session.receivedApplicationContext)
        pruneExpired()
        sendPending()
    }

    nonisolated func session(
        _ session: WCSession,
        didReceiveApplicationContext applicationContext: [String: Any]
    ) {
        receive(applicationContext: applicationContext)
    }

    nonisolated func session(
        _ session: WCSession,
        didFinish fileTransfer: WCSessionFileTransfer,
        error: Error?
    ) {
        guard let sessionId = fileTransfer.file.metadata?[WatchProtocol.keySessionId] as? String else {
            return
        }
        if error == nil {
            outbox.markDelivered(sessionId)
            refreshWaitingCount()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.retryDelay) { [weak self] in
                self?.sendPending()
            }
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let sessionId = WatchProtocol.acknowledgedSessionId(in: userInfo) else {
            return
        }
        outbox.remove(sessionId)
        refreshWaitingCount()
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        if session.isReachable {
            sendPending()
        }
    }
}
