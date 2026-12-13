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
        let builder = HKWorkoutBuilder(
            healthStore: healthStore,
            configuration: WorkoutHealthKit.configuration(for: recording.activityType),
            device: .local()
        )
        try await builder.beginCollection(at: recording.startedAt)
        try await builder.addMetadata(WorkoutHealthKit.metadata(sessionId: recording.sessionId))
        let events = events(of: recording, endedAt: endedAt)
        if !events.isEmpty {
            try await builder.addWorkoutEvents(events)
        }
        let distance = distanceSamples(of: recording, points: points)
        if !distance.isEmpty,
           healthStore.authorizationStatus(for: distanceType(of: recording)) == .sharingAuthorized {
            try await builder.addSamples(distance)
        }
        if !points.isEmpty, let route = builder.routeBuilder(in: healthStore) {
            try await route.insertRouteData(points.map(WorkoutRouteRecorder.location(from:)))
        }
        try await builder.endCollection(at: endedAt)
        _ = try await builder.finishWorkout()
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
            .map { type, date in
                HKWorkoutEvent(type: type, dateInterval: DateInterval(start: date, duration: 0), metadata: nil)
            }
    }

    /// The distance along the track, one sample per segment, so the ground
    /// covered during a pause does not count.
    static func distanceSamples(
        of recording: WatchRecording,
        points: [WatchRecordedPoint]
    ) -> [HKQuantitySample] {
        let type = distanceType(of: recording)
        return Dictionary(grouping: points, by: \.segmentIndex)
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

    private static func distanceType(of recording: WatchRecording) -> HKQuantityType {
        return HKQuantityType(recording.activityType == .ride ? .distanceCycling : .distanceWalkingRunning)
    }
}
