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

    /// The start of the pause [session] is in, or enters at [nowMillis]. A
    /// session that pauses while already paused (a manual pause of an automatic
    /// one, or a failure) keeps the start it has.
    static func pauseStart(_ session: ActiveActivitySessionData, nowMillis: Int64) -> String {
        return openPauseStart(session) ?? iso(nowMillis)
    }

    /// The pauses of [session] once the one it is in ends at [endMillis]; nil
    /// when they are not known. A pause that would not last is dropped.
    static func pausesEnded(_ session: ActiveActivitySessionData, atMillis endMillis: Int64) -> [RecordingPauseData]? {
        let startMillis = IsoTime.toEpochMillisExact(openPauseStart(session))
        return adding(to: session.pauses, startMillis: startMillis, endMillis: endMillis)
    }

    private static func openPauseStart(_ session: ActiveActivitySessionData) -> String? {
        switch session.status {
        case ActiveActivitySessionData.statusPaused, ActiveActivitySessionData.statusFailed:
            return session.pausedAt
        default:
            return nil
        }
    }

    private static func adding(
        to pauses: [RecordingPauseData]?,
        startMillis: Int64?,
        endMillis: Int64
    ) -> [RecordingPauseData]? {
        guard let pauses, let startMillis, endMillis > startMillis else {
            return pauses
        }
        return pauses + [RecordingPauseData(start: iso(startMillis), end: iso(endMillis))]
    }

    private static func iso(_ millis: Int64) -> String {
        return IsoTime.format(Date(timeIntervalSince1970: Double(millis) / 1000))
    }

    /// [session] recording again at [nowMillis] after the process was dead:
    /// the time since its last point, or since it last started recording when
    /// that is later, is a pause.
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
        let runningSinceMillis = IsoTime.toEpochMillisExact(session.resumedAt ?? session.startedAt)
        return session.copyWith(
            resumedAt: .some(iso(nowMillis)),
            pausedAt: .some(nil),
            endedAt: .some(nil),
            elapsedDurationSeconds: elapsedSeconds(session, referenceMillis: referenceMillis),
            pauses: adding(
                to: session.pauses,
                startMillis: [lastPointMillis, runningSinceMillis].compactMap { $0 }.max(),
                endMillis: nowMillis
            )
        )
    }
}
