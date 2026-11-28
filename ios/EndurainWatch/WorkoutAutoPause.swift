import CoreLocation
import Foundation

/// Movement-based automatic pause and resume of a watch workout, with the
/// auto-pause setting the workout started with.
///
/// Runs the `MovementAutoPauseDetector` the iPhone recorder uses on the
/// workout's GPS fixes. Only a pause it caused is ended by movement: a
/// workout the user paused stays paused until the user resumes it.
final class WorkoutAutoPause {
    /// What a batch of fixes means for the workout.
    struct Outcome {
        /// Fixes of a running workout to add to the track. The fix that
        /// triggers an automatic pause, and those after it, are left out.
        var fixesToRecord: [CLLocation] = []
        var transition: MovementAutoPauseTransition = .none
    }

    private let detector: MovementAutoPauseDetector

    /// Starts timing stillness at [now].
    init(settings: WatchAutoPauseSettings, now: Date) {
        detector = MovementAutoPauseDetector(config: MovementAutoPauseConfig(
            enabled: settings.enabled,
            pauseDelayMillis: Int64(settings.delaySeconds) * 1000
        ))
        restart(at: now)
    }

    /// Times stillness from [date] with no movement history, for a workout
    /// the user resumed, so stillness from before the pause cannot pause it
    /// again at once.
    func restart(at date: Date) {
        detector.reset(movementAtMillis: Self.millis(date))
    }

    /// Feeds [locations], received while [recording] runs or is paused.
    func handle(_ locations: [CLLocation], for recording: WatchRecording) -> Outcome {
        guard recording.isPaused else {
            return running(locations)
        }
        guard recording.pausedAutomatically else {
            return Outcome()
        }
        for location in locations {
            let transition = detector.onAutoPausedPoint(Self.sample(location))
            if case .autoResume = transition {
                return Outcome(transition: transition)
            }
        }
        return Outcome()
    }

    private func running(_ locations: [CLLocation]) -> Outcome {
        var outcome = Outcome()
        for location in locations {
            let transition = detector.onActivePoint(Self.sample(location))
            if case .autoPause = transition {
                outcome.transition = transition
                return outcome
            }
            outcome.fixesToRecord.append(location)
        }
        return outcome
    }

    private static func sample(_ location: CLLocation) -> MovementSample {
        return MovementSample(location, millis: millis(location.timestamp))
    }

    private static func millis(_ date: Date) -> Int64 {
        return Int64(date.timeIntervalSince1970 * 1000)
    }
}
