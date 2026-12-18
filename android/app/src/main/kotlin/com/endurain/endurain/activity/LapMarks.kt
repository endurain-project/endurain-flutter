package com.endurain.endurain.activity

import java.util.Date

/**
 * Records a Lap press in an active session. Mirrors the iOS `LapMarks` and
 * the Dart session model (shared lap_mark_vectors.json).
 */
object LapMarks {
    /** A press sooner than this after the previous mark is a double tap. */
    private const val MIN_INTERVAL_MILLIS = 1000L

    /**
     * Returns [session] with a mark at [nowMillis] appended, or `null` when
     * the press is ignored: less than a second after the previous mark (the
     * start before the first one), or adding no moving second to it, so a lap
     * is never empty.
     */
    fun mark(session: ActiveActivitySessionData, nowMillis: Long): ActiveActivitySessionData? {
        val previous = session.laps.lastOrNull()
        val previousMillis = IsoTime.toEpochMillisExact(previous?.at ?: session.startedAt)
        if (previousMillis != null && nowMillis - previousMillis < MIN_INTERVAL_MILLIS) {
            return null
        }
        val elapsedSeconds = SessionTiming.elapsedSeconds(session, nowMillis)
        if (elapsedSeconds <= (previous?.elapsedSeconds ?: 0)) {
            return null
        }
        val mark = LapMarkData(IsoTime.format(Date(nowMillis)), elapsedSeconds)
        return session.copy(laps = session.laps + mark)
    }
}
