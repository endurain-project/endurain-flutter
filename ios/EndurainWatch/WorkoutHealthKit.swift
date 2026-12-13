import Foundation
import HealthKit

/// How the watch maps its activity types onto HealthKit workouts, and the
/// HealthKit access a workout needs.
enum WorkoutHealthKit {
    static func configuration(for type: WatchActivityType) -> HKWorkoutConfiguration {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = type.healthKitActivityType
        configuration.locationType = .outdoor
        return configuration
    }

    static func activityType(for configuration: HKWorkoutConfiguration) -> WatchActivityType {
        return WatchActivityType(healthKit: configuration.activityType) ?? .run
    }

    /// Asks to save workouts, routes, distance and energy, and to read only
    /// what the workout screen shows: heart rate and distance. Energy is
    /// saved with the workout but never read, so it is not requested.
    static func requestAuthorization(_ healthStore: HKHealthStore) async throws {
        let share: Set<HKSampleType> = [
            HKObjectType.workoutType(),
            HKSeriesType.workoutRoute(),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.distanceWalkingRunning),
            HKQuantityType(.distanceCycling),
        ]
        let read: Set<HKObjectType> = [
            HKQuantityType(.heartRate),
            HKQuantityType(.distanceWalkingRunning),
            HKQuantityType(.distanceCycling),
        ]
        try await healthStore.requestAuthorization(toShare: share, read: read)
    }

    /// Names a saved workout by its [sessionId], so saving the same workout
    /// again does not add a second one.
    static func metadata(sessionId: String) -> [String: Any] {
        return [
            HKMetadataKeySyncIdentifier: sessionId,
            HKMetadataKeySyncVersion: 1,
        ]
    }

    /// When the session last paused ([pausing]) or resumed according to its
    /// builder's [events], or nil when it never did. After a relaunch this
    /// is when the pause or resume really happened, which the app may not
    /// have saved before it was terminated.
    static func lastTransition(in events: [HKWorkoutEvent], pausing: Bool) -> Date? {
        let types: Set<HKWorkoutEventType> = pausing ? [.pause, .motionPaused] : [.resume, .motionResumed]
        return events.filter { types.contains($0.type) }.map(\.dateInterval.start).max()
    }
}
