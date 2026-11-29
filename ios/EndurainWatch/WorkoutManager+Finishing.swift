import Foundation
import HealthKit

// MARK: - Finishing

extension WorkoutManager {
    func finish(at endDate: Date) async {
        guard let recording else {
            detach()
            phase = .idle
            return
        }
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
            try PhoneLink.shared.enqueue(data, sessionId: recording.sessionId)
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
