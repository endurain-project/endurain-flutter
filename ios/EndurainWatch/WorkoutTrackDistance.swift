import CoreLocation
import Foundation
import HealthKit

/// The distance along a workout's track, measured as the iPhone app measures
/// a recording (`RecordingTrackMeter`).
///
/// HealthKit collects the distance of most sports itself, from more than GPS.
/// It collects none for snowshoeing, sailing, surfing, windsurfing and
/// "other", nor for the sports whose own distance type came with watchOS 11
/// on an earlier version, so the watch measures those along the track.
enum WorkoutTrackDistance {
    /// Whether [source] collects the distance of a workout of [type].
    static func isCollected(by source: HKLiveWorkoutDataSource?, for type: WatchActivityType) -> Bool {
        return source?.typesToCollect.contains(
            HealthWorkoutWriter.distanceType(for: type.healthKitActivityType)) ?? false
    }

    /// The distance of [recording] along [points], one sample per segment, so
    /// the ground covered during a pause does not count.
    ///
    /// Fixes inside a pause are left out too: auto-pause dates a pause back
    /// to when movement stopped, so the fixes until it is noticed still carry
    /// the running segment.
    static func samples(of recording: WatchRecording, points: [WatchRecordedPoint]) -> [HKQuantitySample] {
        let type = HealthWorkoutWriter.distanceType(for: recording.activityType.healthKitActivityType)
        let activePoints = points.filter { isActive(at: $0.timestamp, in: recording) }
        return Dictionary(grouping: activePoints, by: \.segmentIndex)
            .sorted { $0.key < $1.key }
            .compactMap { _, segment in
                let fixes = segment.sorted { $0.timestamp < $1.timestamp }
                var meter = RecordingTrackMeter(
                    maxSpeedMetersPerSecond: recording.activityType.maxSpeedMetersPerSecond)
                fixes.forEach { meter.add($0) }
                guard meter.distanceMeters > 0, let first = fixes.first, let last = fixes.last else { return nil }
                return HKQuantitySample(
                    type: type,
                    quantity: HKQuantity(unit: .meter(), doubleValue: meter.distanceMeters),
                    start: first.timestamp,
                    end: last.timestamp
                )
            }
    }

    private static func isActive(at date: Date, in recording: WatchRecording) -> Bool {
        if let pausedAt = recording.pausedAt, date > pausedAt {
            return false
        }
        return !recording.pauses.contains { date > $0.start && date < $0.end }
    }
}

extension RecordingTrackMeter {
    mutating func add(_ point: WatchRecordedPoint) {
        add(
            latitude: point.latitude,
            longitude: point.longitude,
            timeMillis: Int64((point.timestamp.timeIntervalSince1970 * 1000).rounded()),
            segmentIndex: point.segmentIndex
        )
    }
}

extension WatchActivityType {
    /// Fastest speed considered plausible, which the track is filtered with:
    /// the Dart `ActivityTrackOutlierFilter.maxSpeedMetersPerSecond`, pinned
    /// by test/fixtures/activity_type_vectors.json.
    var maxSpeedMetersPerSecond: Double {
        switch self {
        case .run, .trailRun, .trackRun, .walk, .hike, .snowShoeing:
            return 12
        case .ride, .gravelRide, .mtbRide, .commutingRide, .ebikeRide, .ebikeMountainRide:
            return 35
        case .openWaterSwimming:
            return 6
        case .rowing, .kayaking, .standUpPaddling:
            return 10
        case .sailing, .surf, .windsurf, .alpineSki, .nordicSki, .snowboard, .iceSkate, .inlineSkating, .other:
            return 50
        }
    }
}

// MARK: - Recording

extension WorkoutManager {
    /// Adds the fixes of [locations] taken while [recording] ran to the track,
    /// and to the distance when the watch measures it.
    func recordTrack(_ locations: [CLLocation], for recording: WatchRecording) {
        measure(route.record(locations, for: recording))
    }

    /// Moves the distance on by [points], the next of the track, when the
    /// watch measures it.
    func measure(_ points: [WatchRecordedPoint]) {
        guard !points.isEmpty, var meter = trackMeter else { return }
        points.forEach { meter.add($0) }
        trackMeter = meter
        distanceMeters = meter.distanceMeters
        keepDistance(meter.distanceMeters)
    }

    /// Adds the distance the watch measured to [builder], which has none of
    /// its own then. The workout is saved without it when that fails.
    func addMeasuredDistance(to builder: HKWorkoutBuilder) async {
        guard trackMeter != nil, let recording else { return }
        let samples = HealthWorkoutWriter.allowed(
            WorkoutTrackDistance.samples(of: recording, points: route.points), in: healthStore)
        guard !samples.isEmpty else { return }
        do {
            try await builder.addSamples(samples)
        } catch {
            Self.log.error("Could not add the distance to the workout: \(error.localizedDescription, privacy: .private)")
        }
    }
}
