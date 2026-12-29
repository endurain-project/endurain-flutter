import CoreLocation
import Foundation
import HealthKit
import Observation

/// Records one outdoor workout on the watch and hands it to the iPhone.
///
/// An `HKWorkoutSession` keeps the app running for the whole workout and its
/// live builder collects heart rate, distance and energy; the finished
/// workout and its route are saved to HealthKit like any watch workout. GPS
/// fixes come from Core Location and are written to a durable
/// [WatchRecordingStore] as they arrive, through the [WatchRecordingWriter]
/// that keeps that disk work off the main actor, so a crash costs at most a
/// few seconds of track. On finish the session is turned into a handoff envelope
/// and queued in [PhoneLink]'s outbox.
///
/// The track is kept by [WorkoutRouteRecorder], the GPS stream by
/// [WorkoutLocationSource], and the HealthKit mapping by [WorkoutHealthKit].
/// With the phone's auto-pause setting on, [WorkoutAutoPause] pauses and
/// resumes the workout from the GPS fixes, through the same `HKWorkoutSession`
/// pause and resume as the buttons (see `WorkoutManager+AutoPause.swift`).
/// [WorkoutSignals] and [WorkoutSpeed] follow the GPS and heart-rate
/// readings for the screens; [WorkoutHeartRateSource] feeds the heart-rate log.
/// Split alerts live in `WorkoutManager+Splits.swift`, and the start with its
/// countdown in `WorkoutManager+Starting.swift`.
///
/// Crash and relaunch recovery lives in `WorkoutManager+Recovery.swift`,
/// finishing a workout in `WorkoutManager+Finishing.swift`, and the HealthKit
/// delegate callbacks in `WorkoutManager+Delegates.swift`. State they share
/// is internal rather than private for that reason.
@MainActor
@Observable
final class WorkoutManager: NSObject {
    static let shared = WorkoutManager()

    enum Phase: Equatable {
        case idle
        case starting
        /// Counting down to the start. The session is prepared (which keeps
        /// the app running and warms up the sensors) but nothing records yet.
        case countingDown(endsAt: Date)
        case running
        case paused
        case ending
        case finished(Summary)
    }

    /// Saves a workout whose HealthKit session is gone, ended at the date.
    typealias SaveInterrupted = @MainActor (WatchRecording, [WatchRecordedPoint], Date) async throws -> Void

    /// Asks HealthKit for the workout session it still runs for the app.
    typealias RecoverSession = @MainActor () async throws -> HKWorkoutSession?

    /// Tells the user an interrupted workout was queued for the iPhone.
    typealias NotifyEndedEarly = @MainActor () -> Void

    /// Asks for the Health and notification access a workout needs.
    typealias RequestAccess = @MainActor () async throws -> Void

    nonisolated static let log = AppLogger.make(category: "WorkoutManager")

    private static let countdownSecondsKey = "startCountdownSeconds"

    /// Seconds counted down before a workout starts, saved on the watch.
    var countdownSeconds: Int {
        didSet {
            UserDefaults.standard.set(countdownSeconds, forKey: Self.countdownSecondsKey)
        }
    }

    var phase: Phase = .idle
    var activityType: WatchActivityType?
    var distanceMeters: Double?
    var heartRateBpm: Int?
    /// Total kilocalories burned so far, active and resting.
    var caloriesKilocalories: Double?
    /// Whether GPS fixes and heart-rate readings arrive, from the countdown on.
    var signals = WorkoutSignals()
    var speed = WorkoutSpeed()
    /// Whether auto-pause, not the user, paused the workout.
    private(set) var isPausedAutomatically = false
    /// Set from Core Location; a workout starts only when it is `allowed`.
    var locationAccess: WorkoutLocationAccess
    /// Notices not yet shown, oldest first, so a later failure does not
    /// replace one the user has not read.
    private var errorMessages: [String] = []

