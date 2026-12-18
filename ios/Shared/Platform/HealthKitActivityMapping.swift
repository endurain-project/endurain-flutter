import HealthKit

/// How Endurain activity types map onto HealthKit workout activity types,
/// pinned by test/fixtures/activity_type_vectors.json.
///
/// Compiled into both targets so the phone and the watch agree. An API value
/// that is not a `WatchActivityType` has no mapping here: the phone saves it
/// as `.other`.
extension WatchActivityType {
    /// The HealthKit activity type a workout of this type is recorded as.
    var healthKitActivityType: HKWorkoutActivityType {
        switch self {
        case .run, .trailRun, .trackRun:
            return .running
        case .ride, .gravelRide, .mtbRide, .commutingRide, .ebikeRide, .ebikeMountainRide:
            return .cycling
        case .walk:
            return .walking
        case .hike:
            return .hiking
        case .snowShoeing:
            return .snowSports
        case .sailing:
            return .sailing
        case .rowing:
            return .rowing
        case .kayaking, .standUpPaddling:
            return .paddleSports
        case .surf, .windsurf:
            return .surfingSports
        case .openWaterSwimming:
            return .swimming
        case .alpineSki:
            return .downhillSkiing
        case .nordicSki:
            return .crossCountrySkiing
        case .snowboard:
            return .snowboarding
        case .iceSkate, .inlineSkating:
            return .skatingSports
        case .other:
            return .other
        }
    }

    /// The first type, in declaration order, that is recorded as
    /// [activityType], or nil if none is. Several types share one HealthKit
    /// type, so a subtype comes back as its base type (a trail run as a run).
    init?(healthKit activityType: HKWorkoutActivityType) {
        guard let match = Self.allCases.first(where: {
            $0.healthKitActivityType == activityType
        }) else {
            return nil
        }
        self = match
    }

    /// The HealthKit activity type of an Endurain activity type string
    /// (`ActivityType.apiValue`), or nil for a value that is not a type.
    static func healthKitActivityType(forApiValue value: String) -> HKWorkoutActivityType? {
        return WatchActivityType(rawValue: value)?.healthKitActivityType
    }
}

extension HKWorkoutConfiguration {
    /// An outdoor workout of [activityType], as the phone and the watch save
    /// and record every workout. A swim is in open water: HealthKit needs a
    /// swimming location for a swimming workout.
    static func outdoor(_ activityType: HKWorkoutActivityType) -> HKWorkoutConfiguration {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = activityType
        configuration.locationType = .outdoor
        if activityType == .swimming {
            configuration.swimmingLocationType = .openWater
        }
        return configuration
    }
}
