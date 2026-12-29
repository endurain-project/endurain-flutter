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
                samples: WorkoutTrackDistance.samples(of: recording, points: points),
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
}
