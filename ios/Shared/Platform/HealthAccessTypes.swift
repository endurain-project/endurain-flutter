import HealthKit

/// The app's one HealthKit access request (test/fixtures/health_access.json),
/// made the same from Flutter, the iPhone's live heart rate monitor and the
/// Apple Watch app. The iPhone and Apple Watch apps share one HealthKit
/// authorization, and a request for a smaller set can cost access the other
/// side relies on, so every request asks for all of it.
enum HealthAccessTypes {
    /// Everything Endurain saves to Health: workouts with their route,
    /// distance, heart rate and active energy. The distance types are those
    /// of `HealthWorkoutWriter.distanceType(for:)`, the sports with their
    /// own distance since iOS 18 and watchOS 11 only where the OS has them.
    static let share: Set<HKSampleType> = {
        var types: Set<HKSampleType> = [
            HKObjectType.workoutType(),
            HKSeriesType.workoutRoute(),
            HKQuantityType(.heartRate),
            HKQuantityType(.distanceWalkingRunning),
            HKQuantityType(.distanceCycling),
            HKQuantityType(.distanceSwimming),
            HKQuantityType(.distanceDownhillSnowSports),
            HKQuantityType(.activeEnergyBurned),
        ]
        if #available(iOS 18.0, watchOS 11.0, *) {
            types.formUnion([
                HKQuantityType(.distanceRowing),
                HKQuantityType(.distancePaddleSports),
                HKQuantityType(.distanceCrossCountrySkiing),
                HKQuantityType(.distanceSkatingSports),
            ])
        }
        return types
    }()

    /// Everything Endurain reads from Health: the iPhone app imports workouts
    /// and their routes, the live heart rate monitor and the workout screens
    /// read heart rate, and the workout screens show distance and the active
    /// and resting energy whose sum they show as calories.
    static let read: Set<HKObjectType> = [
        HKObjectType.workoutType(),
        HKSeriesType.workoutRoute(),
        HKQuantityType(.heartRate),
        HKQuantityType(.distanceWalkingRunning),
        HKQuantityType(.distanceCycling),
        HKQuantityType(.activeEnergyBurned),
        HKQuantityType(.basalEnergyBurned),
    ]

    /// Asks for [share] and [read]. HealthKit shows its sheet only for types
    /// never asked for, so this shows nothing once Flutter or the other app
    /// asked.
    static func requestAuthorization(_ healthStore: HKHealthStore) async throws {
        try await healthStore.requestAuthorization(toShare: share, read: read)
    }
}
