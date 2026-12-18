package com.endurain.endurain.wear

import com.endurain.endurain.activity.LapMarkData

/**
 * A lap the watch shows: its [number] from 1, the moving [seconds] it took
 * and the distance the watch measured in it, when it had one at both ends.
 */
data class WatchLap(
    val number: Int,
    val seconds: Int,
    val meters: Double?,
)

/** Where the running lap ends: the workout's moving seconds and distance now, or at its end. */
data class LapEnd(
    val elapsedSeconds: Int,
    val distanceMeters: Double?,
)

/**
 * The laps of [marks]: lap N runs from mark N-1 (the start, at 0 s and 0 m,
 * before the first) to mark N, and with an [end] the running lap follows,
 * from the last mark to it. A lap's seconds and meters are the differences
 * of its ends, never below 0, and it has meters only when both ends have a
 * distance. The Apple Watch's `WorkoutLap.laps` is the same
 * (`lapCases` in test/fixtures/lap_mark_vectors.json).
 */
fun watchLaps(
    marks: List<LapMarkData>,
    end: LapEnd? = null,
): List<WatchLap> {
    val ends = marks.map { LapEnd(it.elapsedSeconds, it.distanceMeters) } + listOfNotNull(end)
    var start = LapEnd(0, 0.0)
    return ends.mapIndexed { index, lapEnd ->
        val startMeters = start.distanceMeters
        val endMeters = lapEnd.distanceMeters
        WatchLap(
            number = index + 1,
            seconds = maxOf(0, lapEnd.elapsedSeconds - start.elapsedSeconds),
            meters = if (startMeters != null && endMeters != null) maxOf(0.0, endMeters - startMeters) else null,
        ).also { start = lapEnd }
    }
}
