import Foundation

// MARK: - Laps

extension WorkoutManager {
    /// Marks a Lap press at [date] with the distance the metrics page shows
    /// and shows its card. Does nothing unless the workout is running, or when
    /// the press rule ignores the press (a double tap, or no moving second
    /// since the last mark).
    func lap(at date: Date = Date()) {
        guard phase == .running, var recording else { return }
        guard let mark = recording.lap(at: date, distanceMeters: distanceMeters) else { return }
        self.recording = recording
        // Saved at once, so a recovered workout keeps the mark.
        persistRecording()
        let marks = recording.laps
        splitAlerts.present(.lap(WorkoutLapAlert(
            mark: mark,
            previous: marks.dropLast().last,
            number: marks.count
        )))
    }
}
