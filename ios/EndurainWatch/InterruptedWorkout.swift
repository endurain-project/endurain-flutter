import CoreLocation
import Foundation
import HealthKit

/// Saves a workout to Health from what the watch stored, when the HealthKit
/// session that recorded it is gone (a crash or a restart of the watch).
///
/// It holds the pauses, the route and the distance along it. The heart rate
/// the watch measured is in Health already.
enum InterruptedWorkout {
    static func save(
        _ recording: WatchRecording,
        points: [WatchRecordedPoint],
        endedAt: Date,
        to healthStore: HKHealthStore
    ) async throws {
        let configuration = WorkoutHealthKit.configuration(for: recording.activityType)
        try await HealthWorkoutWriter.save(
            HealthWorkoutContent(
                syncIdentifier: recording.sessionId,
                configuration: configuration,
                start: recording.startedAt,
                end: endedAt,
                events: events(of: recording, endedAt: endedAt),
                samples: distanceSamples(of: recording, points: points),
                route: points.map(WorkoutRouteRecorder.location(from:))
            ),
            to: healthStore
        )
    }

    /// The pauses of [recording] up to [endedAt], as HealthKit stores them.
    static func events(of recording: WatchRecording, endedAt: Date) -> [HKWorkoutEvent] {
        var transitions: [(HKWorkoutEventType, Date)] = recording.pauses.flatMap {
            [(.pause, $0.start), (.resume, $0.end)]
        }
        if let pausedAt = recording.pausedAt {
            transitions.append((.pause, pausedAt))
        }
        return transitions
            .filter { $0.1 <= endedAt }
            .map { type, date in HealthWorkoutWriter.event(type, at: date) }
    }

    /// The distance along the track, one sample per segment, so the ground
    /// covered during a pause does not count.
    ///
    /// Fixes inside a pause are left out too: auto-pause dates a pause back
    /// to when movement stopped, so the fixes until it is noticed still carry
    /// the running segment.
    static func distanceSamples(
        of recording: WatchRecording,
        points: [WatchRecordedPoint]
    ) -> [HKQuantitySample] {
        let type = HealthWorkoutWriter.distanceType(for: recording.activityType.healthKitActivityType)
        let activePoints = points.filter { isActive(at: $0.timestamp, in: recording) }
        return Dictionary(grouping: activePoints, by: \.segmentIndex)
            .sorted { $0.key < $1.key }
            .compactMap { _, segment in
                let locations = segment
                    .sorted { $0.timestamp < $1.timestamp }
                    .map(WorkoutRouteRecorder.location(from:))
                let meters = zip(locations, locations.dropFirst()).reduce(0) { $0 + $1.1.distance(from: $1.0) }
                guard meters > 0, let first = locations.first, let last = locations.last else { return nil }
                return HKQuantitySample(
                    type: type,
                    quantity: HKQuantity(unit: .meter(), doubleValue: meters),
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
