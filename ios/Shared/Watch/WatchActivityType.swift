import Foundation

/// Activity types the watch records, by their Endurain API value (the Dart
/// `ActivityType.apiValue`): every type the phone records, in the Dart
/// declaration order, which is the order the pickers list them in.
enum WatchActivityType: String, CaseIterable, Codable, Sendable {
    case run
    case trailRun = "trail_run"
    case trackRun = "track_run"
    case ride
    case gravelRide = "gravel_ride"
    case mtbRide = "mtb_ride"
    case commutingRide = "commuting_ride"
    case ebikeRide = "ebike_ride"
    case ebikeMountainRide = "ebike_mountain_ride"
    case walk
    case hike
    case snowShoeing = "snow_shoeing"
    case sailing
    case rowing
    case kayaking
    case standUpPaddling = "stand_up_paddling"
    case surf
    case windsurf
    case openWaterSwimming = "open_water_swimming"
    case alpineSki = "alpine_ski"
    case nordicSki = "nordic_ski"
    case snowboard
    case iceSkate = "ice_skate"
    case inlineSkating = "inline_skating"
    case other

    /// The sport family a type is listed under (the Dart `ActivityTypeGroup`),
    /// in the order the pickers list the families.
    enum Group: String, CaseIterable, Sendable {
        case running
        case cycling
        case walking
        case water
        case winter
        case other
    }

    /// The family this type is listed under (the Dart `ActivityType.group`).
    var group: Group {
        switch self {
        case .run, .trailRun, .trackRun:
            return .running
        case .ride, .gravelRide, .mtbRide, .commutingRide, .ebikeRide, .ebikeMountainRide:
            return .cycling
        case .walk, .hike, .snowShoeing:
            return .walking
        case .sailing, .rowing, .kayaking, .standUpPaddling, .surf, .windsurf, .openWaterSwimming:
            return .water
        case .alpineSki, .nordicSki, .snowboard, .iceSkate:
            return .winter
        case .inlineSkating, .other:
            return .other
        }
    }

    /// Whether this is an activity on foot (the Dart `ActivityType.isOnFoot`):
    /// the running, walking and hiking types and snowshoeing.
    var isOnFoot: Bool {
        switch group {
        case .running, .walking:
            return true
        case .cycling, .water, .winter, .other:
            return false
        }
    }
}
