import HealthKit

/// The app's HealthKit access request for workouts
/// (test/fixtures/health_access.json), made the same from Flutter, the
/// iPhone's live heart rate monitor and the Apple Watch app. The iPhone and Apple Watch apps share one HealthKit
/// authorization, and a request for a smaller set can cost access the other
/// side relies on, so every request asks for all of it. [dailyRead] is the
/// second request, which only the iPhone's Flutter side makes.
enum HealthAccessTypes {
    /// Everything Endurain saves to Health: workouts with their route,
    /// distance, heart rate and active energy.
    static let share: Set<HKSampleType> = Set<HKSampleType>([
        HKObjectType.workoutType(),
        HKSeriesType.workoutRoute(),
        HKQuantityType(.heartRate),
        HKQuantityType(.activeEnergyBurned),
    ]).union(distance as [HKSampleType])

    /// Everything Endurain reads from Health: the iPhone app imports workouts
    /// and their routes, the live heart rate monitor and the workout screens
    /// read heart rate, and the workout screens show the sport's distance and
    /// the active and resting energy whose sum they show as calories.
    static let read: Set<HKObjectType> = Set<HKObjectType>([
        HKObjectType.workoutType(),
        HKSeriesType.workoutRoute(),
        HKQuantityType(.heartRate),
        HKQuantityType(.activeEnergyBurned),
        HKQuantityType(.basalEnergyBurned),
    ]).union(distance as [HKObjectType])

    /// The distance types of `HealthWorkoutWriter.distanceType(for:)`, saved
    /// with a workout and read live while it is recorded; the sports with
    /// their own distance since iOS 18 and watchOS 11 only where the OS has
    /// them.
    private static let distance: [HKQuantityType] = {
        var types: [HKQuantityType] = [
            HKQuantityType(.distanceWalkingRunning),
            HKQuantityType(.distanceCycling),
            HKQuantityType(.distanceSwimming),
            HKQuantityType(.distanceDownhillSnowSports),
        ]
        if #available(iOS 18.0, watchOS 11.0, *) {
            types.append(contentsOf: [
                HKQuantityType(.distanceRowing),
                HKQuantityType(.distancePaddleSports),
                HKQuantityType(.distanceCrossCountrySkiing),
                HKQuantityType(.distanceSkatingSports),
            ])
        }
        return types
    }()

    /// Everything the import of daily health data reads: steps, sleep, weight
    /// with body fat, water, and the vital signs of a night. Asked for on its
    /// own, always whole, when the user sets that import up.
    static let dailyRead: Set<HKObjectType> = [
        HKQuantityType(.stepCount),
        HKCategoryType(.sleepAnalysis),
        HKQuantityType(.bodyMass),
        HKQuantityType(.bodyFatPercentage),
        HKQuantityType(.dietaryWater),
        HKQuantityType(.restingHeartRate),
        HKQuantityType(.heartRate),
        HKQuantityType(.heartRateVariabilitySDNN),
        HKQuantityType(.oxygenSaturation),
        HKQuantityType(.respiratoryRate),
        HKQuantityType(.appleSleepingWristTemperature),
    ]

    /// Asks for [share] and [read]. HealthKit shows its sheet only for types
    /// never asked for, so this shows nothing once Flutter or the other app
    /// asked.
    static func requestAuthorization(_ healthStore: HKHealthStore) async throws {
        try await healthStore.requestAuthorization(toShare: share, read: read)
    }
}
