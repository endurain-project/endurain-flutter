import AppIntents
import Foundation

// MARK: - Laps

extension WorkoutManager {
    /// Marks a Lap press at [date] with the distance the metrics page shows
    /// and shows its card. Does nothing unless the workout is running, or when
    /// the press rule ignores the press (a double tap, or no moving second
    /// since the last mark).
    func lap(at date: Date = Date()) {
        guard phase == .running, var recording else { return }
        guard recording.lap(at: date, distanceMeters: distanceMeters) != nil else { return }
        self.recording = recording
        // Saved at once, so a recovered workout keeps the mark.
        persistRecording()
        if let lap = WorkoutLap.laps(recording.laps).last {
            splitAlerts.present(.lap(lap))
        }
    }

    /// Makes the Action button's next press mark a lap while this workout is
    /// recorded.
    func donateLapIntent() {
        IntentDonationManager.shared.donate(intent: MarkLapIntent())
    }

    /// Every lap at [date], the running one last: from the marks to the
    /// moving time and distance the metrics page shows.
    func laps(at date: Date) -> [WorkoutLap] {
        guard let recording else { return [] }
        let end = WorkoutLap.End(
            elapsedSeconds: Int(recording.elapsedSeconds(at: date)),
            distanceMeters: distanceMeters
        )
        return WorkoutLap.laps(recording.laps, end: end)
    }
}