    @ObservationIgnored let healthStore = HKHealthStore()
    @ObservationIgnored let location: WorkoutLocationSource
    @ObservationIgnored let writer: WatchRecordingWriter
    @ObservationIgnored let glance: WorkoutGlanceStore
    @ObservationIgnored let route: WorkoutRouteRecorder
    @ObservationIgnored let heartRateSource: WorkoutHeartRateSource
    @ObservationIgnored let splitAlerts = WorkoutSplitAlerts()
    /// The workout being started, until it is attached or the start is
    /// abandoned; its session's callbacks belong to this workout too.
    @ObservationIgnored let preparation: WorkoutPreparation
    @ObservationIgnored let requestAccess: RequestAccess
    @ObservationIgnored var session: HKWorkoutSession?
    @ObservationIgnored var builder: HKLiveWorkoutBuilder?
    @ObservationIgnored var recording: WatchRecording?
    @ObservationIgnored var autoPause: WorkoutAutoPause?
    /// Measures the distance along the track; nil when HealthKit collects the
    /// sport's distance.
    @ObservationIgnored var trackMeter: RecordingTrackMeter?
    /// Set while a pause or resume auto-pause asked for waits for HealthKit
    /// to apply it, so the state change is known to be automatic.
    @ObservationIgnored var awaitingAutomaticTransition = false
    /// The fix that ended an automatic pause, recorded once HealthKit has
    /// resumed the workout and the new segment begins.
    @ObservationIgnored var resumeFixes: [CLLocation] = []
    /// Pauses a still workout when Core Location stops delivering fixes.
    @ObservationIgnored var stationaryAutoPauseTask: Task<Void, Never>?
    @ObservationIgnored let phoneLink: PhoneLink
    /// How long `end()` waits for HealthKit to report the end before it
    /// finishes with what was recorded (`END_TIMEOUT_MILLIS` in the Wear OS
    /// `WorkoutRecorder`).
    @ObservationIgnored let endTimeout: Duration
    /// Finishes the workout when HealthKit never reports the end.
    @ObservationIgnored var endTimeoutTask: Task<Void, Never>?
    @ObservationIgnored let saveInterrupted: SaveInterrupted
    @ObservationIgnored let recoverSession: RecoverSession
    @ObservationIgnored let notifyEndedEarly: NotifyEndedEarly
    /// The waits before each new try of a recovery query that failed (the
    /// Wear OS `RESTORE_BACKOFF_MILLIS`).
    @ObservationIgnored let restoreBackoff: [Duration]
    /// Set while a restore could not tell whether HealthKit still runs the
    /// workout; dismissing its notice tries again.
    @ObservationIgnored var restoreFailed = false
    /// The finished workout that could not be queued, still the stored recording.
    @ObservationIgnored var keptHandoff: FinishedHandoff?
    /// Set while `finish` runs, so a second call cannot queue the workout twice.
    @ObservationIgnored var isFinishing = false

