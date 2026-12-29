import Foundation

/// Keeps the distance and pace or speed of a Live Activity going while
/// Flutter is not running, which is so after iOS relaunched the app in the
/// background to go on with a recording.
///
/// Counts the stored points once, then every later one, and formats them as
/// Flutter last did. The Android `LiveRecordingNotification` does the same
/// for its notification.
@MainActor
final class LiveActivityCounter {
    typealias Metrics = WorkoutActivityAttributes.Metrics

    nonisolated private static let log = AppLogger.make(category: "LiveActivityCounter")

    /// Points read at a time, so a long recording is never held in memory.
    nonisolated static let pageSize = 500

    /// How long a speed shows without a new point, as in the Dart `ActivityRecordingState`.
    nonisolated static let speedTimeout: TimeInterval = 10

    let localSessionId: String

    /// What Flutter last sent, kept by the Live Activity itself.
    private let sent: Metrics

    /// Nil when the recording cannot be counted; its values then show as unknown.
    private var meter: RecordingTrackMeter?

    /// When the last point was stored, unless the recording was paused since.
    private var lastPointAt: Date?

    init(localSessionId: String, sent: Metrics) {
        self.localSessionId = localSessionId
        self.sent = sent
    }

    /// Counts the points [store] holds, a page at a time.
    func countStoredPoints(in store: ActiveActivityStore) async {
        guard let format = sent.format else { return }
        var counted = RecordingTrackMeter(maxSpeedMetersPerSecond: format.maxSpeedMetersPerSecond)
        var offset = 0
        do {
            while true {
                let page = try await store.readPoints(sinceOffset: offset, limit: Self.pageSize)
                page.forEach { Self.add($0, to: &counted) }
                offset += page.count
                if page.count < Self.pageSize { break }
            }
            meter = counted
        } catch {
            Self.log.error("Could not count the recorded points: \(error.localizedDescription, privacy: .private)")
        }
    }

    /// Counts [point], which was stored at [now].
    func pointStored(_ point: RecordedActivityPointData, now: Date) {
        lastPointAt = now
        guard var counted = meter else { return }
        Self.add(point, to: &counted)
        meter = counted
    }

    /// Forgets the speed, which a paused recording has none of.
    func paused() {
        lastPointAt = nil
    }

    /// The metrics at [now]; the speed only while points arrive, as on the recording screen.
    func metrics(now: Date) -> Metrics {
        var metrics = sent
        guard let format = sent.format, let meter else {
            // Better no value than one that never changes again.
            metrics.distanceValue = WorkoutActivityAttributes.MetricsFormat.placeholder
            metrics.speedValue = WorkoutActivityAttributes.MetricsFormat.placeholder
            return metrics
        }
        let isMoving = lastPointAt.map { now.timeIntervalSince($0) < Self.speedTimeout } ?? false
        metrics.distanceValue = format.distance(meter.distanceMeters)
        metrics.speedValue = format.paceOrSpeed(isMoving ? meter.speedMetersPerSecond : nil)
        return metrics
    }

    private static func add(_ point: RecordedActivityPointData, to meter: inout RecordingTrackMeter) {
        guard let timeMillis = IsoTime.toEpochMillisExact(point.timestamp) else { return }
        meter.add(
            latitude: point.latitude,
            longitude: point.longitude,
            timeMillis: timeMillis,
            segmentIndex: point.segmentIndex
        )
    }
}
