import Foundation

/// One Lap press of a recording: when it came (`at`, ISO-8601 UTC) and the
/// recording's moving seconds then. Lap N runs from mark N-1 (or the start)
/// to mark N (or Stop).
///
/// Mirrors the Dart `RecordingLapMark` and the Android `LapMarkData`; stored
/// in the session's `laps` list (test/fixtures/lap_mark_vectors.json).
struct LapMarkData: Equatable {
    let at: String
    let elapsedSeconds: Int

    func toMap() -> [String: Any] {
        return ["at": at, "elapsedSeconds": elapsedSeconds]
    }

    /// The marks in a session's `laps` value: a value that is not a list is
    /// no marks, and an entry that is not an object, has no valid `at` or no
    /// non-negative integer `elapsedSeconds` is skipped.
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
            IsoTime.toEpochMillis(at) != nil,
            let number = json["elapsedSeconds"] as? NSNumber,
            // JSON booleans and fractions decode as NSNumber too.
            CFGetTypeID(number) != CFBooleanGetTypeID(),
            !CFNumberIsFloatType(number),
            number.intValue >= 0
        else {
            return nil
        }
        return LapMarkData(at: at, elapsedSeconds: number.intValue)
    }
}

/// The native Lap press on an active session.
enum LapMarks {
    /// Presses closer together than this are one (a double tap).
    static let minIntervalMillis: Int64 = 1000

    /// [session] with a mark at [nowMillis] appended, or nil when the press
    /// is ignored: it comes less than `minIntervalMillis` after the previous
    /// mark (the session's start before the first one), or adds no moving
    /// second to the previous mark's seconds (0 before the first one).
    static func mark(
        session: ActiveActivitySessionData,
        nowMillis: Int64
    ) -> ActiveActivitySessionData? {
        let previous = session.laps.last
        guard let previousMillis = IsoTime.toEpochMillisExact(previous?.at ?? session.startedAt),
              nowMillis - previousMillis >= minIntervalMillis else {
            return nil
        }
        let elapsedSeconds = SessionTiming.elapsedSeconds(session, referenceMillis: nowMillis)
        guard elapsedSeconds > (previous?.elapsedSeconds ?? 0) else {
            return nil
        }
        let mark = LapMarkData(
            at: IsoTime.format(Date(timeIntervalSince1970: Double(nowMillis) / 1000)),
            elapsedSeconds: elapsedSeconds
        )
        return session.copyWith(laps: session.laps + [mark])
    }
}