    init(
        store: WatchRecordingStore = WatchRecordingStore(directory: WorkoutManager.defaultRecordingDirectory()),
        glance: WorkoutGlanceStore = .shared,
        phoneLink: PhoneLink = .shared,
        location: WorkoutLocationSource = WorkoutLocationSource(),
        endTimeout: Duration = .seconds(20),
        saveInterrupted: SaveInterrupted? = nil,
        recoverSession: RecoverSession? = nil,
        restoreBackoff: [Duration] = [.seconds(1), .seconds(2), .seconds(4), .seconds(8)],
        notifyEndedEarly: @escaping NotifyEndedEarly = WorkoutNotices.postEndedEarly,
        heartRateSamples: WorkoutHeartRateSource.Samples? = nil,
        requestAccess: RequestAccess? = nil
    ) {
        self.writer = WatchRecordingWriter(store: store)
        self.glance = glance
        self.phoneLink = phoneLink
        self.location = location
        self.endTimeout = endTimeout
        self.saveInterrupted = saveInterrupted ?? { [healthStore] recording, points, endedAt in
            try await InterruptedWorkout.save(recording, points: points, endedAt: endedAt, to: healthStore)
        }
        self.recoverSession = recoverSession ?? { [healthStore] in
            try await healthStore.recoverActiveWorkoutSession()
        }
        self.restoreBackoff = restoreBackoff
        self.notifyEndedEarly = notifyEndedEarly
        self.requestAccess = requestAccess ?? { [healthStore] in
            try await HealthAccessTypes.requestAuthorization(healthStore)
            await WorkoutNotices.requestAuthorization()
        }
        self.preparation = WorkoutPreparation(healthStore: healthStore)
        self.route = WorkoutRouteRecorder(healthStore: healthStore, writer: writer)
        self.heartRateSource = WorkoutHeartRateSource(
            samples: heartRateSamples ?? WorkoutHeartRateSource.samples(in: healthStore)
        )
        self.locationAccess = location.access
        let savedCountdown = UserDefaults.standard.integer(forKey: Self.countdownSecondsKey)
        self.countdownSeconds = WorkoutCountdown.sanitize(savedCountdown)
        super.init()
        location.onLocations = { [weak self] locations in
            guard let self else { return }
            self.signals.noteFixes(locations)
            self.record(locations)
        }
        location.onAccessChange = { [weak self] access in
            self?.locationAccess = access
        }
    }

    nonisolated static func defaultRecordingDirectory() -> URL {
        return WatchStorage.applicationSupportDirectory
            .appendingPathComponent("watch_recording", isDirectory: true)
    }

    /// Active (unpaused) seconds of the current workout as of [date].
    func elapsedSeconds(at date: Date) -> TimeInterval {
        return recording?.elapsedSeconds(at: date) ?? 0
    }

    var isLocationDenied: Bool {
        return locationAccess == .denied
    }

    /// What the metrics page shows at [date], while a workout is recorded.
    func metricsState(at date: Date) -> WorkoutMetricsDisplay.State? {
        guard let activityType else { return nil }
        return WorkoutMetricsDisplay.State(
            activityType: activityType,
            elapsedSeconds: elapsedSeconds(at: date),
            isRunning: phase == .running,
            isPausedAutomatically: isPausedAutomatically,
            isEnding: phase == .ending,
            distanceMeters: distanceMeters,
            speedMetersPerSecond: speed.metersPerSecond(at: date),
            heartRateBpm: heartRateBpm,
            caloriesKilocalories: caloriesKilocalories,
            gps: signals.gps(at: date),
            heartRate: signals.heartRate(at: date),
            isLocationDenied: isLocationDenied
        )
    }

    // MARK: - Notices

    /// The notice to show now.
    var errorMessage: String? {
        return errorMessages.first
    }

    func showError(_ message: String) {
        errorMessages.append(message)
    }

    /// Clears the notice shown now, bringing up the next one. Dismissing the
    /// notice of a failed restore tries the restore again.
    func dismissError() {
        guard !errorMessages.isEmpty else { return }
        let dismissed = errorMessages.removeFirst()
        if dismissed == Self.restoreFailedMessage, restoreFailed {
            restoreFailed = false
            restoreUnfinishedRecording()
        }
    }

    // MARK: - Controls

    func pause() {
        awaitingAutomaticTransition = false
        resumeFixes = []
        cancelStationaryAutoPause()
        session?.pause()
    }

    func resume() {
        awaitingAutomaticTransition = false
        resumeFixes = []
        session?.resume()
    }

    func end() {
        guard let session, phase == .running || phase == .paused else { return }
        phase = .ending
        session.end()
        scheduleEndTimeout()
    }

    func dismissSummary() {
        if case .finished = phase {
            phase = .idle
        }
    }

    // MARK: - Session lifecycle

