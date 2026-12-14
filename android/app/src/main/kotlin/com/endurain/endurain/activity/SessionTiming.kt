package com.endurain.endurain.activity

import kotlin.math.max

/**
 * Accumulated elapsed-recording-seconds for a session, shared by
 * [ActivityRecorderChannel] (pause/stop), [SessionRecovery] (recovery and
 * failures), [RecordingFixPipeline] (auto-pause) and the announcement driver,
 * so they never drift apart.
 *
 * Mirrors the iOS `SessionTiming` (shared session_timing_vectors.json): only a
 * recording session adds the current segment's running time, measured from
 * `resumedAt ?? startedAt`; any other status keeps its stored value.
 */
object SessionTiming {
    fun elapsedSeconds(
        session: ActiveActivitySessionData,
        referenceMillis: Long,
    ): Int {
        if (session.status != ActiveActivitySessionData.STATUS_RECORDING) {
            return session.elapsedDurationSeconds
        }
        val anchor = IsoTime.toEpochMillis(session.resumedAt ?: session.startedAt)
            ?: return session.elapsedDurationSeconds
        val segmentSeconds = ((referenceMillis - anchor) / 1000L).toInt()
        return session.elapsedDurationSeconds + max(0, segmentSeconds)
    }

    /**
     * When an elapsed-time counter that runs while [session] records read
     * zero, so it shows the recorded time without an update every second (the
     * recording notification); null when it does not record.
     */
    fun counterStartMillis(session: ActiveActivitySessionData, nowMillis: Long): Long? {
        if (session.status != ActiveActivitySessionData.STATUS_RECORDING) {
            return null
        }
        val anchor = IsoTime.toEpochMillis(session.resumedAt ?: session.startedAt) ?: nowMillis
        return anchor - session.elapsedDurationSeconds * 1000L
    }

    fun afterInterruption(
        session: ActiveActivitySessionData,
        lastPointMillis: Long?,
        nowMillis: Long,
    ): ActiveActivitySessionData {
        if (session.status != ActiveActivitySessionData.STATUS_RECORDING) {
            return session
        }
        val referenceMillis = lastPointMillis
            ?: IsoTime.toEpochMillis(session.resumedAt ?: session.startedAt)
            ?: nowMillis
        return session.copy(
            resumedAt = IsoTime.format(java.util.Date(nowMillis)),
            pausedAt = null,
            endedAt = null,
            elapsedDurationSeconds = elapsedSeconds(session, referenceMillis),
        )
    }
}
