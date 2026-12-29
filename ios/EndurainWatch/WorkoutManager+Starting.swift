import Foundation
import HealthKit
import WatchKit

/// A workout that is being started: its HealthKit session, which records
/// nothing yet, and the countdown before it does.
@MainActor
final class WorkoutPreparation {
    struct Prepared {
        let session: HKWorkoutSession
        let builder: HKLiveWorkoutBuilder
        let type: WatchActivityType
    }

    /// The workout being started; nil once it records or was abandoned.
    private(set) var current: Prepared?

    private let healthStore: HKHealthStore
    private var countdownTask: Task<Void, Never>?

    init(healthStore: HKHealthStore) {
        self.healthStore = healthStore
    }

    /// Creates the session of a workout of [type].
    func prepare(_ type: WatchActivityType) throws -> Prepared {
        let configuration = WorkoutHealthKit.configuration(for: type)
        let session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
        let builder = session.associatedWorkoutBuilder()
        builder.dataSource = HKLiveWorkoutDataSource(
            healthStore: healthStore,
            workoutConfiguration: configuration
        )
        let prepared = Prepared(session: session, builder: builder, type: type)
        current = prepared
        return prepared
    }

    /// Counts down to [endsAt], tapping the wrist, then calls [onFinished]
    /// unless the countdown was stopped.
    func countDown(until endsAt: Date, onFinished: @escaping @MainActor () async -> Void) {
        // A prepared session keeps the app running when the wrist is lowered
        // and warms up the sensors; collection only begins at zero.
        current?.session.prepare()
        countdownTask = Task { [weak self] in
            await WorkoutCountdown.run(until: endsAt)
            guard !Task.isCancelled else { return }
            self?.countdownTask = nil
            await onFinished()
        }
    }

    func stopCountdown() {
        countdownTask?.cancel()
        countdownTask = nil
    }

    /// Lets go of a workout that records from now on.
    func handOver() {
        stopCountdown()
        current = nil
    }

    /// Ends the session of a workout that will not record.
    func abandon() {
        stopCountdown()
        current?.session.end()
        current = nil
    }
}

// MARK: - Starting

extension WorkoutManager {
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
        do {
            try await requestAccess()
            let prepared = try preparation.prepare(type)
            // Heard from now on, so a session that stops during the countdown
            // ends the start instead of leaving it to count down for nothing.
            prepared.session.delegate = self
            if countdownSeconds > 0 {
                beginCountdown(prepared)
            } else {
                await begin(prepared)
            }
        } catch {
            failStart(error)
        }
    }

    /// Starts the workout now instead of waiting for the countdown.
    func skipCountdown() {
        guard case .countingDown = phase, let prepared = preparation.current else { return }
        preparation.stopCountdown()
        // Bound to this countdown: if it is cancelled and another one starts
        // before the task runs, the task must not start the new one early.
        Task { await finishCountdown(of: prepared) }
    }

    /// Stops the countdown without recording anything.
    func cancelCountdown() {
        guard case .countingDown = phase else { return }
        preparation.abandon()
        location.stop()
        activityType = nil
        phase = .idle
    }

    private func beginCountdown(_ prepared: WorkoutPreparation.Prepared) {
        activityType = prepared.type
        // Warm up GPS too. `record` ignores fixes until the workout runs.
        location.start()
        let endsAt = Date().addingTimeInterval(TimeInterval(countdownSeconds))
        phase = .countingDown(endsAt: endsAt)
        preparation.countDown(until: endsAt) { [weak self] in
            await self?.finishCountdown(of: prepared)
        }
    }

    private func finishCountdown(of prepared: WorkoutPreparation.Prepared) async {
        guard case .countingDown = phase, preparation.current?.session === prepared.session else { return }
        phase = .starting
        await begin(prepared)
        if phase == .running {
            WKInterfaceDevice.current().play(.start)
        }
    }

    /// Records [prepared] from now on, or tells the user it could not start.
    ///
    /// The session can stop while this waits. The start, or the workout, was
    /// ended then and the user told, so there is nothing left to do here.
    private func begin(_ prepared: WorkoutPreparation.Prepared) async {
        let sessionId = ObjectIdentifier(prepared.session)
        let start = Date()
        let recording = WatchRecording(
            sessionId: UUID().uuidString,
            activityType: prepared.type,
            startedAt: start,
            autoPause: phoneLink.autoPauseSettings,
            splitInterval: splitInterval(for: prepared.type),
            account: phoneLink.account
        )
        do {
            try await writer.begin(recording)
            guard isCurrent(sessionId) else { return }
            attach(
                session: prepared.session,
                builder: prepared.builder,
                recording: recording,
                points: [],
                heartRates: []
            )
            prepared.session.startActivity(with: start)
            try await prepared.builder.beginCollection(at: start)
            guard isCurrent(sessionId) else { return }
            collectionBegan(at: start)
        } catch {
            guard isCurrent(sessionId) else { return }
            failStart(error)
        }
    }

    /// Shows the workout HealthKit collects from [start] on. A pause or an end
    /// that came while the collection began stands.
    func collectionBegan(at start: Date) {
        signals.expectHeartRate(from: start)
        if phase == .starting {
            phase = .running
        }
        location.start()
    }

    /// Ends the workout being started, forgets it and tells the user.
    func failStart(_ error: Error) {
        Self.log.error("Could not start a workout: \(error.localizedDescription, privacy: .private)")
        preparation.abandon()
        session?.end()
        writer.postClear()
        detach()
        phase = .idle
        showError(String(localized: "The workout could not be started."))
    }
}
