import Foundation

/// UTC ISO-8601 helpers compatible with Dart `DateTime.toIso8601String()`.
enum IsoTime {
    static func nowUtc() -> String {
        return format(Date())
    }

    static func format(_ date: Date) -> String {
        return formatter.string(from: date)
    }

    /// Parses an ISO-8601 UTC timestamp to epoch millis, keeping the first
    /// three characters of its fractional seconds, which must be digits.
    /// Returns nil on malformed input, as the Kotlin `IsoTime` does.
    static func toEpochMillisExact(_ iso: String?) -> Int64? {
        guard let iso, let secondMillis = toEpochMillis(iso) else {
            return nil
        }
        guard let dotIndex = iso.firstIndex(of: ".") else {
            return secondMillis
        }
        var fraction = iso[iso.index(after: dotIndex)...]
        if fraction.hasSuffix("Z") {
            fraction = fraction.dropLast()
        }
        let head = fraction.prefix(3)
        guard head.allSatisfy({ $0.isASCII && $0.isNumber }) else {
            return nil
        }
        let millisText = String(head).padding(toLength: 3, withPad: "0", startingAt: 0)
        return secondMillis + (Int64(millisText) ?? 0)
    }

    /// Parses an ISO-8601 UTC timestamp to epoch millis at second precision.
    ///
    /// The Dart side always emits `...Z` UTC strings, so fractional seconds and
    /// the trailing `Z` are stripped before parsing. Returns nil on malformed
    /// input.
    static func toEpochMillis(_ iso: String?) -> Int64? {
        guard let iso = iso, !iso.isEmpty else {
            return nil
        }
        var core = iso
        if let dotIndex = core.firstIndex(of: ".") {
            core = String(core[..<dotIndex])
        }
        if core.hasSuffix("Z") {
            core.removeLast()
        }
        guard let date = secondFormatter.date(from: core) else {
            return nil
        }
        return Int64(date.timeIntervalSince1970 * 1000)
    }

    private static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        return formatter
    }()

    private static let secondFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return formatter
    }()
}
