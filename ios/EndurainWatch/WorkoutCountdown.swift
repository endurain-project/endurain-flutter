import Foundation
import WatchKit

/// The start countdown's choices, arithmetic and wrist taps
/// (`test/fixtures/start_countdown_vectors.json`).
enum WorkoutCountdown {
    /// Start countdown choices in seconds; 0 starts right away.
    static let options = [0, 3, 5, 10]

    /// The last seconds of the countdown that tap the wrist.
    static let cueSeconds = 3

    /// [stored] when it is one of [options], otherwise 0 (no countdown).
    static func sanitize(_ stored: Int) -> Int {
        return options.contains(stored) ? stored : 0
    }

    /// Whole seconds left until [endsAt] as of [now], rounded up so 1 shows
    /// until the very end; 0 once it has passed.
    static func remainingSeconds(until endsAt: Date, now: Date = Date()) -> Int {
        let left = endsAt.timeIntervalSince(now)
        return left > 0 ? Int(left.rounded(.up)) : 0
    }

    /// Waits until [endsAt], tapping the wrist once for each of the last
    /// [cueSeconds] seconds. Returns early when the task is cancelled.
    @MainActor
    static func run(until endsAt: Date) async {
        var lastCue: Int?
        while !Task.isCancelled {
            let seconds = remainingSeconds(until: endsAt)
            if seconds <= 0 {
                break
            }
            if seconds <= cueSeconds, seconds != lastCue {
                lastCue = seconds
                WKInterfaceDevice.current().play(.click)
            }
            try? await Task.sleep(for: .milliseconds(200))
        }
    }
}
