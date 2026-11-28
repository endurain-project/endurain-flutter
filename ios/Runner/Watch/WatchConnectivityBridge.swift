import Foundation
import WatchConnectivity
import os

/// Phone end of the link to the Endurain Apple Watch app.
///
/// Activated at launch, before the Flutter engine, because WatchConnectivity
/// delivers queued transfers as soon as the session activates and drops the
/// received file once the delegate call returns. Every session the watch
/// sends is therefore moved into a durable inbox first; Dart drains the inbox
/// whenever it runs and acknowledges what it stored, and only then is the
/// watch told it may delete its copy.
///
/// The phone's settings go the other way as the application context, which
/// the watch receives even when its app is not running.
///
/// WatchConnectivity calls the delegate on a background queue, Dart's
/// acknowledgements and settings arrive on an I/O queue, and the Flutter
/// callbacks run on the main actor. The bridge is `Sendable`: the callbacks
/// are main-actor state, the inbox locks itself, and the queued
/// acknowledgements and settings are only read and written under
/// [acknowledgementLock] and [settingsLock].
final class WatchConnectivityBridge: NSObject, WCSessionDelegate, Sendable {
    private static let log = AppLogger.make(category: "WatchConnectivityBridge")

    static let shared = WatchConnectivityBridge()

    /// Largest watch session file read into memory. A workout point is about
    /// 220 bytes of JSON at one fix per second, so this holds about 40 hours;
    /// anything bigger is not a session the watch app writes.
    static let maxHandoffBytes = 32 * 1024 * 1024

    /// Sessions received from the watch and not yet acknowledged by Dart.
    let inbox: HandoffFileStore

    /// Called after a session Dart can read lands in the inbox.
    @MainActor var onHandoffReceived: (@MainActor () -> Void)?

    /// Called with the new `WatchLinkStatus` name.
    @MainActor var onLinkStatusChanged: (@MainActor (String) -> Void)?

    // `UserDefaults` is documented as thread-safe ("you can use the same
    // object in multiple threads or tasks simultaneously") but is not marked
    // Sendable. Its read-modify-write sequences here run under the lock.
    nonisolated(unsafe) private let defaults: UserDefaults
    private static let pendingAcknowledgementsKey = "endurain.watch.pending_acknowledgements"
    private let acknowledgementLock = NSLock()
    private static let pendingSettingsKey = "endurain.watch.pending_settings"
    private let settingsLock = NSLock()

    init(
        inbox: HandoffFileStore = HandoffFileStore(directory: WatchConnectivityBridge.defaultInboxDirectory()),
        defaults: UserDefaults = .standard
    ) {
        self.inbox = inbox
        self.defaults = defaults
        super.init()
    }

    static func defaultInboxDirectory() -> URL {
        return WatchStorage.applicationSupportDirectory
            .appendingPathComponent("watch_inbox", isDirectory: true)
    }