    func attach(
        session: HKWorkoutSession,
        builder: HKLiveWorkoutBuilder,
        recording: WatchRecording,
        points: [WatchRecordedPoint],
        heartRates: [WatchHeartRateReading]
    ) {
        self.session = session
        preparation.handOver()
        self.builder = builder
        session.delegate = self
        builder.delegate = self
        self.recording = recording
        activityType = recording.activityType
        distanceMeters = recording.distanceMeters
        heartRateBpm = nil
        caloriesKilocalories = nil
        speed.reset()
        autoPause = WorkoutAutoPause(settings: recording.autoPause, now: Date())
        awaitingAutomaticTransition = false
        resumeFixes = []
        isPausedAutomatically = recording.isPaused && recording.pausedAutomatically
        route.begin(with: points, heartRates: heartRates, workoutBuilder: builder)
        trackMeter = WorkoutTrackDistance.isCollected(by: builder.dataSource, for: recording.activityType)
            ? nil
            : RecordingTrackMeter(maxSpeedMetersPerSecond: recording.activityType.maxSpeedMetersPerSecond)
        measure(points)
        heartRateSource.start(from: recording.startedAt) { [weak self] in self?.logHeartRates($0) }
        splitAlerts.startFeeding { [weak self] in self?.updateSplits(at: Date()) }
        donateLapIntent()
    }

    func detach() {
        location.stop()
        cancelStationaryAutoPause()
        session = nil
        builder = nil
        recording = nil
        autoPause = nil
        trackMeter = nil
        awaitingAutomaticTransition = false
        resumeFixes = []
        speed.reset()
        isPausedAutomatically = false
        heartRateSource.stop()
        route.reset()
        splitAlerts.stop()
    }

    /// Whether [sessionId] is the session this workout is recording or
    /// starting. Callbacks of an earlier, ended session must not touch a
    /// newer workout.
    func isCurrent(_ sessionId: ObjectIdentifier) -> Bool {
        return [session, preparation.current?.session].contains { $0.map(ObjectIdentifier.init) == sessionId }
    }

    func handle(state: HKWorkoutSessionState, date: Date, from sessionId: ObjectIdentifier) {
        guard isCurrent(sessionId) else { return }
        switch state {
        case .running:
            if var recording, recording.isPaused {
                // An automatic resume starts at the fix that showed the
                // movement, which HealthKit's date is a moment after, so that
                // fix is the first of the new segment.
                recording.resume(at: resumeFixes.first.map { min($0.timestamp, date) } ?? date)
                self.recording = recording
                persistRecording()
                if !awaitingAutomaticTransition {
                    // The user resumed: stillness from before the pause
                    // must not pause the workout again at once.
                    autoPause?.restart(at: date)
                }
                recordTrack(resumeFixes, for: recording)
                signals.expectHeartRate(from: date)
            }
            resumeFixes = []
            awaitingAutomaticTransition = false
            isPausedAutomatically = false
            if phase == .paused || phase == .starting {
                phase = .running
            }
            location.start()
            scheduleStationaryAutoPause()
        case .paused:
            cancelStationaryAutoPause()
            route.flush()
            if var recording {
                // An automatic pause starts when movement stopped, as on the
                // iPhone, so the stillness delay is not active time.
                let pausedAt = awaitingAutomaticTransition
                    ? autoPause?.pauseDate(at: date, runStartedAt: recording.currentRunStartedAt) ?? date
                    : date
                recording.pause(at: pausedAt, automatically: awaitingAutomaticTransition)
                self.recording = recording
                persistRecording()
            }
            awaitingAutomaticTransition = false
            isPausedAutomatically = recording?.pausedAutomatically ?? false
            // Reported late, after the user ended the workout: it stays ending.
            if phase != .ending {
                phase = .paused
            }
        case .ended:
            Task {
                // Ending means the user asked for it; otherwise something
                // else ended the session.
                if phase == .ending {
                    await finish(at: date)
                } else {
                    await handleSessionFailure(EndedEarly(), from: sessionId, at: date)
                }
            }
        default:
            break
        }
    }
}
