package com.endurain.endurain.activity

import java.util.Date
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

    /**
     * The start of the pause [session] is in, or enters at [nowMillis]. A
     * session that pauses while already paused (a manual pause of an automatic
     * one, or a failure) keeps the start it has.
     */
    fun pauseStart(session: ActiveActivitySessionData, nowMillis: Long): String =
        openPauseStart(session) ?: IsoTime.format(Date(nowMillis))

    /**
     * The pauses of [session] once the one it is in ends at [endMillis]; null
     * when they are not known. A pause that would not last is dropped.
     */
    fun pausesEndedAt(session: ActiveActivitySessionData, endMillis: Long): List<RecordingPauseData>? {
        val start = openPauseStart(session)
        return withPause(session.pauses, IsoTime.toEpochMillisExact(start), endMillis)
    }

    private fun openPauseStart(session: ActiveActivitySessionData): String? = when (session.status) {
        ActiveActivitySessionData.STATUS_PAUSED, ActiveActivitySessionData.STATUS_FAILED -> session.pausedAt
        else -> null
    }

    private fun withPause(
        pauses: List<RecordingPauseData>?,
        startMillis: Long?,
        endMillis: Long,
    ): List<RecordingPauseData>? {
        if (pauses == null || startMillis == null || endMillis <= startMillis) {
            return pauses
        }
        return pauses + RecordingPauseData(IsoTime.format(Date(startMillis)), IsoTime.format(Date(endMillis)))
    }

    /**
     * [session] recording again at [nowMillis] after the process was dead: the
     * time since its last point, or since it last started recording when that
     * is later, is a pause.
     */
    fun afterInterruption(
        session: ActiveActivitySessionData,
        lastPointMillis: Long?,
        nowMillis: Long,
    ): ActiveActivitySessionData {
        if (session.status != ActiveActivitySessionData.STATUS_RECORDING) {
            return session
        }
        val runningSinceMillis = IsoTime.toEpochMillisExact(session.resumedAt ?: session.startedAt)
        val referenceMillis = lastPointMillis
            ?: IsoTime.toEpochMillis(session.resumedAt ?: session.startedAt)
            ?: nowMillis
        return session.copy(
            resumedAt = IsoTime.format(Date(nowMillis)),
            pausedAt = null,
            endedAt = null,
            elapsedDurationSeconds = elapsedSeconds(session, referenceMillis),
            pauses = withPause(
                session.pauses,
                listOfNotNull(lastPointMillis, runningSinceMillis).maxOrNull(),
                nowMillis,
            ),
        )
    }
}
