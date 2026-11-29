import Foundation
import CoreLocation

/// CoreLocation-backed recorder that persists points to the native active store
/// before notifying Flutter.
///
/// Mirrors the Android `ActivityRecorderService` collection loop. Fixes come
/// from a `LiveLocationSource` (`CLLocationUpdate.liveUpdates(.fitness)` held
/// with a background activity session), which keeps delivering after the app
/// is backgrounded and resumes the app after iOS terminates it. The location
/// manager is kept only for the authorization status and its change callback.
/// Segment policy matches the Dart recorder: a new segment starts after a
/// pause/resume boundary or a large time gap between fixes. Coordinates are
/// never written to diagnostics.
///
/// **External sensors are owned by Dart on this platform.** Unlike Android —
/// where the foreground service takes over the BLE connection because a
/// backgrounded Dart isolate cannot hold one reliably — iOS keeps the
/// `universal_ble` connection alive through the `bluetooth-central` background
/// mode. `ActivityRecordingService` persists readings in the native sensor log
/// and stamps them onto points when draining, and `hrDeviceId`/`powerDeviceId`/`cadenceDeviceId`
/// are never sent to this recorder. Points written here leave power and
/// cadence nil by design; do not add a second CoreBluetooth connection here
/// without first removing the Dart-side one, or the two will fight over the
/// same peripheral's notifications.
///
/// Heart rate is the exception: on iOS 26+ `HealthKitHeartRateMonitor` fills
/// it from HealthKit (e.g. AirPods Pro 3), and a BLE reading stamped by Dart
/// still takes priority.
///
/// The fix rules live in `LocationFixPolicy` and `TrackSegmenter`, and spoken
/// progress in `ActivityAnnouncementController`.
@MainActor
final class CoreLocationActivityRecorder:
    NSObject,
    @preconcurrency CLLocationManagerDelegate {
    let store: ActiveActivityStore
    private let manager: CLLocationManager
    private let locationSource: LiveLocationSource
    let announcements: ActivityAnnouncementController
    private let heartRateMonitor: HealthKitHeartRateMonitor

    var segmenter = TrackSegmenter()
    private var isCollecting = false
    /// When the current active period started collecting; fixes older than
    /// this are cached positions, not part of the recording.
    private var collectionStartedAtMillis: Int64 = 0
    /// Whether no fix has been accepted since the collection (re)started.
    private var awaitingFirstFix = true
    var autoPauseDetector: MovementAutoPauseDetector?
    /// The pending auto-pause while the device is stationary and Core
    /// Location has stopped delivering fixes.
    var stationaryAutoPauseTask: Task<Void, Never>?
    /// Whether the last update of the stream said the device is stationary.
    /// No further update follows until it moves, so a reset of the
    /// auto-pause detector has to schedule the stationary auto-pause again.
    private var isStationary = false
    /// Whether fixes closer than `LocationFixPolicy.distanceFilterMeters` to
    /// the last stored one are dropped (auto-pause off).
    private var usesDistanceFilter = true
    /// The fix of the last point stored in this collection, for the distance
    /// filter.
    private var lastStoredLocation: CLLocation?
    private var nextPointOffset = 0
    private var didRequestFullAccuracy = false

    /// Key of the purpose string under
    /// `NSLocationTemporaryUsageDescriptionDictionary` in Info.plist.
    static let fullAccuracyPurposeKey = "EndurainActivityRecording"

    init(
        store: ActiveActivityStore,
        manager: CLLocationManager = CLLocationManager(),
        locationSource: LiveLocationSource? = nil,
        heartRateMonitor: HealthKitHeartRateMonitor? = nil
    ) {
        self.store = store
        self.manager = manager
        self.locationSource = locationSource ?? CoreLocationLiveUpdates()
        self.announcements = ActivityAnnouncementController(store: store)
        self.heartRateMonitor = heartRateMonitor ?? HealthKitHeartRateMonitor()
        super.init()
        announcements.isCollecting = { [weak self] in self?.isCollecting ?? false }
        // HealthKit readings join the sensor log so Dart matches the nearest
        // reading to each point and can show it live while standing still.
        self.heartRateMonitor.onSample = { [weak self] bpm, date in
            guard let self,
                  let sessionId = self.store.loadSession()?.localSessionId else {
                return
            }
            try? self.store.appendSensorSample(
                RecordedSensorSampleData(
                    kind: "heartRate",
                    timestamp: IsoTime.format(date),
                    value: bpm
                ),
                localSessionId: sessionId
            )
        }
        manager.delegate = self
    }

    /// Starts (or resumes) location collection. Restores the last persisted
    /// point timestamp so gap-based segmentation survives an app restart.
    /// Returns false and emits a typed failure when location use is denied
    /// or approximate only.
    @discardableResult
    func startCollection() -> Bool {
        if isCollecting {
            return true
        }
        let status = currentAuthorizationStatus()
        switch status {
        case .denied, .restricted:
            ActivityRecorderCoordinator.shared.emitFailed(
                ActivityRecorderCoordinator.reasonPermissionLost
            )
            return false
        case .notDetermined:
            // When In Use is enough: the background activity session keeps
            // updates coming with the screen locked. Let the user retry once
            // the prompt is answered.
            manager.requestWhenInUseAuthorization()
            ActivityRecorderCoordinator.shared.emitFailed(
                ActivityRecorderCoordinator.reasonPermissionLost
            )
            return false
        default:
            break
        }
        if manager.accuracyAuthorization == .reducedAccuracy {
            // Approximate fixes all fail `LocationFixPolicy`'s accuracy gate,
            // so the recording would have no route. Ask for precise location
            // and let the user retry once the prompt is answered.
            requestFullAccuracyIfNeeded()
            ActivityRecorderCoordinator.shared.emitFailed(
                ActivityRecorderCoordinator.reasonPrecisionRequired
            )
            return false
        }

        announcements.restore()
        segmenter.lastPointEpochMillis = IsoTime.toEpochMillis(store.lastPoint()?.timestamp)
        let session = store.loadSession()
        usesDistanceFilter = session?.autoPauseEnabled != true
        lastStoredLocation = nil
        isStationary = false
        let nowMillis = LocationFixPolicy.nowMillis()
        autoPauseDetector = MovementAutoPauseDetector(config: MovementAutoPauseConfig(
            enabled: session?.autoPauseEnabled ?? false,
            pauseDelayMillis: Int64((session?.autoPauseDelaySeconds ?? ActiveActivitySessionData.defaultAutoPauseDelaySeconds)) * 1000
        ))
        // Anchor stillness to this collection (re)start, not the last stored
        // point: that point can predate a manual pause, which would let the
        // first slow fix auto-pause immediately.
        autoPauseDetector?.reset(movementAtMillis: nowMillis)
        markCollectionStarted(atMillis: nowMillis)
        nextPointOffset = store.pointCount()
        locationSource.start { [weak self] update in
            self?.handleUpdate(update)
        }
        heartRateMonitor.start(activityType: session?.activityType ?? "other")
        isCollecting = true
        announcements.scheduleNextTimeAnnouncement()
        return true
    }

    /// When the user turned Precise Location off, asks once per launch to
    /// turn it on for now; recording refuses to start until it is on.
    private func requestFullAccuracyIfNeeded() {
        guard !didRequestFullAccuracy else { return }
        didRequestFullAccuracy = manager.requestPreciseLocationIfNeeded(
            purposeKey: Self.fullAccuracyPurposeKey
        )
    }

    /// Re-arms collection after the process was relaunched (for example by
    /// iOS to resume the live location updates of a background activity
    /// session) while a recording session that needs location monitoring is
    /// still active on disk.
    ///
    /// Returns `true` when a recording was resumed. Called from `AppDelegate`
    /// on every launch, independent of the Flutter engine: scene-based apps
    /// cannot rely on the `.location` launch option. Idempotent, and a no-op
    /// without such a session or while already collecting; a later Dart
    /// `recover` then reports the live session without restarting it.
    @discardableResult
    func resumeAfterRelaunch() -> Bool {
        guard !isCollecting else {
            return false
        }
        guard
            let session = store.loadSession(),
            session.requiresLocationMonitoring
        else {
            return false
        }
        return recoverActiveSession()?.requiresLocationMonitoring == true
            && isCollecting
    }

    func recoverActiveSession() -> ActiveActivitySessionData? {
        guard let session = store.loadSession() else {
            return nil
        }
        if session.status == ActiveActivitySessionData.statusFailed {
            let paused = session.copyWith(
                status: ActiveActivitySessionData.statusPaused,
                pausedAt: .some(IsoTime.nowUtc()),
                endedAt: .some(nil)
            )
            guard store.saveSession(paused) else {
                return session
            }
            stopCollection()
            return paused
        }
        guard session.requiresLocationMonitoring, !isCollecting else {
            return session
        }
        let recovered = SessionTiming.afterInterruption(
            session,
            lastPointMillis: IsoTime.toEpochMillis(store.lastPoint()?.timestamp),
            nowMillis: LocationFixPolicy.nowMillis()
        )
        guard store.saveSession(recovered) else {
            return session.copyWith(status: ActiveActivitySessionData.statusFailed)
        }
        segmenter.resumedFromPause = recovered.status == ActiveActivitySessionData.statusRecording
            && store.lastPoint() != nil
        if !startCollection() {
            let paused = recovered.copyWith(
                status: ActiveActivitySessionData.statusPaused,
                pausedAt: .some(IsoTime.nowUtc())
            )
            store.saveSession(paused)
            return paused
        }
        return recovered
    }

    func stopCollection() {
        announcements.flush()
        announcements.cancelTimeAnnouncement()
        cancelStationaryAutoPause()
        isStationary = false
        locationSource.stop()
        heartRateMonitor.stop()
        AudioAnnouncer.shared.stop()
        isCollecting = false
        // A manual pause reaches here and must stop monitoring movement
        // entirely, so a manually paused recording can never auto-resume;
        // `startCollection` always rebuilds a fresh detector for the next
        // active period.
        autoPauseDetector = nil
    }

    func stopAfterPersistenceFailure() {
        stopCollection()
        persistFailure()
        ActivityRecorderCoordinator.shared.emitFailed(
            ActivityRecorderCoordinator.reasonPersistenceFailed
        )
    }

    /// Whether a time-based announcement is scheduled. Exposed for tests.
    var isTimeAnnouncementScheduled: Bool {
        return announcements.isTimeAnnouncementScheduled
    }

    /// Resumes collection after a manual resume, from either a manual pause
    /// (collection stopped) or an automatic one (still collecting). The next
    /// fix opens a new segment, matching the Dart segment policy.
    ///
    /// While auto-paused, Core Location never stopped, so `startCollection`
    /// alone would be a no-op: the detector would keep its pre-pause movement
    /// history and auto-pause again on the next fix, and the time
    /// announcements cancelled by the auto-pause would never be rescheduled.
    @discardableResult
    func resumeCollection(nowMillis: Int64) -> Bool {
        segmenter.resumedFromPause = true
        guard isCollecting else {
            return startCollection()
        }
        cancelStationaryAutoPause()
        autoPauseDetector?.reset(movementAtMillis: nowMillis)
        markCollectionStarted(atMillis: nowMillis)
        if isStationary {
            scheduleStationaryAutoPause()
        }
        announcements.scheduleNextTimeAnnouncement()
        return true
    }

    private func markCollectionStarted(atMillis millis: Int64) {
        collectionStartedAtMillis = millis
        awaitingFirstFix = true
    }

    // MARK: - Location updates

    /// Takes one update from the location stream. Updates that arrive after
    /// collection stopped are dropped.
    func handleUpdate(_ update: LiveLocationUpdate) {
        guard isCollecting else {
            return
        }
        if let location = update.location {
            if !update.isStationary {
                applyOverdueStationaryAutoPause(
                    atMillis: LocationFixPolicy.effectiveMillis(location)
                )
            }
            handleLocationFix(location)
        }
        guard isCollecting else {
            // A failure while storing the fix stopped collection.
            return
        }
        isStationary = update.isStationary
        if update.isStationary {
            scheduleStationaryAutoPause()
        } else {
            cancelStationaryAutoPause()
        }
    }

    private func handleLocationFix(_ location: CLLocation) {
        let nowMillis = LocationFixPolicy.nowMillis()
        let rawMillis = LocationFixPolicy.timestampMillis(location)
        // Checked before the auto-pause detector too: a stale position fed
        // to it would read as displacement against the next real fix.
        guard rawMillis <= 0 || LocationFixPolicy.isFreshFix(
            timestampMillis: rawMillis,
            nowMillis: nowMillis,
            collectionStartedAtMillis: collectionStartedAtMillis,
            isFirstFix: awaitingFirstFix
        ) else {
            return
        }
        awaitingFirstFix = false
        guard let session = store.loadSession() else {
            return
        }
        if session.status == ActiveActivitySessionData.statusRecording {
            handleActiveLocationFix(session, location)
        } else if session.status == ActiveActivitySessionData.statusPaused,
            session.pausedAutomatically {
            // A manual pause stops Core Location entirely (see
            // `stopCollection`), so only an auto-paused session can still be
            // receiving fixes here.
            handleAutoPausedLocationFix(session, location)
        }
    }

    func handleActiveLocationFix(
        _ session: ActiveActivitySessionData,
        _ location: CLLocation
    ) {
        let effectiveMillis = LocationFixPolicy.effectiveMillis(location)

        // Feed the auto-pause detector before the accuracy/speed gates below,
        // so stillness timing advances from wall-clock progress on every fix
        // (including noisy ones the detector itself discounts as movement
        // evidence), matching the Android/Dart recorders.
        let sample = MovementSample(location, millis: effectiveMillis)
        let transition: MovementAutoPauseTransition
        if let detector = autoPauseDetector {
            transition = detector.onActivePoint(sample)
        } else {
            transition = .none
        }
        if case .autoPause = transition {
            transitionToAutoPaused(session, nowMillis: effectiveMillis)
            return
        }

        guard LocationFixPolicy.hasUsableAccuracy(location.horizontalAccuracy),
              !segmenter.isImplausible(millis: effectiveMillis, speed: location.speed),
              !usesDistanceFilter
                || !LocationFixPolicy.isWithinDistanceFilter(location, of: lastStoredLocation)
        else {
            return
        }

        let (segmentIndex, isNewSegment) = segmenter.segment(
            forPointAt: effectiveMillis,
            currentSegmentIndex: session.currentSegmentIndex
        )
        let point = LocationFixPolicy.makePoint(
            location,
            millis: effectiveMillis,
            segmentIndex: segmentIndex,
            heartRateBpm: heartRateMonitor.heartRateBpm(
                at: Date(timeIntervalSince1970: Double(effectiveMillis) / 1000)
            )
        )

        // Persist the advanced segment index before the point so session
        // metadata is never behind the stored points across a crash/restart
        // boundary. A crash between the two only leaves the session one
        // segment ahead of an unwritten point, which recovery continues
        // cleanly.
        if isNewSegment {
            guard store.saveSession(session.copyWith(currentSegmentIndex: segmentIndex)) else {
                stopCollection()
                return
            }
        }

        do {
            try store.appendPoints([point])
        } catch {
            stopAfterPersistenceFailure()
            return
        }
        lastStoredLocation = location

        ActivityRecorderCoordinator.shared.emitPointBatch(
            [point],
            localSessionId: session.localSessionId,
            pointOffset: nextPointOffset
        )
        nextPointOffset += 1
        announcements.announce(
            point, atMillis: effectiveMillis, isNewSegment: isNewSegment, session: session
        )
    }

    // MARK: - CLLocationManagerDelegate

    /// Stops the recording when location access is revoked. Any other grant
    /// keeps it running: the background activity session keeps updates
    /// coming in the background under When In Use, and under Always for a
    /// user who granted it in Settings.
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard isCollecting else {
            return
        }
        switch currentAuthorizationStatus() {
        case .denied, .restricted:
            stopCollection()
            persistFailure()
            ActivityRecorderCoordinator.shared.emitFailed(
                ActivityRecorderCoordinator.reasonPermissionLost
            )
        default:
            break
        }
    }

    // MARK: - Helpers

    /// Persists `statusFailed` so recovery requires explicit user action even
    /// if the failure event was dropped while Flutter was suspended.
    private func persistFailure() {
        guard let session = store.loadSession(), session.isActive else {
            return
        }
        let nowMillis = LocationFixPolicy.nowMillis()
        store.saveSession(session.copyWith(
            status: ActiveActivitySessionData.statusFailed,
            pausedAt: .some(IsoTime.nowUtc()),
            elapsedDurationSeconds: SessionTiming.elapsedSeconds(session, referenceMillis: nowMillis)
        ))
    }

    private func currentAuthorizationStatus() -> CLAuthorizationStatus {
        return manager.authorizationStatus
    }
}
