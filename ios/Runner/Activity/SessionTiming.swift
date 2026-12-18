import Foundation

/// Accumulated elapsed-recording-seconds for a session, shared by
/// `ActivityRecorderChannel` (pause/stop), `CoreLocationActivityRecorder`
/// (recovery, failures and auto-pause), the announcement controller and
/// `LapMarks`, so they never drift apart.
///
/// Mirrors the Android `SessionTiming` object (shared
/// session_timing_vectors.json): only a recording session adds the current
/// segment's running time, measured from `resumedAt ?? startedAt`; any other
/// status keeps its stored value.
enum SessionTiming {
    static func elapsedSeconds(
        _ session: ActiveActivitySessionData,
        referenceMillis: Int64
    ) -> Int {
        if session.status != ActiveActivitySessionData.statusRecording {
            return session.elapsedDurationSeconds
        }
        guard let anchor = IsoTime.toEpochMillis(session.resumedAt ?? session.startedAt) else {
            return session.elapsedDurationSeconds
        }
        let segmentSeconds = Int((referenceMillis - anchor) / 1000)
        return session.elapsedDurationSeconds + max(0, segmentSeconds)
    }

    /// When an elapsed-time counter that runs while [session] records read
    /// zero, so it shows the recorded time without an update every second
    /// (the Live Activity); nil when it does not record.
    static func counterStartMillis(_ session: ActiveActivitySessionData, nowMillis: Int64) -> Int64? {
        guard session.status == ActiveActivitySessionData.statusRecording else {
            return nil
        }
        let anchor = IsoTime.toEpochMillis(session.resumedAt ?? session.startedAt) ?? nowMillis
        return anchor - Int64(session.elapsedDurationSeconds) * 1000
    }

    static func afterInterruption(
        _ session: ActiveActivitySessionData,
        lastPointMillis: Int64?,
        nowMillis: Int64
    ) -> ActiveActivitySessionData {
        guard session.status == ActiveActivitySessionData.statusRecording else {
            return session
        }
        let referenceMillis = lastPointMillis
            ?? IsoTime.toEpochMillis(session.resumedAt ?? session.startedAt)
            ?? nowMillis
        return session.copyWith(
            resumedAt: .some(IsoTime.format(Date(timeIntervalSince1970: Double(nowMillis) / 1000))),
            pausedAt: .some(nil),
            endedAt: .some(nil),
            elapsedDurationSeconds: elapsedSeconds(session, referenceMillis: referenceMillis)
        )
    }
}
