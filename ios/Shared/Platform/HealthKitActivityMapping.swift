import HealthKit

/// How Endurain activity types map onto HealthKit workout activity types.
///
/// Compiled into both targets so the phone and the watch agree. Unknown types
/// have no mapping here: each caller applies its own fallback, because the
/// phone records any activity type (falling back to `.other`) while the watch
/// only records the four `WatchActivityType` cases (falling back to `.run`).
extension WatchActivityType {
    /// The HealthKit activity type a workout of this type is recorded as.
    var healthKitActivityType: HKWorkoutActivityType {
        switch self {
        case .run:
            return .running
        case .ride:
            return .cycling
        case .walk:
            return .walking
        case .hike:
            return .hiking
        }
    }

    /// The type a HealthKit activity type maps back to, or nil if none does.
    init?(healthKit activityType: HKWorkoutActivityType) {
        guard let match = Self.allCases.first(where: {
            $0.healthKitActivityType == activityType
        }) else {
            return nil
        }
        self = match
    }

    /// The HealthKit activity type of an Endurain activity type string
    /// (`ActivityType.apiValue`): one of the four the watch records or one of
    /// the phone-only types, or nil for any other.
    static func healthKitActivityType(forApiValue value: String) -> HKWorkoutActivityType? {
        if let watchType = WatchActivityType(rawValue: value) {
            return watchType.healthKitActivityType
        }
        return phoneOnlyHealthKitActivityTypes[value]
    }

    /// The types only the phone records, by `ActivityType.apiValue`.
    private static let phoneOnlyHealthKitActivityTypes: [String: HKWorkoutActivityType] = [
        "trail_run": .running,
        "track_run": .running,
        "gravel_ride": .cycling,
        "mtb_ride": .cycling,
        "commuting_ride": .cycling,
        "ebike_ride": .cycling,
        "ebike_mountain_ride": .cycling,
        "snow_shoeing": .snowSports,
        "sailing": .sailing,
        "rowing": .rowing,
        "kayaking": .paddleSports,
        "stand_up_paddling": .paddleSports,
        "surf": .surfingSports,
        "windsurf": .surfingSports,
        "open_water_swimming": .swimming,
        "alpine_ski": .downhillSkiing,
        "nordic_ski": .crossCountrySkiing,
        "snowboard": .snowboarding,
        "ice_skate": .skatingSports,
        "inline_skating": .skatingSports,
    ]
}
