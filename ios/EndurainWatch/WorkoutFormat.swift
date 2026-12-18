import Foundation
import SwiftUI

// Workout values as text, for the workout screens and the complications.

extension WatchActivityType {
    /// The type's name, as the phone's picker shows it. The Action button's
    /// workout list (`caseDisplayRepresentations`) shows the same names and
    /// symbols.
    var title: LocalizedStringKey {
        switch self {
        case .run: return "Run"
        case .trailRun: return "Trail run"
        case .trackRun: return "Track run"
        case .ride: return "Ride"
        case .gravelRide: return "Gravel ride"
        case .mtbRide: return "Mountain bike ride"
        case .commutingRide: return "Commuting ride"
        case .ebikeRide: return "E-bike ride"
        case .ebikeMountainRide: return "E-mountain bike ride"
        case .walk: return "Walk"
        case .hike: return "Hike"
        case .snowShoeing: return "Snowshoeing"
        case .sailing: return "Sailing"
        case .rowing: return "Rowing"
        case .kayaking: return "Kayaking"
        case .standUpPaddling: return "Stand-up paddling"
        case .surf: return "Surfing"
        case .windsurf: return "Windsurfing"
        case .openWaterSwimming: return "Open water swim"
        case .alpineSki: return "Alpine skiing"
        case .nordicSki: return "Cross-country skiing"
        case .snowboard: return "Snowboarding"
        case .iceSkate: return "Ice skating"
        case .inlineSkating: return "Inline skating"
        case .other: return "Other"
        }
    }

    /// An SF Symbol available since watchOS 10.
    var symbolName: String {
        switch self {
        case .run: return "figure.run"
        case .trailRun: return "mountain.2"
        case .trackRun: return "figure.track.and.field"
        case .ride: return "figure.outdoor.cycle"
        case .gravelRide: return "bicycle"
        case .mtbRide: return "bicycle.circle"
        case .commutingRide: return "briefcase"
        case .ebikeRide: return "bolt"
        case .ebikeMountainRide: return "bolt.circle"
        case .walk: return "figure.walk"
        case .hike: return "figure.hiking"
        case .snowShoeing: return "snowflake"
        case .sailing: return "figure.sailing"
        case .rowing: return "figure.rower"
        case .kayaking: return "oar.2.crossed"
        case .standUpPaddling: return "water.waves"
        case .surf: return "figure.surfing"
        case .windsurf: return "wind"
        case .openWaterSwimming: return "figure.open.water.swim"
        case .alpineSki: return "figure.skiing.downhill"
        case .nordicSki: return "figure.skiing.crosscountry"
        case .snowboard: return "figure.snowboarding"
        case .iceSkate, .inlineSkating: return "figure.skating"
        case .other: return "figure.mixed.cardio"
        }
    }

    /// Whether the workout shows pace rather than speed: an activity on foot
    /// shows pace, any other speed.
    var showsPace: Bool {
        return isOnFoot
    }
}

/// Pace, speed and distance follow the rules of the phone and the Wear OS
/// app, pinned by test/fixtures/pace_speed_vectors.json.
enum WorkoutFormat {
    /// Slowest speed with a pace, 0.25 m/s (about 67 minutes per kilometre):
    /// slower than that is standing still.
    static let minPaceMetersPerSecond = 0.25

    static let metersPerMile = 1609.344

    /// Whether the watch shows miles: as the iPhone app does once it sent its
    /// [phoneChoice] (`WorkoutGlance.usesMiles`), and before that as the
    /// watch's own measurement system, the default the iPhone app also
    /// starts from. Wear OS decides the same way.
    static func usesMiles(phoneChoice: Bool?, locale: Locale = .current) -> Bool {
        return phoneChoice ?? (locale.measurementSystem != .metric)
    }

