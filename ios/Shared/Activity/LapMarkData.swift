import Foundation

/// One Lap press of a recording: when it came (`at`, ISO-8601 UTC), the
/// recording's moving seconds then and, when the recorder had one, its
/// distance then. Lap N runs from mark N-1 (or the start) to mark N (or
/// Stop).
///
/// Mirrors the Dart `RecordingLapMark` and the Android `LapMarkData`; stored
/// in the session's `laps` list (test/fixtures/lap_mark_vectors.json). Only
/// the watches record a distance; the phone derives lap distances from its
/// track.
struct LapMarkData: Codable, Equatable {
    let at: String
    let elapsedSeconds: Int
    let distanceMeters: Double?

    init(at: String, elapsedSeconds: Int, distanceMeters: Double? = nil) {
        self.at = at
        self.elapsedSeconds = elapsedSeconds
        self.distanceMeters = distanceMeters
    }

    /// The mark as the session's `laps` entry; `distanceMeters` only when set.
    func toMap() -> [String: Any] {
        var map: [String: Any] = ["at": at, "elapsedSeconds": elapsedSeconds]
        if let distanceMeters {
            map["distanceMeters"] = distanceMeters
        }
        return map
    }

    /// The marks in a session's `laps` value: a value that is not a list is
    /// no marks, and an entry that is not an object, has no valid `at` or no
    /// non-negative integer `elapsedSeconds` is skipped. A `distanceMeters`
    /// that is not a finite, non-negative number is no distance and keeps the
    /// mark.
    static func list(from value: Any?) -> [LapMarkData] {
        guard let entries = value as? [Any] else {
            return []
        }
        return entries.compactMap { entry in
            guard let json = entry as? [String: Any] else {
                return nil
            }
            return fromJson(json)
        }
    }

    private static func fromJson(_ json: [String: Any]) -> LapMarkData? {
        guard
            let at = json["at"] as? String,
            IsoTime.toEpochMillisExact(at) != nil,
            let number = json["elapsedSeconds"] as? NSNumber,
            // JSON booleans and fractions decode as NSNumber too.
            CFGetTypeID(number) != CFBooleanGetTypeID(),
            !CFNumberIsFloatType(number),
            number.intValue >= 0
        else {
            return nil
        }
        return LapMarkData(
            at: at,
            elapsedSeconds: number.intValue,
            distanceMeters: distance(json["distanceMeters"])
        )
    }

    private static func distance(_ value: Any?) -> Double? {
        guard
            let number = value as? NSNumber,
            CFGetTypeID(number) != CFBooleanGetTypeID(),
            number.doubleValue.isFinite,
            number.doubleValue >= 0
        else {
            return nil
        }
        return number.doubleValue
    }
}

/// The Lap press rule both phone recorders and both watch recorders share.
enum LapMarkRule {
    /// Presses closer together than this are one (a double tap).
    static let minIntervalMillis: Int64 = 1000

    /// The mark for a press at [nowMillis], or nil when the press is ignored:
    /// the time of the previous mark (the recording's [startMillis] before the
    /// first) is missing or unparseable, the press comes less than
    /// `minIntervalMillis` after it, or [elapsedSeconds] is not more than the
    /// previous mark's (0 before the first).
    static func next(
        previous: LapMarkData?,
        startMillis: Int64?,
        nowMillis: Int64,
        elapsedSeconds: Int,
        distanceMeters: Double? = nil
    ) -> LapMarkData? {
        let referenceMillis = previous == nil ? startMillis : IsoTime.toEpochMillisExact(previous?.at)
        guard let referenceMillis,
              nowMillis - referenceMillis >= minIntervalMillis,
              elapsedSeconds > (previous?.elapsedSeconds ?? 0)
        else {
            return nil
        }
        return LapMarkData(
            at: IsoTime.format(Date(timeIntervalSince1970: Double(nowMillis) / 1000)),
            elapsedSeconds: elapsedSeconds,
            distanceMeters: distanceMeters
        )
    }
}
