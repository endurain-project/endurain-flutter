import Foundation
import HealthKit

/// How the watch maps its activity types onto HealthKit workouts.
enum WorkoutHealthKit {
    static func configuration(for type: WatchActivityType) -> HKWorkoutConfiguration {
        return .outdoor(type.healthKitActivityType)
    }

    /// The type of a session HealthKit kept that the recording store never
    /// saw, the only case where the watch reads its type back from HealthKit.
    /// A subtype comes back as its base type (a trail run as a run), and a
    /// HealthKit type the watch never records as other.
    static func activityType(for configuration: HKWorkoutConfiguration) -> WatchActivityType {
        return WatchActivityType(healthKit: configuration.activityType) ?? .other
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
