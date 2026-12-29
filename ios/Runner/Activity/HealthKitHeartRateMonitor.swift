import Foundation
import HealthKit
import os

/// Live heart rate from HealthKit while a recording collects points.
///
/// iOS 26 lets an iPhone app run its own `HKWorkoutSession`. While one is
/// running, HealthKit delivers live heart rate from sources that never appear
/// as Bluetooth sensors, such as AirPods Pro 3. The session exists only to
/// receive those samples: the workout is always discarded, never saved, so it
/// does not come back through Health sync as a duplicate of the recording.
///
/// Its access request is the app's whole one ([HealthAccessTypes]), never a
/// smaller set: the iPhone and Apple Watch apps share one HealthKit
/// authorization, and a narrower request can cost access to workouts and
/// routes. HealthKit shows nothing once the set was asked for.
///
/// iOS runs one workout session at a time, so starting this one ends the
/// workout of another app without a way to check for it first. The monitor
/// therefore only runs for a recording whose user agreed to that, and when
/// another app starts a workout it never takes the session back
/// (`onTakenOver`).
///
/// Best effort by design: on iOS < 26, without HealthKit, or without workout
/// sharing access, the monitor stays idle and points keep a nil heart rate. A
/// connected BLE sensor still wins, because the Dart layer overlays its
/// readings onto drained points.
@MainActor
final class HealthKitHeartRateMonitor: NSObject {
    /// Maximum distance between a point and the nearest sample, matching the
    /// Dart sensor buffer freshness.
    static let freshnessSeconds: TimeInterval = 10
    /// Samples kept for nearest-reading matching of batched location fixes.
    static let maxSamples = 120
    /// Consecutive failed sessions tolerated before giving up.
    static let maxRestarts = 3

    typealias Sample = (bpm: Int, date: Date)

    private static let log = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "endurain",
        category: "HealthKitHeartRate"
    )

    /// Called on the main actor for every accepted sample, so the owner can
    /// persist it to the sensor log.
    var onSample: ((Int, Date) -> Void)?

    /// Called on the main actor when another app's workout ended the session,
    /// so the owner can keep it from starting again.
    var onTakenOver: (() -> Void)?

    private let healthStore = HKHealthStore()
    /// A `LiveWorkout`; typed loosely because it only exists on iOS 26+.
    private var liveWorkout: AnyObject?
    private var samples: [Sample] = []
    private var activityType = "other"
    private var restartCount = 0
    /// Bumped on every start/stop so a late authorization, recovery or restart callback
    /// cannot start a session after collection already stopped.
    private var generation = 0

    func start(activityType: String) {
        guard #available(iOS 26.0, *),
              liveWorkout == nil,
              HKHealthStore.isHealthDataAvailable() else {
            return
        }
        self.activityType = activityType
        restartCount = 0
        generation += 1
        let startGeneration = generation
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await HealthAccessTypes.requestAuthorization(self.healthStore)
            } catch {
                Self.log.error("authorization failed: \(error.localizedDescription, privacy: .private)")
                return
            }
            guard self.generation == startGeneration, self.isWorkoutSharingAuthorized else {
                return
            }
            self.recoverThenBegin(generation: startGeneration)
        }
    }

    func stop() {
        generation += 1
        samples.removeAll()
        guard #available(iOS 26.0, *), let workout = liveWorkout as? LiveWorkout else {
            return
        }
        liveWorkout = nil
        workout.end()
    }

    /// The sample nearest to `date`, if within the freshness window.
    func heartRateBpm(at date: Date) -> Int? {
        Self.nearestBpm(samples, at: date)
    }

    static func nearestBpm(_ samples: [Sample], at date: Date) -> Int? {
        var best: Sample?
        var bestDistance = TimeInterval.infinity
        for sample in samples {
            let distance = abs(sample.date.timeIntervalSince(date))
            if distance < bestDistance {
                best = sample
                bestDistance = distance
            }
        }
        return freshBpm(best, at: date)
    }

    static func appending(_ sample: Sample, to samples: [Sample]) -> [Sample] {
        var result = samples
        result.append(sample)
        if result.count > maxSamples {
            result.removeFirst(result.count - maxSamples)
        }
        return result
    }

    static func freshBpm(_ sample: Sample?, at date: Date) -> Int? {
        guard let sample,
              abs(sample.date.timeIntervalSince(date)) <= freshnessSeconds else {
            return nil
        }
        return sample.bpm
    }

    /// Whether a workout session may start: only with workout sharing access,
    /// which HealthKit needs to run one.
    static func canStartSession(_ workoutSharing: HKAuthorizationStatus) -> Bool {
        return workoutSharing == .sharingAuthorized
    }

    private var isWorkoutSharingAuthorized: Bool {
        Self.canStartSession(healthStore.authorizationStatus(for: HKObjectType.workoutType()))
    }

    static func workoutActivityType(for activityType: String) -> HKWorkoutActivityType {
        return WatchActivityType.healthKitActivityType(forApiValue: activityType) ?? .other
    }

    /// After the app was terminated mid-recording, HealthKit may still hold
    /// the old session. End and discard it first, otherwise creating a new one
    /// can fail silently.
    @available(iOS 26.0, *)
    private func recoverThenBegin(generation startGeneration: Int) {
        healthStore.recoverActiveWorkoutSession { [weak self] session, error in
            Task { @MainActor in
                guard let self, self.generation == startGeneration else {
                    return
                }
                if let error {
                    Self.log.error("recovery failed: \(error.localizedDescription, privacy: .private)")
                }
                if let session {
                    Self.log.info("ending orphaned workout session")
                    session.end()
                    session.associatedWorkoutBuilder().discardWorkout()
                }
                self.beginSession()
            }
        }
    }

    @available(iOS 26.0, *)
    private func beginSession() {
        guard liveWorkout == nil, isWorkoutSharingAuthorized else {
            return
        }
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = Self.workoutActivityType(for: activityType)
        configuration.locationType = .outdoor
        let session: HKWorkoutSession
        do {
            session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
        } catch {
            Self.log.error("session creation failed: \(error.localizedDescription, privacy: .private)")
            scheduleRestart()
            return
        }
        let builder = session.associatedWorkoutBuilder()
        builder.dataSource = HKLiveWorkoutDataSource(
            healthStore: healthStore,
            workoutConfiguration: configuration
        )
        builder.delegate = self
        session.delegate = self
        let workout = LiveWorkout(session: session, builder: builder)
        liveWorkout = workout
        let startDate = Date()
        session.startActivity(with: startDate)
        let startGeneration = generation
        let builderId = ObjectIdentifier(builder)
        builder.beginCollection(withStart: startDate) { [weak self] success, error in
            guard !success else {
                return
            }
            let message = error?.localizedDescription ?? "unknown error"
            let isTakenOver = Self.isTakeover(error)
            Task { @MainActor in
                Self.log.error("beginCollection failed: \(message, privacy: .private)")
                guard let self, self.generation == startGeneration else {
                    return
                }
                self.handleSessionLost(builderId: builderId, isTakenOver: isTakenOver)
            }
        }
    }

    /// Whether [error] says that another app's workout runs instead.
    nonisolated static func isTakeover(_ error: Error?) -> Bool {
        return (error as? HKError)?.code == .errorAnotherWorkoutSessionStarted
    }

    /// Drops the current session. One that failed starts again, up to
    /// `maxRestarts` times; one another app took over does not, since that
    /// would end the other app's workout.
    @available(iOS 26.0, *)
    private func handleSessionLost(builderId: ObjectIdentifier, isTakenOver: Bool) {
        guard let workout = liveWorkout as? LiveWorkout,
              ObjectIdentifier(workout.builder) == builderId else {
            return
        }
        liveWorkout = nil
        workout.end()
        if isTakenOver {
            Self.log.info("another app started a workout; recording without its heart rate")
            onTakenOver?()
        } else {
            scheduleRestart()
        }
    }

    private func scheduleRestart() {
        guard #available(iOS 26.0, *), restartCount < Self.maxRestarts else {
            Self.log.error("giving up on HealthKit heart rate after repeated failures")
            return
        }
        restartCount += 1
        let startGeneration = generation
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard let self, self.generation == startGeneration else {
                return
            }
            self.beginSession()
        }
    }

    @available(iOS 26.0, *)
    fileprivate func record(bpm: Int, at date: Date, builderId: ObjectIdentifier) {
        guard let workout = liveWorkout as? LiveWorkout,
              ObjectIdentifier(workout.builder) == builderId else {
            return
        }
        samples = Self.appending((bpm, date), to: samples)
        restartCount = 0
        onSample?(bpm, date)
    }

    @available(iOS 26.0, *)
    fileprivate func sessionEnded(sessionId: ObjectIdentifier, isTakenOver: Bool) {
        guard let workout = liveWorkout as? LiveWorkout,
              ObjectIdentifier(workout.session) == sessionId else {
            return
        }
        handleSessionLost(builderId: ObjectIdentifier(workout.builder), isTakenOver: isTakenOver)
    }
}

