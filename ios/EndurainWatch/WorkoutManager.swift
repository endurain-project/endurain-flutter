import CoreLocation
import Foundation
import HealthKit
import Observation
import WatchKit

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
/// Split alerts live in `WorkoutManager+Splits.swift`.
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

    nonisolated static let log = AppLogger.make(category: "WorkoutManager")

    private static let countdownSecondsKey = "startCountdownSeconds"

    /// Seconds counted down before a workout starts, saved on the watch.
    var countdownSeconds: Int {
        didSet {
            UserDefaults.standard.set(countdownSeconds, forKey: Self.countdownSecondsKey)
        }
    }

    var phase: Phase = .idle
    private(set) var activityType: WatchActivityType?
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
    @ObservationIgnored let location = WorkoutLocationSource()
    @ObservationIgnored let writer: WatchRecordingWriter
    @ObservationIgnored let glance: WorkoutGlanceStore
    @ObservationIgnored let route: WorkoutRouteRecorder
    @ObservationIgnored let heartRateSource: WorkoutHeartRateSource
    @ObservationIgnored let splitAlerts = WorkoutSplitAlerts()
    @ObservationIgnored var session: HKWorkoutSession?
    @ObservationIgnored var builder: HKLiveWorkoutBuilder?
    @ObservationIgnored var recording: WatchRecording?
    @ObservationIgnored var autoPause: WorkoutAutoPause?
    /// Set while a pause or resume auto-pause asked for waits for HealthKit
    /// to apply it, so the state change is known to be automatic.
    @ObservationIgnored var awaitingAutomaticTransition = false
    /// The fix that ended an automatic pause, recorded once HealthKit has
    /// resumed the workout and the new segment begins.
    @ObservationIgnored var resumeFixes: [CLLocation] = []
    /// Pauses a still workout when Core Location stops delivering fixes.
    @ObservationIgnored var stationaryAutoPauseTask: Task<Void, Never>?
    @ObservationIgnored private var pendingStart: (session: HKWorkoutSession, builder: HKLiveWorkoutBuilder, type: WatchActivityType)?
    /// The session `start()` created, from then until it is attached or the
    /// start is abandoned; its callbacks belong to this workout too.
    @ObservationIgnored var startingSession: HKWorkoutSession?
    @ObservationIgnored private var countdownTask: Task<Void, Never>?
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
        endTimeout: Duration = .seconds(20),
        saveInterrupted: SaveInterrupted? = nil,
        recoverSession: RecoverSession? = nil,
        restoreBackoff: [Duration] = [.seconds(1), .seconds(2), .seconds(4), .seconds(8)],
        notifyEndedEarly: @escaping NotifyEndedEarly = WorkoutNotices.postEndedEarly,
        heartRateSamples: WorkoutHeartRateSource.Samples? = nil
    ) {
        self.writer = WatchRecordingWriter(store: store)
        self.glance = glance
        self.phoneLink = phoneLink
        self.endTimeout = endTimeout
        self.saveInterrupted = saveInterrupted ?? { [healthStore] recording, points, endedAt in
            try await InterruptedWorkout.save(recording, points: points, endedAt: endedAt, to: healthStore)
        }
        self.recoverSession = recoverSession ?? { [healthStore] in
            try await healthStore.recoverActiveWorkoutSession()
        }
        self.restoreBackoff = restoreBackoff
        self.notifyEndedEarly = notifyEndedEarly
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

    func start(_ type: WatchActivityType) async {
        // After a failed restore the saved workout is still on disk, and a new
        // one would replace it. Dismissing the notice tries the restore again.
        guard phase == .idle, !restoreFailed else { return }
        guard HKHealthStore.isHealthDataAvailable() else {
            showError(String(localized: "Health data is not available on this watch."))
            return
        }
        // The start screen says why while access is denied or approximate;
        // the user starts again once they answered the prompt.
        guard locationAccess == .allowed else {
            location.requestAuthorizationIfNeeded()
            return
        }
        phase = .starting
        guard await queueKeptWorkout() else {
            phase = .idle
            return
        }
        signals = WorkoutSignals()
        var startedSession: HKWorkoutSession?
        do {
            try await HealthAccessTypes.requestAuthorization(healthStore)
            await WorkoutNotices.requestAuthorization()
            let configuration = WorkoutHealthKit.configuration(for: type)
            let session = try HKWorkoutSession(
                healthStore: healthStore,
                configuration: configuration
            )
            startedSession = session
            startingSession = session
            let builder = session.associatedWorkoutBuilder()
            builder.dataSource = HKLiveWorkoutDataSource(
                healthStore: healthStore,
                workoutConfiguration: configuration
            )
            if countdownSeconds > 0 {
                beginCountdown(session: session, builder: builder, type: type)
                return
            }
            try await begin(session: session, builder: builder, type: type)
        } catch {
            failStart(session: startedSession, error: error)
        }
    }

    /// Starts the workout now instead of waiting for the countdown.
    func skipCountdown() {
        guard case .countingDown = phase, let expected = pendingStart?.session else { return }
        countdownTask?.cancel()
        countdownTask = nil
        // Bound to this countdown: if it is cancelled and another one starts
        // before the task runs, the task must not start the new one early.
        Task { await finishCountdown(expecting: expected) }
    }

    /// Stops the countdown without recording anything.
    func cancelCountdown() {
        guard case .countingDown = phase else { return }
        countdownTask?.cancel()
        countdownTask = nil
        pendingStart?.session.end()
        pendingStart = nil
        startingSession = nil
        location.stop()
        activityType = nil
        phase = .idle
    }

    // MARK: - Countdown

    private func beginCountdown(
        session: HKWorkoutSession,
        builder: HKLiveWorkoutBuilder,
        type: WatchActivityType
    ) {
        pendingStart = (session, builder, type)
        activityType = type
        // A prepared session keeps the app running when the wrist is lowered
        // and warms up the sensors; collection only begins at zero.
        session.prepare()
        // Warm up GPS too. `record` ignores fixes until the workout runs.
        location.start()
        let endsAt = Date().addingTimeInterval(TimeInterval(countdownSeconds))
        phase = .countingDown(endsAt: endsAt)
        countdownTask = Task { [weak self] in
            await self?.runCountdown(until: endsAt)
        }
    }

    private func runCountdown(until endsAt: Date) async {
        await WorkoutCountdown.run(until: endsAt)
        guard !Task.isCancelled else { return }
        countdownTask = nil
        await finishCountdown()
    }

    private func finishCountdown(expecting expected: HKWorkoutSession? = nil) async {
        guard case .countingDown = phase, let pending = pendingStart else { return }
        if let expected, pending.session !== expected { return }
        pendingStart = nil
        phase = .starting
        do {
            try await begin(session: pending.session, builder: pending.builder, type: pending.type)
            WKInterfaceDevice.current().play(.start)
        } catch {
            failStart(session: pending.session, error: error)
        }
    }

    // MARK: - Starting

    private func begin(
        session: HKWorkoutSession,
        builder: HKLiveWorkoutBuilder,
        type: WatchActivityType
    ) async throws {
        let start = Date()
        let recording = WatchRecording(
            sessionId: UUID().uuidString,
            activityType: type,
            startedAt: start,
            autoPause: phoneLink.autoPauseSettings,
            splitInterval: splitInterval(for: type),
            account: phoneLink.account
        )
        try await writer.begin(recording)
        attach(session: session, builder: builder, recording: recording, points: [], heartRates: [])
        session.startActivity(with: start)
        try await builder.beginCollection(at: start)
        signals.expectHeartRate(from: start)
        phase = .running
        location.start()
    }

    func failStart(session: HKWorkoutSession?, error: Error) {
        Self.log.error("Could not start a workout: \(error.localizedDescription, privacy: .private)")
        session?.end()
        startingSession = nil
        writer.postClear()
        detach()
        phase = .idle
        showError(String(localized: "The workout could not be started."))
    }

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
        startingSession = nil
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
        return [session, startingSession].contains { $0.map(ObjectIdentifier.init) == sessionId }
    }

    func handle(state: HKWorkoutSessionState, date: Date, from sessionId: ObjectIdentifier) {
        guard isCurrent(sessionId) else { return }
        switch state {
        case .running:
            if var recording, recording.isPaused {
                recording.resume(at: date)
                self.recording = recording
                persistRecording()
                if !awaitingAutomaticTransition {
                    // The user resumed: stillness from before the pause
                    // must not pause the workout again at once.
                    autoPause?.restart(at: date)
                }
                route.record(resumeFixes, for: recording)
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
            phase = .paused
        case .ended:
            Task { await finish(at: date) }
        default:
            break
        }
    }
}
