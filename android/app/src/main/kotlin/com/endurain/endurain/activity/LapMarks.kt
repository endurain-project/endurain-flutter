package com.endurain.endurain.activity

/**
 * Records a Lap press in an active session. Mirrors the iOS `LapMarks` and
 * the Dart session model (shared lap_mark_vectors.json); the press rule is
 * [LapMarkRule], shared with the watch recording.
 */
object LapMarks {
    /**
     * Returns [session] with a mark at [nowMillis] appended, or `null` when
     * the press is ignored by [LapMarkRule.next]. The phone's marks carry no
     * distance.
     */
    fun mark(session: ActiveActivitySessionData, nowMillis: Long): ActiveActivitySessionData? {
        val mark = LapMarkRule.next(
            previous = session.laps.lastOrNull(),
            startMillis = IsoTime.toEpochMillisExact(session.startedAt),
            nowMillis = nowMillis,
            elapsedSeconds = SessionTiming.elapsedSeconds(session, nowMillis),
        ) ?: return null
        return session.copy(laps = session.laps + mark)
    }
}
