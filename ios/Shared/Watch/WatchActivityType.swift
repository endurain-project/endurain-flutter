import Foundation

/// Activity types the watch can record, by their Endurain API value (the Dart
/// `ActivityType.apiValue`).
enum WatchActivityType: String, CaseIterable, Codable {
    case run
    case ride
    case walk
    case hike
}
