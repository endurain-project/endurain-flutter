import Foundation
import HealthKit

// MARK: - Finishing

extension WorkoutManager {
    /// The session ended without an error although the user did not end it.
    struct EndedEarly: Error {}

    struct Summary: Equatable {
        let activityType: WatchActivityType
        let elapsedSeconds: TimeInterval
        let distanceMeters: Double?
        let hasRoute: Bool
        let isSavedToHealth: Bool
        let caloriesKilocalories: Double?
        /// Every lap, the last one ending with the workout; none without a
        /// Lap press.
        let laps: [WorkoutLap]
    }

    /// A finished workout to queue for the iPhone.
    struct FinishedHandoff {
        let recording: WatchRecording
        let points: [WatchRecordedPoint]
        let heartRates: [WatchHeartRateReading]
        let endedAt: Date
        let elapsedSeconds: TimeInterval
        let distanceMeters: Double?
        let healthWorkoutId: String?
        /// Whether its HealthKit session was gone, so the user did not end it
        /// and Health does not have it yet.
        var isInterrupted = false
    }

    /// Ends the session, finishes with what was recorded by [date] and tells
    /// the user why after HealthKit reports that the session failed. Before
    /// the workout runs it only cleans up. A session HealthKit reports again
    /// while its workout is being finished was already told about.
    func handleSessionFailure(
        _ error: Error,
        from sessionId: ObjectIdentifier,
        at date: Date = Date()
    ) async {
        guard isCurrent(sessionId), !isFinishing else { return }
        let message = (error as? HKError)?.code == .errorAnotherWorkoutSessionStarted
            ? String(localized: "Another app started a workout, which ended this one.")
            : String(localized: "The workout session stopped unexpectedly.")
        switch phase {
        case .countingDown:
            cancelCountdown()
            showError(message)
        case .starting:
            failStart(error)
        case .running, .paused, .ending:
            guard let session else { return }
            let isEndedByUser = phase == .ending
            showError(message)
            session.end()
            let isQueued = await finish(at: date)
            if isQueued, !isEndedByUser {
                // They may not be looking at the watch.
                notifyEndedEarly()
            }
        case .idle, .finished:
            break
        }
    }

    /// Finishes with what was recorded when the `.ended` state never arrives.
    func scheduleEndTimeout() {
        endTimeoutTask?.cancel()
        endTimeoutTask = Task { [weak self, endTimeout] in
            try? await Task.sleep(for: endTimeout)
            guard !Task.isCancelled, let self, self.phase == .ending else { return }
            Self.log.warning("The workout end was never reported")
            // finish() cancels the pending timeout; this task must not cancel itself.
            self.endTimeoutTask = nil
            await self.finish(at: Date())
        }
    }

    /// Queues the workout once: a second call (a late `.ended` after a
    /// failure, say) never replaces the summary or queues it again. Returns
    /// whether this call queued it.
    @discardableResult
    func finish(at endDate: Date) async -> Bool {
        endTimeoutTask?.cancel()
        endTimeoutTask = nil
        guard !isFinishing else { return false }
        guard let recording else {
            if case .finished = phase { return false }
            detach()
            phase = .idle
            return false
        }
        isFinishing = true
        defer { isFinishing = false }
        location.stop()
        route.flush()

        // The recording's clock, not the builder's: it is what the watch
        // showed, and it starts an automatic pause when movement stopped.
        let elapsed = recording.elapsedSeconds(at: endDate)
        let health = await saveToHealth(sessionId: recording.sessionId, endedAt: endDate)

        let recordedPoints = route.points
        let isQueued = await enqueueHandoff(FinishedHandoff(
            recording: recording,
            points: recordedPoints,
            heartRates: route.heartRates,
            endedAt: endDate,
            elapsedSeconds: elapsed,
            distanceMeters: distanceMeters,
            healthWorkoutId: health.workoutId
        ))
        let summary = Summary(
            activityType: recording.activityType,
            elapsedSeconds: elapsed,
            distanceMeters: distanceMeters,
            hasRoute: !recordedPoints.isEmpty,
            isSavedToHealth: health.isSaved,
            caloriesKilocalories: caloriesKilocalories,
            laps: recording.laps.isEmpty ? [] : WorkoutLap.laps(
                recording.laps,
                end: WorkoutLap.End(elapsedSeconds: Int(elapsed), distanceMeters: distanceMeters)
            )
        )
        detach()
        phase = .finished(summary)
        return isQueued
    }

    /// Saves the workout and its route to Health. Endurain gets the workout
    /// whether or not this succeeds.
    ///
    /// On a locked watch HealthKit saves the workout but cannot return it, so
    /// a saved workout can come without an id.
    private func saveToHealth(
        sessionId: String,
        endedAt: Date
    ) async -> (isSaved: Bool, workoutId: String?) {
        guard let builder else { return (false, nil) }
        await route.waitForRoute()
        await addMeasuredDistance(to: builder)
        do {
            try await builder.endCollection(at: endedAt)
            try await builder.addMetadata(HealthWorkoutWriter.metadata(syncIdentifier: sessionId))
            let workout = try await builder.finishWorkout()
            return (true, workout?.uuid.uuidString)
        } catch {
            Self.log.error("Could not save the workout to Health: \(error.localizedDescription, privacy: .private)")
            return (false, nil)
        }
    }

    /// Queues the workout for the iPhone. Returns whether it is queued; when
    /// it is not, the recording stays on the watch for the next start
    /// (`queueKeptWorkout`) or launch.
    ///
    /// The workout is encoded and written on the recording writer's queue,
    /// not on the main actor, and the stored recording is forgotten there in
    /// the same step. The step is posted before this suspends, so a workout
    /// started while it runs comes after it and is kept.
    @discardableResult
    func enqueueHandoff(_ handoff: FinishedHandoff) async -> Bool {
        let phoneLink = phoneLink
        let writer = writer
        let glance = glance
        do {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                writer.postHandOff({
                    let data = try WatchHandoffBuilder.data(
                        recording: handoff.recording,
                        points: handoff.points,
                        heartRates: handoff.heartRates,
                        distanceMeters: handoff.distanceMeters,
                        endedAt: handoff.endedAt,
                        elapsedSeconds: handoff.elapsedSeconds,
                        healthWorkoutId: handoff.healthWorkoutId
                    )
                    try phoneLink.enqueue(data, sessionId: handoff.recording.sessionId)
                    glance.saveLastWorkout(WorkoutGlance.LastWorkout(
                        activityType: handoff.recording.activityType,
                        endedAt: handoff.endedAt,
                        elapsedSeconds: handoff.elapsedSeconds,
                        distanceMeters: handoff.distanceMeters
                    ))
                }, completion: { continuation.resume(with: $0) })
            }
            keptHandoff = nil
            return true
        } catch {
            keptHandoff = handoff
            Self.log.error("Could not queue the workout: \(error.localizedDescription, privacy: .private)")
            showError(String(localized: "The workout could not be queued for your iPhone. It will be retried."))
            return false
        }
    }

    /// Queues the finished workout an earlier try could not. Returns false
    /// when that fails again: a new workout must not start then, because it
    /// would replace the stored recording.
    func queueKeptWorkout() async -> Bool {
        guard let kept = keptHandoff else { return true }
        guard await enqueueHandoff(kept) else { return false }
        if kept.isInterrupted {
            // The new workout does not wait for Health to save this one.
            Task { await completeInterrupted(kept) }
        }
        return true
    }

    func persistRecording() {
        guard let recording else { return }
        writer.postRecording(recording)
    }
}
