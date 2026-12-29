import Foundation

/// Formats the distance and pace or speed of a recording as the recording
/// screen does, so the Live Activity keeps the same numbers going without
/// Flutter.
///
/// Same rules as the Dart `ActivityStatsFormatter` and the Android
/// `RecordingMetricsFormat`, pinned by
/// test/fixtures/recording_notification_vectors.json and
/// test/fixtures/pace_speed_vectors.json.
extension WorkoutActivityAttributes.MetricsFormat {
    /// Shown in place of a value there is none of.
    static let placeholder = "-"

    private static let metersPerFoot = 0.3048
    private static let minPaceMetersPerSecond = 0.25

    private var unitMeters: Double {
        return useImperialUnits ? 1609.344 : 1000
    }

    func distance(_ meters: Double) -> String {
        guard meters >= unitMeters else {
            let shortUnits = useImperialUnits ? meters / Self.metersPerFoot : meters
            return Self.fill(shortDistanceTemplate, with: number(shortUnits, fractionDigits: 0))
        }
        return Self.fill(longDistanceTemplate, with: number(meters / unitMeters, fractionDigits: 2))
    }

    /// The pace or speed at [metersPerSecond], or [placeholder] when unknown or too slow for a pace.
    func paceOrSpeed(_ metersPerSecond: Double?) -> String {
        guard let metersPerSecond else { return Self.placeholder }
        guard showsPace else {
            return Self.fill(speedTemplate, with: number(metersPerSecond * 3600 / unitMeters, fractionDigits: 1))
        }
        guard metersPerSecond >= Self.minPaceMetersPerSecond else { return Self.placeholder }
        return Self.fill(speedTemplate, with: Self.clock(Int((unitMeters / metersPerSecond).rounded())))
    }

    /// [value], never negative, rounded to [fractionDigits] with a tie rounded up.
    private func number(_ value: Double, fractionDigits: Int) -> String {
        let scale = pow(10, Double(fractionDigits))
        let digits = String(Int((value * scale).rounded()))
        let padded = String(repeating: "0", count: max(0, fractionDigits + 1 - digits.count)) + digits
        var whole = String(padded.dropLast(fractionDigits))
        var groups: [String] = []
        while whole.count > 3 {
            groups.insert(String(whole.suffix(3)), at: 0)
            whole.removeLast(3)
        }
        groups.insert(whole, at: 0)
        let grouped = groups.joined(separator: groupingSeparator)
        return fractionDigits == 0 ? grouped : grouped + decimalSeparator + String(padded.suffix(fractionDigits))
    }

    /// "5:12", or "1:05:12" from an hour.
    private static func clock(_ totalSeconds: Int) -> String {
        let (hours, minutes, seconds) = (totalSeconds / 3600, totalSeconds % 3600 / 60, totalSeconds % 60)
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, seconds)
            : String(format: "%d:%02d", minutes, seconds)
    }

    private static func fill(_ template: String, with value: String) -> String {
        return template.replacingOccurrences(of: "{value}", with: value)
    }

    /// Reads the `metricsFormat` of the `updateLiveActivity` arguments; nil when a part is missing.
    init?(channelArguments arguments: [String: Any]?) {
        guard
            let maxSpeedMetersPerSecond = JsonScalar.double(arguments?["maxSpeedMetersPerSecond"]),
            let showsPace = arguments?["showsPace"] as? Bool,
            let useImperialUnits = arguments?["useImperialUnits"] as? Bool,
            let decimalSeparator = arguments?["decimalSeparator"] as? String,
            let groupingSeparator = arguments?["groupingSeparator"] as? String,
            let shortDistanceTemplate = arguments?["shortDistanceTemplate"] as? String,
            let longDistanceTemplate = arguments?["longDistanceTemplate"] as? String,
            let speedTemplate = arguments?["speedTemplate"] as? String
        else {
            return nil
        }
        self.init(
            maxSpeedMetersPerSecond: maxSpeedMetersPerSecond,
            showsPace: showsPace,
            useImperialUnits: useImperialUnits,
            decimalSeparator: decimalSeparator,
            groupingSeparator: groupingSeparator,
            shortDistanceTemplate: shortDistanceTemplate,
            longDistanceTemplate: longDistanceTemplate,
            speedTemplate: speedTemplate
        )
    }
}
