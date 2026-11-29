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
        /// Fixes to add to the track. For a running workout the fix that
        /// triggers an automatic pause, and those after it, are left out;
        /// for an automatic resume it is the fix that triggered it, the
        /// first of the new segment, as on the iPhone.
        var fixesToRecord: [CLLocation] = []
        var transition: MovementAutoPauseTransition = .none
    }

    private let config: MovementAutoPauseConfig
    private let detector: MovementAutoPauseDetector

    /// Whether the newest fix of a running workout was an accurate one
    /// showing no movement. Only then does a gap in the fixes mean the user
    /// stands still; after a moving fix it is more likely a GPS outage, which
    /// must not pause the workout.
    private var stillSinceLastMovement = false

    /// Starts timing stillness at [now].
    init(settings: WatchAutoPauseSettings, now: Date) {
        config = MovementAutoPauseConfig(
            enabled: settings.enabled,
            pauseDelayMillis: Int64(settings.delaySeconds) * 1000
        )
        detector = MovementAutoPauseDetector(config: config)
        restart(at: now)
    }

    /// Times stillness from [date] with no movement history, for a workout
    /// the user resumed, so stillness from before the pause cannot pause it
    /// again at once.
    func restart(at date: Date) {
        detector.reset(movementAtMillis: Self.millis(date))
        stillSinceLastMovement = false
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
                stillSinceLastMovement = false
                return Outcome(fixesToRecord: [location], transition: transition)
            }
        }
        return Outcome()
    }

    /// When stillness reaches the pause delay if no movement arrives first,
    /// or nil with auto-pause off or no still fix since the last movement.
    /// Core Location can stop delivering fixes while the watch stands still,
    /// so the workout schedules [stationary] for this time instead of
    /// waiting for a fix.
    var pauseDueDate: Date? {
        guard stillSinceLastMovement else { return nil }
        return detector.autoPauseDueAtMillis.map(Self.date(fromMillis:))
    }

    /// Times stillness to [date] without a fix; `.autoPause` once it reached
    /// the delay, and only after a still fix (see [stillSinceLastMovement]).
    func stationary(at date: Date) -> MovementAutoPauseTransition {
        guard stillSinceLastMovement else { return .none }
        return detector.onStationary(atMillis: Self.millis(date))
    }

    /// When an automatic pause reported at [date] starts: when movement
    /// last stopped, so the stillness delay is not counted as active time,
    /// but not before the current run of the clock, [runStartedAt].
    func pauseDate(at date: Date, runStartedAt: Date?) -> Date {
        var pausedAt = min(detector.lastMovementAtMillis.map(Self.date(fromMillis:)) ?? date, date)
        if let runStartedAt {
            pausedAt = max(pausedAt, min(runStartedAt, date))
        }
        return pausedAt
    }

    private func running(_ locations: [CLLocation]) -> Outcome {
        var outcome = Outcome()
        for location in locations {
            let sample = Self.sample(location)
            let transition = detector.onActivePoint(sample)
            // A moving fix moves the detector's last movement to its own time.
            let moved = detector.lastMovementAtMillis == sample.timestampMillis
            if moved {
                stillSinceLastMovement = false
            } else if isAccurate(location) {
                stillSinceLastMovement = true
            }
            if case .autoPause = transition {
                outcome.transition = transition
                return outcome
            }
            outcome.fixesToRecord.append(location)
        }
        return outcome
    }

    /// Accurate enough for the detector to trust the fix's speed.
    private func isAccurate(_ location: CLLocation) -> Bool {
        return location.horizontalAccuracy >= 0 && location.horizontalAccuracy <= config.maxAccuracyMeters
    }

    private static func sample(_ location: CLLocation) -> MovementSample {
        return MovementSample(location, millis: millis(location.timestamp))
    }

    private static func millis(_ date: Date) -> Int64 {
        return Int64(date.timeIntervalSince1970 * 1000)
    }

    private static func date(fromMillis millis: Int64) -> Date {
        return Date(timeIntervalSince1970: Double(millis) / 1000)
    }
}
