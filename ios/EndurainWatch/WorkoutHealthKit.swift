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

    /// What the workout screens show: heart rate, distance, and the active
    /// and resting energy whose sum they show as calories (Wear OS shows the
    /// same total, which is all Health Services offers).
    static let readTypes: Set<HKObjectType> = [
        HKQuantityType(.heartRate),
        HKQuantityType(.distanceWalkingRunning),
        HKQuantityType(.distanceCycling),
        HKQuantityType(.activeEnergyBurned),
        HKQuantityType(.basalEnergyBurned),
    ]

    /// Asks to save workouts, routes, distance and energy, and to read
    /// [readTypes].
    static func requestAuthorization(_ healthStore: HKHealthStore) async throws {
        let share: Set<HKSampleType> = [
            HKObjectType.workoutType(),
            HKSeriesType.workoutRoute(),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.distanceWalkingRunning),
            HKQuantityType(.distanceCycling),
        ]
        try await healthStore.requestAuthorization(toShare: share, read: readTypes)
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