@available(iOS 26.0, *)
private final class LiveWorkout {
    let session: HKWorkoutSession
    let builder: HKLiveWorkoutBuilder

    init(session: HKWorkoutSession, builder: HKLiveWorkoutBuilder) {
        self.session = session
        self.builder = builder
    }

    func end() {
        session.end()
        builder.discardWorkout()
    }
}

@available(iOS 26.0, *)
extension HealthKitHeartRateMonitor: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {
        guard toState == .ended || toState == .stopped else {
            return
        }
        // An error comes before the state it leads to, so the session is
        // already dropped after one. Without one, something other than this
        // app ended it.
        let sessionId = ObjectIdentifier(workoutSession)
        Task { @MainActor [weak self] in
            self?.sessionEnded(sessionId: sessionId, isTakenOver: true)
        }
    }

    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didFailWithError error: Error
    ) {
        let sessionId = ObjectIdentifier(workoutSession)
        let message = error.localizedDescription
        let isTakenOver = Self.isTakeover(error)
        Task { @MainActor [weak self] in
            Self.log.error("workout session failed: \(message, privacy: .private)")
            self?.sessionEnded(sessionId: sessionId, isTakenOver: isTakenOver)
        }
    }
}

@available(iOS 26.0, *)
extension HealthKitHeartRateMonitor: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilder(
        _ workoutBuilder: HKLiveWorkoutBuilder,
        didCollectDataOf collectedTypes: Set<HKSampleType>
    ) {
        let heartRate = HKQuantityType(.heartRate)
        guard collectedTypes.contains(heartRate),
              let statistics = workoutBuilder.statistics(for: heartRate),
              let quantity = statistics.mostRecentQuantity(),
              let interval = statistics.mostRecentQuantityDateInterval() else {
            return
        }
        let bpm = Int(quantity.doubleValue(for: .count().unitDivided(by: .minute())).rounded())
        let builderId = ObjectIdentifier(workoutBuilder)
        Task { @MainActor [weak self] in
            self?.record(bpm: bpm, at: interval.end, builderId: builderId)
        }
    }

    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}
}
