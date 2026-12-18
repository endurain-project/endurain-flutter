import Foundation
import Observation
import WatchKit

/// The card over the metrics, for a split or a lap, and the clock that checks
/// the running workout for a split.
///
/// The clock ticks every [feedInterval] rather than waiting for a new
/// distance, because a time split ends while the distance stands still.
@MainActor
@Observable
final class WorkoutSplitAlerts {
    /// How long a card stays over the metrics.
    static let cardDuration: Duration = .seconds(5)

    /// How often the running workout is checked for a split.
    static let feedInterval: Duration = .seconds(1)

    /// The alert whose card is shown; nil once it went. One card at a time:
    /// a new alert replaces the one shown.
    private(set) var shown: WorkoutCardAlert?

    @ObservationIgnored private var feedTask: Task<Void, Never>?
    @ObservationIgnored private var hideTask: Task<Void, Never>?

    /// Calls [feed] every [feedInterval] until [stop].
    func startFeeding(_ feed: @escaping @MainActor () -> Void) {
        feedTask?.cancel()
        feedTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: Self.feedInterval)
                guard !Task.isCancelled else { return }
                feed()
            }
        }
    }

    /// Stops the clock and takes the card away, as the workout ends.
    func stop() {
        feedTask?.cancel()
        feedTask = nil
        hideTask?.cancel()
        hideTask = nil
        shown = nil
    }

    /// Taps the wrist with the notification haptic, distinct from the
    /// auto-pause stop and start, and shows [alert] for [cardDuration].
    func present(_ alert: WorkoutCardAlert) {
        WKInterfaceDevice.current().play(.notification)
        shown = alert
        hideTask?.cancel()
        hideTask = Task { [weak self] in
            try? await Task.sleep(for: Self.cardDuration)
            guard !Task.isCancelled else { return }
            self?.shown = nil
        }
    }
}

// MARK: - Splits

extension WorkoutManager {
    /// The split a new workout of [type] alerts at: the phone's split for
    /// it, in the units the screens show.
    func splitInterval(for type: WatchActivityType) -> WatchSplitInterval {
        let imperial = WorkoutFormat.usesMiles(phoneChoice: glance.load().usesMiles)
        return .resolve(for: type, payload: phoneLink.splitIntervals, imperial: imperial)
    }

    /// Moves the splits on to the distance and moving time the metrics page
    /// shows at [date], and alerts a split they completed. Does nothing
    /// while the workout is not running, or for a workout without a split
    /// interval.
    func updateSplits(at date: Date) {
        guard phase == .running,
              var recording,
              !recording.isPaused,
              let interval = recording.splitInterval
        else {
            return
        }
        var state = recording.splitState
        let alert = state.update(
            distanceMeters: distanceMeters ?? 0,
            movingSeconds: recording.elapsedSeconds(at: date),
            interval: interval
        )
        recording.noteSplitState(state)
        self.recording = recording
        guard let alert else { return }
        // Saved at once, so a recovered workout does not alert it again.
        persistRecording()
        splitAlerts.present(.split(alert))
    }
}