    func activate() {
        guard WCSession.isSupported() else {
            return
        }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    var linkStatus: String {
        guard WCSession.isSupported() else {
            return WatchLinkState.status(
                isSupported: false,
                isActivated: false,
                isPaired: false,
                isWatchAppInstalled: false,
                isReachable: false
            )
        }
        let session = WCSession.default
        return WatchLinkState.status(
            isSupported: true,
            isActivated: session.activationState == .activated,
            isPaired: session.isPaired,
            isWatchAppInstalled: session.isWatchAppInstalled,
            isReachable: session.isReachable
        )
    }

    /// Drops [sessionId] from the inbox and tells the watch it may delete its
    /// copy. The acknowledgement is queued durably and sent once the session
    /// is usable, so it survives the phone app being closed in between.
    func acknowledge(sessionId: String) {
        inbox.remove(sessionId)
        acknowledgementLock.lock()
        var pending = pendingAcknowledgements()
        if !pending.contains(sessionId) {
            pending.append(sessionId)
        }
        defaults.set(pending, forKey: Self.pendingAcknowledgementsKey)
        acknowledgementLock.unlock()
        flushAcknowledgements()
    }

    func pendingAcknowledgements() -> [String] {
        return defaults.stringArray(forKey: Self.pendingAcknowledgementsKey) ?? []
    }

    /// Hands queued acknowledgements to WatchConnectivity, which keeps
    /// user-info transfers queued across launches until the watch gets them.
    func flushAcknowledgements() {
        guard WCSession.isSupported() else {
            return
        }
        let session = WCSession.default
        guard session.activationState == .activated,
              session.isPaired,
              session.isWatchAppInstalled
        else {
            return
        }
        transferPendingAcknowledgements { sessionId in
            session.transferUserInfo(WatchProtocol.acknowledgement(sessionId: sessionId))
        }
    }

    /// Passes each queued acknowledgement to [transfer] and only then drops
    /// it from the queue, so one that was never handed over (the app killed
    /// mid-way) is sent on the next flush. A duplicate is harmless: the watch
    /// ignores an acknowledgement for a session it no longer has.
    func transferPendingAcknowledgements(_ transfer: (String) -> Void) {
        acknowledgementLock.lock()
        defer { acknowledgementLock.unlock() }
        var transferred = Set<String>()
        for sessionId in pendingAcknowledgements() {
            transfer(sessionId)
            transferred.insert(sessionId)
        }
        guard !transferred.isEmpty else {
            return
        }
        let remaining = pendingAcknowledgements().filter { !transferred.contains($0) }
        if remaining.isEmpty {
            defaults.removeObject(forKey: Self.pendingAcknowledgementsKey)
        } else {
            defaults.set(remaining, forKey: Self.pendingAcknowledgementsKey)
        }
    }

    /// Sends [settings] to the watch as its application context. The latest
    /// value is queued durably and sent once the session is usable, like an
    /// acknowledgement.
    func publishSettings(_ settings: WatchAutoPauseSettings) {
        settingsLock.lock()
        defaults.set(WatchProtocol.settingsContext(settings), forKey: Self.pendingSettingsKey)
        settingsLock.unlock()
        flushSettings()
    }

    /// The setting queued for the watch, or nil when it has none.
    func pendingSettings() -> WatchAutoPauseSettings? {
        return defaults.dictionary(forKey: Self.pendingSettingsKey)
            .flatMap(WatchProtocol.autoPauseSettings(in:))
    }

    /// Hands the queued setting to WatchConnectivity, which delivers the
    /// latest application context to the watch even when its app is not
    /// running.
    func flushSettings() {
        guard WCSession.isSupported() else {
            return
        }
        let session = WCSession.default
        guard session.activationState == .activated,
              session.isPaired,
              session.isWatchAppInstalled
        else {
            return
        }
        transferPendingSettings { context in
            try session.updateApplicationContext(context)
        }
    }

    /// Passes the queued settings context to [transfer] and drops it once
    /// handed over. One [transfer] refuses stays queued for the next flush.
    func transferPendingSettings(_ transfer: ([String: Any]) throws -> Void) {
        settingsLock.lock()
        defer { settingsLock.unlock() }
        guard let context = defaults.dictionary(forKey: Self.pendingSettingsKey) else {
            return
        }
        do {
            try transfer(context)
            defaults.removeObject(forKey: Self.pendingSettingsKey)
        } catch {
            Self.log.error("Could not send the settings to the watch: \(error.localizedDescription, privacy: .private)")
        }
    }

    /// What happened to a file received from the watch.
    enum ReceiveOutcome: Equatable {
        /// Stored in the inbox for Dart.
        case stored
        /// Written by a newer watch app. Neither stored nor acknowledged, so
        /// the watch keeps it and sends it again until an updated app here
        /// can read it.
        case deferred
        /// Not stored: unreadable, too large, or without a session id.
        case dropped
    }

    /// Moves a received file into the inbox.
    @discardableResult
    func storeReceivedHandoff(fileURL: URL, metadata: [String: Any]?) -> ReceiveOutcome {
        guard let data = Self.readHandoff(at: fileURL) else {
            return .dropped
        }
        guard WatchProtocol.isSupported(version: metadata?[WatchProtocol.keyVersion]),
              Self.isReadableVersion(data)
        else {
            Self.log.notice("Left a session from a newer watch app on the watch")
            return .deferred
        }
        guard let sessionId = Self.sessionId(metadata: metadata, data: data) else {
            Self.log.error("Dropped a session without an id")
            return .dropped
        }
        do {
            try inbox.save(data, sessionId: sessionId)
            return .stored
        } catch {
            Self.log.error("Could not store a received session: \(error.localizedDescription, privacy: .private)")
            return .dropped
        }
    }

    /// The file's contents, or nil when it cannot be read or is larger than
    /// [maxHandoffBytes]. Reads at most one byte past the limit, so an
    /// oversized file is never loaded whole.
    static func readHandoff(at fileURL: URL, maxBytes: Int = maxHandoffBytes) -> Data? {
        do {
            let handle = try FileHandle(forReadingFrom: fileURL)
            defer { try? handle.close() }
            let data = try handle.read(upToCount: maxBytes + 1) ?? Data()
            guard data.count <= maxBytes else {
                Self.log.error("Dropped a received session over the size limit")
                return nil
            }
            return data
        } catch {
            Self.log.error("Could not read a received session: \(error.localizedDescription, privacy: .private)")
            return nil
        }
    }

    /// Whether the envelope in [data] is of a version this app can read. An
    /// unparseable envelope counts as readable, so Dart sees (and reports) it.
    static func isReadableVersion(_ data: Data) -> Bool {
        guard let object = try? JSONSerialization.jsonObject(with: data),
              let envelope = object as? [String: Any]
        else {
            return true
        }
        return WatchProtocol.isSupported(version: envelope[WatchProtocol.keyVersion])
    }

    /// The session id from the transfer metadata, or from the envelope itself.
    static func sessionId(metadata: [String: Any]?, data: Data) -> String? {
        if let id = metadata?[WatchProtocol.keySessionId] as? String, !id.isEmpty {
            return id
        }
        guard let object = try? JSONSerialization.jsonObject(with: data),
              let envelope = object as? [String: Any],
              let session = envelope["session"] as? [String: Any],
              let id = session["localSessionId"] as? String,
              !id.isEmpty
        else {
            return nil
        }
        return id
    }

    // MARK: - WCSessionDelegate

    func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        flushAcknowledgements()
        flushSettings()
        notifyLinkStatus()
    }

    func sessionDidBecomeInactive(_ session: WCSession) {
        notifyLinkStatus()
    }

    func sessionDidDeactivate(_ session: WCSession) {
        // The user switched to another watch: activate again for the new one.
        WCSession.default.activate()
    }

    func sessionWatchStateDidChange(_ session: WCSession) {
        flushAcknowledgements()
        flushSettings()
        notifyLinkStatus()
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        notifyLinkStatus()
    }

    func session(_ session: WCSession, didReceive file: WCSessionFile) {
        // The file is deleted when this returns, so it is stored synchronously.
        guard storeReceivedHandoff(fileURL: file.fileURL, metadata: file.metadata) == .stored else {
            return
        }
        Task { @MainActor [weak self] in
            self?.onHandoffReceived?()
        }
    }

    // MARK: - Private

    private func notifyLinkStatus() {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.onLinkStatusChanged?(self.linkStatus)
        }
    }
}
