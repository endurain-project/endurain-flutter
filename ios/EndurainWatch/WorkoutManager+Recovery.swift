import Foundation
import HealthKit

// MARK: - Recovery

extension WorkoutManager {
    /// Shown when the restore could not tell whether HealthKit still runs the
    /// workout; dismissing it tries again.
    static var restoreFailedMessage: String {
        return String(localized: "Couldn't check your workout. Tap OK to try again.")
    }

    /// Called at launch: resumes a workout that was running when the app was
    /// killed, or finishes and sends it when HealthKit no longer has it.
    ///
    /// A failed recovery query says nothing about whether HealthKit still
    /// runs the workout, and finishing it then could save a second,
    /// overlapping one. It is retried with backoff; when it keeps failing,
    /// the stored recording is kept and a notice offers another try, as on
    /// Wear OS (`WorkoutRestorer`).
    func restoreUnfinishedRecording() {
        guard session == nil, phase == .idle else { return }
        // Blocks starting a new workout, which would replace the saved one,
        // while the recording loads off the main actor and HealthKit is asked.
        phase = .starting
        Task { await restore() }
    }

    private func restore() async {
        guard let saved = await writer.load() else {
            endRestore()
            return
        }
        guard let recovered = await recoverSessionRetrying() else {
            endRestore()
            restoreFailed = true
            showError(Self.restoreFailedMessage)
            return
        }
        // `recoverActiveWorkout` may have adopted the session meanwhile.
        guard session == nil else { return }
        if let session = recovered {
            adopt(session, in: session.state, saved: saved)
            endRestore()
        } else {
            await finishInterrupted(saved.recording, points: saved.points, heartRates: saved.heartRates)
        }
    }

    /// The session HealthKit still runs, `.some(nil)` when it runs none, or
    /// `nil` when it could not be asked after the [restoreBackoff] retries.
    private func recoverSessionRetrying() async -> HKWorkoutSession?? {
        var attempt = 0
        while true {
            do {
                return .some(try await recoverSession())
            } catch {
                Self.log.error(
                    "Could not check for a running workout: \(error.localizedDescription, privacy: .private)"
                )
            }
            guard attempt < restoreBackoff.count else { return nil }
            try? await Task.sleep(for: restoreBackoff[attempt])
            attempt += 1
        }
    }

    /// Lets a new workout start again, unless the restore adopted one.
    private func endRestore() {
        if session == nil, phase == .starting {
            phase = .idle
        }
    }

    /// Called by watchOS when it relaunched the app for a running workout.
    func recoverActiveWorkout() {
        guard session == nil else { return }
        Task {
            guard let recovered = try? await recoverSession() else { return }
            let saved = await writer.load()
            guard session == nil else { return }
            adopt(recovered, in: recovered.state, saved: saved)
        }
    }

    /// Records [session], recovered in [state], from where the [saved]
    /// recording left off, its points and heart-rate log included.
    func adopt(
        _ session: HKWorkoutSession,
        in state: HKWorkoutSessionState,
        saved: (recording: WatchRecording, points: [WatchRecordedPoint], heartRates: [WatchHeartRateReading])?
    ) {
        if state == .prepared || state == .notStarted {
            // Left over from a countdown the app never finished: nothing was
            // recorded, so drop it rather than start a workout unasked.
            session.end()
            return
        }
        var recording: WatchRecording
        let savedPoints: [WatchRecordedPoint]
        let savedHeartRates: [WatchHeartRateReading]
        if let saved {
            recording = saved.recording
            savedPoints = saved.points
            savedHeartRates = saved.heartRates
        } else {
            // HealthKit kept a session the store never saw (a crash right
            // after it started): record it from here on.
            let type = WorkoutHealthKit.activityType(for: session.workoutConfiguration)
            let started = WatchRecording(
                sessionId: UUID().uuidString,
                activityType: type,
                startedAt: session.startDate ?? Date(),
                autoPause: phoneLink.autoPauseSettings,
                splitInterval: splitInterval(for: type),
                account: phoneLink.account
            )
            writer.post("save the recovered workout") { try $0.begin(started) }
            recording = started
            savedPoints = []
            savedHeartRates = []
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
        switch state {
        case .paused:
            let pausedAt = WorkoutHealthKit.lastTransition(in: builder.workoutEvents, pausing: true)
            recording.pause(at: min(pausedAt ?? now, now))
        case .running:
            let resumedAt = WorkoutHealthKit.lastTransition(in: builder.workoutEvents, pausing: false)
            recording.resume(at: min(resumedAt ?? now, now))
        default:
            break
        }
        writer.postRecording(recording)
        attach(
            session: session,
            builder: builder,
            recording: recording,
            points: savedPoints,
            heartRates: savedHeartRates
        )

        switch state {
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

    /// Sends a recording whose HealthKit session is gone, tells the user, who
    /// did not end it and may not be looking at the watch, then saves it to
    /// Health, where the lost session left nothing.
    ///
    /// The iPhone's copy comes first: the user can start another workout while
    /// HealthKit saves this one, and by then the stored recording is done with.
    func finishInterrupted(
        _ recording: WatchRecording,
        points: [WatchRecordedPoint],
        heartRates: [WatchHeartRateReading]
    ) async {
        let end = WatchHandoffBuilder.endOfInterruptedRecording(recording, points: points, heartRates: heartRates)
        let elapsed = recording.elapsedSeconds(at: end)
        if points.isEmpty && heartRates.isEmpty && elapsed < 1 {
            writer.postClear()
            endRestore()
            return
        }
        let handoff = FinishedHandoff(
            recording: recording,
            points: points,
            heartRates: heartRates,
            endedAt: end,
            elapsedSeconds: elapsed,
            // The last distance the live builder reported before the crash.
            distanceMeters: recording.distanceMeters,
            healthWorkoutId: nil,
            isInterrupted: true
        )
        let isQueued = await enqueueHandoff(handoff)
        // Only now can a new workout start: it replaces the stored recording,
        // unless this one could not be queued and `start` queues it first.
        endRestore()
        if isQueued {
            await completeInterrupted(handoff)
        }
    }

    /// Tells the user a queued workout ended early and saves it to Health.
    func completeInterrupted(_ handoff: FinishedHandoff) async {
        notifyEndedEarly()
        // Without points or heart-rate readings the end is unknown, so there
        // is no workout to save.
        guard handoff.endedAt > handoff.recording.startedAt else { return }
        do {
            try await saveInterrupted(handoff.recording, handoff.points, handoff.endedAt)
        } catch {
            Self.log.error(
                "Could not save an interrupted workout to Health: \(error.localizedDescription, privacy: .private)"
            )
            showError(String(localized: "The workout could not be saved to Health. Endurain still gets it."))
        }
    }
}
