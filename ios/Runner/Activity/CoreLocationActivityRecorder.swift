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
/// Every fix, heart rate sample and authorization change is handled as an
/// operation of `pipeline`, the same serial queue the recorder channel's
/// commands run on, so the recorder's state and the store change in the
/// order the events arrived. The store's file work runs off the main thread;
/// this class keeps to the main actor, where Core Location, the Flutter event
/// sink and the Live Activity are driven.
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
    let pipeline: ActivityRecorderPipeline
    let manager: CLLocationManager
    private let locationSource: LiveLocationSource
    let announcements: ActivityAnnouncementController
    private let heartRateMonitor: HealthKitHeartRateMonitor

    var store: ActiveActivityStore {
        return pipeline.store
    }

    var segmenter = TrackSegmenter()
    private(set) var isCollecting = false
    /// When the current active period started collecting; fixes older than
    /// this are cached positions, not part of the recording.
    private var collectionStartedAtMillis: Int64 = 0
    /// Whether no fix has been accepted since the collection (re)started.
    private var awaitingFirstFix = true
    var autoPauseDetector: MovementAutoPauseDetector?
    /// The pending auto-pause while the device is stationary and Core
    /// Location has stopped delivering fixes.
    let stationaryAutoPause: PipelineTimer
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
    var didRequestFullAccuracy = false

    /// Called when a running recording ended without the user asking for it,
    /// after its failure was reported to Flutter.
    var onInterrupted: (() -> Void)?

    /// Key of the purpose string under
    /// `NSLocationTemporaryUsageDescriptionDictionary` in Info.plist.
    static let fullAccuracyPurposeKey = "EndurainActivityRecording"

    init(
        store: ActiveActivityStore,
        manager: CLLocationManager = CLLocationManager(),
        locationSource: LiveLocationSource? = nil,
        heartRateMonitor: HealthKitHeartRateMonitor? = nil
    ) {
        let pipeline = ActivityRecorderPipeline(store: store)
        self.pipeline = pipeline
        self.manager = manager
        self.locationSource = locationSource ?? CoreLocationLiveUpdates()
        self.announcements = ActivityAnnouncementController(pipeline: pipeline)
        self.heartRateMonitor = heartRateMonitor ?? HealthKitHeartRateMonitor()
        self.stationaryAutoPause = PipelineTimer(pipeline: pipeline)
        super.init()
        announcements.isCollecting = { [weak self] in self?.isCollecting ?? false }
        // HealthKit readings join the sensor log, so Dart matches the nearest
        // reading to each point, and go to Dart as they arrive, so it shows
        // them live while standing still.
        self.heartRateMonitor.onSample = { [weak self] bpm, date in
            self?.pipeline.enqueue { [weak self] in
                await self?.storeHeartRate(bpm, at: date)
            }
        }
        manager.delegate = self
    }

    /// Stores a HealthKit reading and reports it. A write that fails stops
    /// the recording, as it does for a point or a BLE reading.
    private func storeHeartRate(_ bpm: Int, at date: Date) async {
        guard isCollecting, let sessionId = await store.loadSession()?.localSessionId else {
            return
        }
        let sample = RecordedSensorSampleData(
            kind: "heartRate",
            timestamp: IsoTime.format(date),
            value: bpm
        )
        do {
            try await store.appendSensorSample(sample, localSessionId: sessionId)
        } catch ActiveActivityStore.SensorError.invalidSession {
            // Paused: the reading belongs to no point.
            return
        } catch {
            await stopAfterPersistenceFailure()
            return
        }
        pipeline.events.emitSensorReading(sample, localSessionId: sessionId)
    }

    /// Starts (or resumes) location collection. Restores the last persisted
    /// point timestamp so gap-based segmentation survives an app restart.
    /// Returns false and emits a typed failure when location use is denied
    /// or approximate only.
    @discardableResult
    func startCollection() async -> Bool {
        if isCollecting {
            return true
        }
        guard mayCollect() else {
            return false
        }
        beginCollection(await store.collectionSnapshot())
        await announcements.scheduleNextTimeAnnouncement()
        return true
    }

    /// Starts the location stream and the heart rate monitor, and sets up the
    /// collection from [snapshot]. The stream starts first: its updates queue
    /// on the pipeline behind the running operation, so none is handled
    /// before this setup is done.
    private func beginCollection(_ snapshot: CollectionSnapshot) {
        locationSource.start(
            onUpdate: { [weak self] update in
                self?.pipeline.enqueue { [weak self] in
                    await self?.handleUpdate(update)
                }
            },
            onEnd: { [weak self] in
                self?.pipeline.enqueue { [weak self] in
                    await self?.failAfterLocationStreamEnded()
                }
            }
        )
        announcements.restore(snapshot.announcementState)
        segmenter.lastPointEpochMillis = IsoTime.toEpochMillis(snapshot.lastPoint?.timestamp)
        let session = snapshot.session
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
        nextPointOffset = snapshot.pointCount
        heartRateMonitor.start(activityType: session?.activityType ?? "other")
        isCollecting = true
    }

    /// Re-arms collection after the process was relaunched (for example by
    /// iOS to resume the live location updates of a background activity
    /// session) while a recording session that needs location monitoring is
    /// still active on disk, then brings the Live Activity in line with the
    /// stored session (ending one left behind by a recording that is gone).
    ///
    /// Called from `AppDelegate` on every launch, independent of the Flutter
    /// engine: scene-based apps cannot rely on the `.location` launch option.
    /// Enqueued before anything else can reach the pipeline, so it is its
    /// first operation. Safe to run asynchronously: launch returns without a
    /// blocking disk read, the store reads the snapshot and writes the
    /// recovered session off the main thread, and the stream and its
    /// background activity session are recreated right after those two
    /// calls, still during the launch's first main-actor turns. Fixes, Dart
    /// commands and timers queue behind this operation, so none sees a half
    /// recovered recording. A no-op without such a session or while already
    /// collecting; a later Dart `recover` then reports the live session
    /// without restarting it. A recording that cannot continue is reported
    /// through `onInterrupted`: no Flutter engine may be there to show it.
    @discardableResult
    func resumeAfterRelaunch() -> Task<Void, Never> {
        return pipeline.enqueue { [self] in
            let snapshot = await store.collectionSnapshot()
            let needsResume = !isCollecting && snapshot.session?.requiresLocationMonitoring == true
            if needsResume {
                _ = await recover(snapshot)
            }
            pipeline.onSessionChange?(await store.loadSession())
            if needsResume, !isCollecting {
                onInterrupted?()
            }
        }
    }

    func recoverActiveSession() async -> ActiveActivitySessionData? {
        return await recover(await store.collectionSnapshot())
    }

    private func recover(_ snapshot: CollectionSnapshot) async -> ActiveActivitySessionData? {
        guard let session = snapshot.session else {
            return nil
        }
        if session.status == ActiveActivitySessionData.statusFailed {
            let paused = session.copyWith(
                status: ActiveActivitySessionData.statusPaused,
                pausedAt: .some(SessionTiming.pauseStart(session, nowMillis: LocationFixPolicy.nowMillis())),
                endedAt: .some(nil),
                // Nothing watches for movement any more.
                pausedAutomatically: false
            )
            guard await pipeline.saveSession(paused) else {
                return session
            }
            await stopCollection()
            return paused
        }
        guard session.requiresLocationMonitoring, !isCollecting else {
            return session
        }
        let recovered = SessionTiming.afterInterruption(
            session,
            lastPointMillis: IsoTime.toEpochMillisExact(snapshot.lastPoint?.timestamp),
            nowMillis: LocationFixPolicy.nowMillis()
        )
        guard await pipeline.saveSession(recovered) else {
            return session.copyWith(status: ActiveActivitySessionData.statusFailed)
        }
        segmenter.resumedFromPause = recovered.status == ActiveActivitySessionData.statusRecording
            && snapshot.lastPoint != nil
        guard mayCollect() else {
            let paused = recovered.copyWith(
                status: ActiveActivitySessionData.statusPaused,
                pausedAt: .some(SessionTiming.pauseStart(recovered, nowMillis: LocationFixPolicy.nowMillis())),
                pausedAutomatically: false
            )
            await pipeline.saveSession(paused)
            return paused
        }
        beginCollection(snapshot)
        await announcements.scheduleNextTimeAnnouncement()
        return recovered
    }

    func stopCollection() async {
        announcements.cancelTimeAnnouncement()
        stationaryAutoPause.cancel()
        isStationary = false
        locationSource.stop()
        heartRateMonitor.stop()
        AudioAnnouncer.shared.stop()
        isCollecting = false
        // A manual pause reaches here and must stop monitoring movement
        // entirely, so a manually paused recording can never auto-resume;
        // `beginCollection` always builds a fresh detector for the next
        // active period.
        autoPauseDetector = nil
        await announcements.flush()
    }

    /// Ends collection after a write failed. Fixes and samples already
    /// queued on the pipeline then find collection stopped and are dropped.
    func stopAfterPersistenceFailure() async {
        await stopAndFail(ActivityRecorderCoordinator.reasonPersistenceFailed)
    }

    /// Ends collection after Core Location ended the update stream by itself:
    /// no fix would arrive any more. A stream ended by `stopCollection` never
    /// gets here.
    private func failAfterLocationStreamEnded() async {
        guard isCollecting else {
            return
        }
        await stopAndFail(ActivityRecorderCoordinator.reasonLocationStreamFailed)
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
    func resumeCollection(nowMillis: Int64) async -> Bool {
        segmenter.resumedFromPause = true
        guard isCollecting else {
            return await startCollection()
        }
        stationaryAutoPause.cancel()
        autoPauseDetector?.reset(movementAtMillis: nowMillis)
        markCollectionStarted(atMillis: nowMillis)
        if isStationary {
            await scheduleStationaryAutoPause()
        }
        await announcements.scheduleNextTimeAnnouncement()
        return true
    }

    private func markCollectionStarted(atMillis millis: Int64) {
        collectionStartedAtMillis = millis
        awaitingFirstFix = true
    }

    // MARK: - Location updates

    /// Takes one update from the location stream. Updates that arrive after
    /// collection stopped are dropped.
    func handleUpdate(_ update: LiveLocationUpdate) async {
        guard isCollecting else {
            return
        }
        if let location = update.location {
            if !update.isStationary {
                await applyOverdueStationaryAutoPause(
                    atMillis: LocationFixPolicy.effectiveMillis(location)
                )
            }
            await handleLocationFix(location)
        }
        guard isCollecting else {
            // A failure while storing the fix stopped collection.
            return
        }
        isStationary = update.isStationary
        if update.isStationary {
            await scheduleStationaryAutoPause()
        } else {
            stationaryAutoPause.cancel()
        }
    }

    private func handleLocationFix(_ location: CLLocation) async {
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
        guard let session = await store.loadSession() else {
            return
        }
        if session.status == ActiveActivitySessionData.statusRecording {
            await handleActiveLocationFix(session, location)
        } else if session.status == ActiveActivitySessionData.statusPaused,
            session.pausedAutomatically {
            // A manual pause stops Core Location entirely (see
            // `stopCollection`), so only an auto-paused session can still be
            // receiving fixes here.
            await handleAutoPausedLocationFix(session, location)
        }
    }

    func handleActiveLocationFix(
        _ session: ActiveActivitySessionData,
        _ location: CLLocation
    ) async {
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
            await transitionToAutoPaused(session, nowMillis: effectiveMillis)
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
            guard await pipeline.saveSession(session.copyWith(currentSegmentIndex: segmentIndex)) else {
                await stopAfterPersistenceFailure()
                return
            }
        }

        do {
            try await store.appendPoints([point])
        } catch {
            await stopAfterPersistenceFailure()
            return
        }
        lastStoredLocation = location

        // Emitted only now that the point is durable.
        pipeline.events.emitPointBatch(
            [point],
            localSessionId: session.localSessionId,
            pointOffset: nextPointOffset
        )
        nextPointOffset += 1
        await announcements.announce(
            point, atMillis: effectiveMillis, isNewSegment: isNewSegment, session: session
        )
    }

    // MARK: - CLLocationManagerDelegate

    /// Queues the authorization change behind the operations already on the
    /// pipeline; see `applyAuthorizationChange`.
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        pipeline.enqueue { [weak self] in
            await self?.applyAuthorizationChange()
        }
    }
}
