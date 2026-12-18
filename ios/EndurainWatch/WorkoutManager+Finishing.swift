import Foundation
import HealthKit

// MARK: - Finishing

extension WorkoutManager {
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

    /// Ends the session and finishes with what was recorded after HealthKit
    /// reports that the session failed. Before the workout runs it only
    /// cleans up. Late state changes of the failed session find nothing left
    /// to finish.
    func handleSessionFailure(_ error: Error, from sessionId: ObjectIdentifier) async {
        guard isCurrent(sessionId) else { return }
        let message = String(localized: "The workout session stopped unexpectedly.")
        switch phase {
        case .countingDown:
            cancelCountdown()
            showError(message)
        case .starting:
            failStart(session: startingSession ?? session, error: error)
        case .running, .paused, .ending:
            guard let session else { return }
            showError(message)
            session.end()
            await finish(at: Date())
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
    /// failure, say) never replaces the summary or queues it again.
    func finish(at endDate: Date) async {
        endTimeoutTask?.cancel()
        endTimeoutTask = nil
        guard !isFinishing else { return }
        guard let recording else {
            if case .finished = phase { return }
            detach()
            phase = .idle
            return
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
        await enqueueHandoff(
            recording: recording,
            points: recordedPoints,
            heartRates: route.heartRates,
            endedAt: endDate,
            elapsedSeconds: elapsed,
            distanceMeters: distanceMeters,
            healthWorkoutId: health.workoutId
        )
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
    /// it is not, the recording stays on the watch for the next launch.
    ///
    /// The workout is encoded and written on the recording writer's queue,
    /// not on the main actor, and the stored recording is forgotten there in
    /// the same step. The step is posted before this suspends, so a workout
    /// started while it runs comes after it and is kept.
    @discardableResult
    func enqueueHandoff(
        recording: WatchRecording,
        points: [WatchRecordedPoint],
        heartRates: [WatchHeartRateReading],
        endedAt: Date,
        elapsedSeconds: TimeInterval,
        distanceMeters: Double?,
        healthWorkoutId: String?
    ) async -> Bool {
        let phoneLink = phoneLink
        let writer = writer
        do {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                writer.postHandOff({
                    let data = try WatchHandoffBuilder.data(
                        recording: recording,
                        points: points,
                        heartRates: heartRates,
                        distanceMeters: distanceMeters,
                        endedAt: endedAt,
                        elapsedSeconds: elapsedSeconds,
                        healthWorkoutId: healthWorkoutId
                    )
                    try phoneLink.enqueue(data, sessionId: recording.sessionId)
                }, completion: { continuation.resume(with: $0) })
            }
            glance.saveLastWorkout(WorkoutGlance.LastWorkout(
                activityType: recording.activityType,
                endedAt: endedAt,
                elapsedSeconds: elapsedSeconds,
                distanceMeters: distanceMeters
            ))
            return true
        } catch {
            // The recording stays on disk; the next launch finishes it again.
            Self.log.error("Could not queue the workout: \(error.localizedDescription, privacy: .private)")
            showError(String(localized: "The workout could not be queued for your iPhone. It will be retried."))
            return false
        }
    }

    func persistRecording() {
        guard let recording else { return }
        writer.postRecording(recording)
    }
}
