import Foundation

/// A duration in words, for speech.
enum SpokenDuration {
    /// [totalSeconds] in the language of [locale], such as "1 hour, 2 minutes",
    /// leaving out the units that are zero.
    static func text(_ totalSeconds: Int, locale: Locale = .current) -> String {
        let total = max(0, totalSeconds)
        // Zero units are hidden, which would leave nothing to say at 0:00.
        let style: Duration.UnitsFormatStyle = total == 0
            ? .units(allowed: [.seconds], width: .wide, zeroValueUnits: .show(length: 1))
            : .units(allowed: [.hours, .minutes, .seconds], width: .wide)
        return Duration.seconds(total).formatted(style.locale(locale))
    }
}