    static func duration(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let secs = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        }
        return String(format: "%02d:%02d", minutes, secs)
    }

    /// Elapsed time as whole minutes (for example "1h 12m"), for the
    /// always-on display, which does not show seconds.
    static func durationInMinutes(_ seconds: TimeInterval) -> String {
        let minutes = max(0, Int(seconds)) / 60
        return Duration.seconds(minutes * 60).formatted(
            .units(allowed: [.hours, .minutes], width: .narrow)
        )
    }

    /// Elapsed time as words for VoiceOver (for example "1 hour, 2 minutes").
    static func spokenDuration(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        // Zero units are hidden, which would leave nothing to read at 0:00.
        return Duration.seconds(total).formatted(
            .units(
                allowed: [.hours, .minutes, .seconds],
                width: .wide,
                zeroValueUnits: total == 0 ? .show(length: 1) : .hide
            )
        )
    }

    /// Distance as words for VoiceOver (for example "1.25 kilometers").
    static func spokenDistance(_ meters: Double?, usesMiles: Bool) -> String {
        return distanceMeasurement(meters, usesMiles: usesMiles).formatted(
            .measurement(width: .wide, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(2)))
        )
    }

    /// Kilometres, or miles with [usesMiles], with the unit, such as "1.25 km".
    static func distance(_ meters: Double?, usesMiles: Bool, locale: Locale = .current) -> String {
        return distanceMeasurement(meters, usesMiles: usesMiles).formatted(
            .measurement(width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(2)))
                .locale(locale)
        )
    }

    /// Kilometres, or miles with [imperial], with two decimals and no unit.
    static func distanceValue(_ meters: Double?, imperial: Bool, locale: Locale = .current) -> String {
        let value = (meters ?? 0) / (imperial ? metersPerMile : 1000)
        return value.formatted(decimals(fractionLength: 2, locale: locale))
    }

    /// Time per kilometre, or per mile with [imperial], such as "5:12", or
    /// "1:02:05" from an hour; nil below [minPaceMetersPerSecond].
    static func pace(_ metersPerSecond: Double?, imperial: Bool) -> String? {
        guard let metersPerSecond, metersPerSecond >= minPaceMetersPerSecond else {
            return nil
        }
        let unitMeters = imperial ? metersPerMile : 1000
        let seconds = Int((unitMeters / metersPerSecond).rounded())
        if seconds >= 3600 {
            return String(format: "%d:%02d:%02d", seconds / 3600, (seconds % 3600) / 60, seconds % 60)
        }
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    /// Kilometres, or miles with [imperial], per hour with one decimal and
    /// no unit; 0 when unknown.
    static func speed(_ metersPerSecond: Double?, imperial: Bool, locale: Locale = .current) -> String {
        let perHour = (metersPerSecond ?? 0) * 3600 / (imperial ? metersPerMile : 1000)
        return perHour.formatted(decimals(fractionLength: 1, locale: locale))
    }

    /// Whole kilocalories without the unit, an exact half rounding up; nil
    /// when not known. Pinned by test/fixtures/watch_calories_vectors.json.
    static func calories(_ kilocalories: Double?, locale: Locale = .current) -> String? {
        return kilocalories.map { $0.formatted(decimals(fractionLength: 0, locale: locale)) }
    }

    /// A number with [fractionLength] decimals, an exact tie rounded up as
    /// on the phone and Wear OS (`FormatStyle` rounds ties to even).
    private static func decimals(fractionLength: Int, locale: Locale) -> FloatingPointFormatStyle<Double> {
        return .number
            .precision(.fractionLength(fractionLength))
            .rounded(rule: .toNearestOrAwayFromZero)
            .grouping(.never)
            .locale(locale)
    }

    private static func distanceMeasurement(_ meters: Double?, usesMiles: Bool) -> Measurement<UnitLength> {
        let measurement = Measurement(value: meters ?? 0, unit: UnitLength.meters)
        return measurement.converted(to: usesMiles ? .miles : .kilometers)
    }
}
