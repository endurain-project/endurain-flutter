import Foundation

/// Counts the distance and live speed of a recording from its points, as the
/// Dart `RecordedTrack` does for the recording screen: the points pass
/// `AnnouncementDistanceFilter` with [maxSpeedMetersPerSecond], and the speed
/// is the distance covered over the last ten seconds.
///
/// Mirrors the Android `RecordingTrackMeter`, pinned with it by
/// test/fixtures/recording_notification_vectors.json. Each point costs a
/// constant amount of work and memory.
struct RecordingTrackMeter {
    /// Distance and moving time at a counted point.
    private struct Step {
        let meters: Double
        let seconds: Double
    }

    private struct Progress {
        var meters = 0.0
        var seconds = 0.0
        var speedSum = 0.0
        var pointCount = 0
        var currentSpeed: Double?
        /// The current segment's steps within the speed's window and the one before it, oldest first.
        var recent: [Step] = []
        /// The last counted point of the current segment.
        var previous: AnnouncementFix?
    }

    private static let speedWindowSeconds = 10.0

    /// Step times shorter than this are counted as this long, as the filter does.
    private static let minIntervalSeconds = 1.0

    private let maxSpeedMetersPerSecond: Double
    private var filter = AnnouncementFilterState()
    private var progress = Progress()
    private var segmentIndex: Int?

    /// [progress] with the points the filter still holds back counted, as if the track ended here.
    private var settled = Progress()

    init(maxSpeedMetersPerSecond: Double) {
        self.maxSpeedMetersPerSecond = maxSpeedMetersPerSecond
    }

    var distanceMeters: Double {
        return settled.meters
    }

    /// The current speed, or the average before there is one; nil without a point.
    var speedMetersPerSecond: Double? {
        return settled.currentSpeed
            ?? (settled.pointCount > 0 ? settled.speedSum / Double(settled.pointCount) : nil)
    }

    /// Counts the next point.
    mutating func add(latitude: Double, longitude: Double, timeMillis: Int64, segmentIndex: Int) {
        if segmentIndex != self.segmentIndex {
            self.segmentIndex = segmentIndex
            let started = AnnouncementDistanceFilter.startSegment(filter, maxSpeed: maxSpeedMetersPerSecond)
            filter = started.state
            Self.count(started.events, in: &progress)
        }
        // The filter carries the recording time for the announcer only.
        let fix = AnnouncementFix(latitude: latitude, longitude: longitude, timeMillis: timeMillis, elapsedSeconds: 0)
        let added = AnnouncementDistanceFilter.addFix(filter, fix, maxSpeed: maxSpeedMetersPerSecond)
        filter = added.state
        Self.count(added.events, in: &progress)
        settled = progress
        let held = AnnouncementDistanceFilter.startSegment(filter, maxSpeed: maxSpeedMetersPerSecond)
        Self.count(held.events, in: &settled)
    }

    private static func count(_ events: [AnnouncementFilterEvent], in progress: inout Progress) {
        for event in events {
            switch event {
            case .startSegment:
                progress.previous = nil
            case .keep(let fix):
                count(fix, in: &progress)
            }
        }
    }

    private static func count(_ fix: AnnouncementFix, in progress: inout Progress) {
        progress.pointCount += 1
        guard let from = progress.previous else {
            progress.previous = fix
            progress.currentSpeed = nil
            progress.recent = [Step(meters: progress.meters, seconds: progress.seconds)]
            return
        }
        progress.previous = fix
        let stepMeters = GeodesicDistance.meters(
            lat1: from.latitude,
            lon1: from.longitude,
            lat2: fix.latitude,
            lon2: fix.longitude
        )
        let stepSeconds = Double(fix.timeMillis - from.timeMillis) / 1000
        progress.meters += stepMeters
        guard stepSeconds > 0 else { return }
        progress.seconds += stepSeconds
        progress.speedSum += stepMeters / max(stepSeconds, minIntervalSeconds)
        progress.recent.append(Step(meters: progress.meters, seconds: progress.seconds))
        let windowStart = progress.seconds - speedWindowSeconds
        // The last step at or before the window opens, and everything after it.
        if let opening = progress.recent.lastIndex(where: { $0.seconds <= windowStart }) {
            progress.recent.removeFirst(opening)
        }
        progress.currentSpeed = speed(over: progress.recent, from: windowStart)
    }

    /// The distance per second over [steps], counting only the part of the first step inside the window.
    private static func speed(over steps: [Step], from windowStart: Double) -> Double {
        let end = steps[steps.count - 1]
        var start = steps[0]
        if start.seconds < windowStart {
            let next = steps[1]
            let share = (windowStart - start.seconds) / (next.seconds - start.seconds)
            start = Step(meters: start.meters + (next.meters - start.meters) * share, seconds: windowStart)
        }
        return (end.meters - start.meters) / max(end.seconds - start.seconds, minIntervalSeconds)
    }
}
