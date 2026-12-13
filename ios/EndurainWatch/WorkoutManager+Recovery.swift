import Foundation
import HealthKit

// MARK: - Recovery

extension WorkoutManager {
    /// Called at launch: resumes a workout that was running when the app was
    /// killed, or finishes and sends it when HealthKit no longer has it.
    ///
    /// A failed recovery query says nothing about whether HealthKit still
    /// runs the workout, and finishing it then could save a second,
    /// overlapping one. The stored recording is kept for the next launch.
    func restoreUnfinishedRecording() {
        guard session == nil, phase == .idle, let saved = store.load() else {
            return
        }
        healthStore.recoverActiveWorkoutSession { [weak self] recovered, error in
            Task { @MainActor in
                guard let self, self.session == nil else { return }
                if let recovered {
                    self.adopt(recovered, saved: saved)
                } else if let error {
                    Self.log.error(
                        "Could not check for a running workout: \(error.localizedDescription, privacy: .private)"
                    )
                } else {
                    await self.finishInterrupted(saved.recording, points: saved.points)
                }
            }
        }
    }

    /// Called by watchOS when it relaunched the app for a running workout.
    func recoverActiveWorkout() {
        guard session == nil else { return }
        healthStore.recoverActiveWorkoutSession { [weak self] recovered, _ in
            Task { @MainActor in
                guard let self, self.session == nil, let recovered else { return }
                self.adopt(recovered, saved: self.store.load())
            }
        }
    }

    private func adopt(
        _ session: HKWorkoutSession,
        saved: (recording: WatchRecording, points: [WatchRecordedPoint])?
    ) {
        if session.state == .prepared || session.state == .notStarted {
            // Left over from a countdown the app never finished: nothing was
            // recorded, so drop it rather than start a workout unasked.
            session.end()
            return
        }
        var recording: WatchRecording
        let savedPoints: [WatchRecordedPoint]
        if let saved {
            recording = saved.recording
            savedPoints = saved.points
        } else {
            // HealthKit kept a session the store never saw (a crash right
            // after it started): record it from here on.
            recording = WatchRecording(
                sessionId: UUID().uuidString,
                activityType: WorkoutHealthKit.activityType(for: session.workoutConfiguration),
                startedAt: session.startDate ?? Date(),
                autoPause: phoneLink.autoPauseSettings
            )
            try? store.begin(recording)
            savedPoints = []
        }
        let builder = session.associatedWorkoutBuilder()
        if builder.dataSource == nil {
            builder.dataSource = HKLiveWorkoutDataSource(
                healthStore: healthStore,
                workoutConfiguration: session.workoutConfiguration
            )
        }
        let now = Date()
        // A pause or resume the app had no time to save happened when the
        // builder's events say, not now: the recording's clock is what the
        // handoff reports.
        switch session.state {
        case .paused:
            let pausedAt = WorkoutHealthKit.lastTransition(in: builder.workoutEvents, pausing: true)
            recording.pause(at: min(pausedAt ?? now, now))
        case .running:
            let resumedAt = WorkoutHealthKit.lastTransition(in: builder.workoutEvents, pausing: false)
            recording.resume(at: min(resumedAt ?? now, now))
        default:
            break
        }
        try? store.update(recording)
        attach(session: session, builder: builder, recording: recording, points: savedPoints)

        switch session.state {
        case .paused:
            phase = .paused
            if recording.pausedAutomatically {
                // Movement ends an automatic pause, so it needs the GPS.
                location.start()
            }
        case .ended, .stopped:
            phase = .ending
            Task { await finish(at: session.endDate ?? now) }
        default:
            phase = .running
            signals.expectHeartRate(from: now)
            location.start()
            scheduleStationaryAutoPause()
        }
    }

    /// Sends a recording whose HealthKit session is gone, then saves it to
    /// Health, where the lost session left nothing.
    ///
    /// The iPhone's copy comes first: the user can start another workout while
    /// HealthKit saves this one, and by then the stored recording is done with.
    func finishInterrupted(_ recording: WatchRecording, points: [WatchRecordedPoint]) async {
        let end = WatchHandoffBuilder.endOfInterruptedRecording(recording, points: points)
        let elapsed = recording.elapsedSeconds(at: end)
        if points.isEmpty && elapsed < 1 {
            store.clear()
            return
        }
        let isQueued = enqueueHandoff(
            recording: recording,
            points: points,
            endedAt: end,
            elapsedSeconds: elapsed,
            // Only the live builder knew the distance.
            distanceMeters: nil,
            healthWorkoutId: nil
        )
        // Without points the end is unknown, so there is no workout to save.
        guard isQueued, end > recording.startedAt else { return }
        do {
            try await saveInterrupted(recording, points, end)
        } catch {
            Self.log.error(
                "Could not save an interrupted workout to Health: \(error.localizedDescription, privacy: .private)"
            )
            errorMessage = String(localized: "The workout could not be saved to Health. Endurain still gets it.")
        }
    }
}
