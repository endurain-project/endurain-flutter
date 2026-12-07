import Foundation
import HealthKit

// MARK: - Finishing

extension WorkoutManager {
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
            errorMessage = message
        case .starting:
            failStart(session: startingSession ?? session, error: error)
        case .running, .paused, .ending:
            guard let session else { return }
            errorMessage = message
            session.end()
            await finish(at: Date())
        case .idle, .finished:
            break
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
        var healthWorkoutId: String?
        if let builder {
            do {
                try await builder.endCollection(at: endDate)
                if let workout = try await builder.finishWorkout() {
                    healthWorkoutId = workout.uuid.uuidString
                    await route.finishRoute(with: workout)
                }
            } catch {
                // Saving to HealthKit is not required to keep the workout:
                // Endurain still gets it below.
                Self.log.error("Could not save the workout to Health: \(error.localizedDescription, privacy: .private)")
            }
        }

        let recordedPoints = route.points
        enqueueHandoff(
            recording: recording,
            points: recordedPoints,
            endedAt: endDate,
            elapsedSeconds: elapsed,
            distanceMeters: distanceMeters,
            healthWorkoutId: healthWorkoutId
        )
        let summary = Summary(
            activityType: recording.activityType,
            elapsedSeconds: elapsed,
            distanceMeters: distanceMeters,
            hasRoute: !recordedPoints.isEmpty
        )
        detach()
        phase = .finished(summary)
    }

    func enqueueHandoff(
        recording: WatchRecording,
        points: [WatchRecordedPoint],
        endedAt: Date,
        elapsedSeconds: TimeInterval,
        distanceMeters: Double?,
        healthWorkoutId: String?
    ) {
        do {
            let data = try WatchHandoffBuilder.data(
                recording: recording,
                points: points,
                endedAt: endedAt,
                elapsedSeconds: elapsedSeconds,
                healthWorkoutId: healthWorkoutId
            )
            try phoneLink.enqueue(data, sessionId: recording.sessionId)
            store.clear()
            glance.saveLastWorkout(WorkoutGlance.LastWorkout(
                activityType: recording.activityType,
                endedAt: endedAt,
                elapsedSeconds: elapsedSeconds,
                distanceMeters: distanceMeters
            ))
        } catch {
            // The recording stays on disk; the next launch finishes it again.
            Self.log.error("Could not queue the workout: \(error.localizedDescription, privacy: .private)")
            errorMessage = String(localized: "The workout could not be queued for your iPhone. It will be retried.")
        }
    }

    func persistRecording() {
        guard let recording else { return }
        do {
            try store.update(recording)
        } catch {
            Self.log.error("Could not save the workout state: \(error.localizedDescription, privacy: .private)")
        }
    }
}
