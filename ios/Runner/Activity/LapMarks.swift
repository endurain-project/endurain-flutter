import Foundation

/// The native Lap press on an active session.
enum LapMarks {
    /// [session] with a mark at [nowMillis] appended, or nil when
    /// `LapMarkRule` ignores the press; the mark's moving seconds are the
    /// session's at [nowMillis].
    static func mark(
        session: ActiveActivitySessionData,
        nowMillis: Int64
    ) -> ActiveActivitySessionData? {
        let elapsedSeconds = SessionTiming.elapsedSeconds(session, referenceMillis: nowMillis)
        guard let mark = LapMarkRule.next(
            previous: session.laps.last,
            startMillis: IsoTime.toEpochMillisExact(session.startedAt),
            nowMillis: nowMillis,
            elapsedSeconds: elapsedSeconds
        ) else {
            return nil
        }
        return session.copyWith(laps: session.laps + [mark])
    }
}
