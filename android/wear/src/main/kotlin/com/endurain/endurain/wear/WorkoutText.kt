package com.endurain.endurain.wear

import android.content.Context
import android.content.res.Resources
import com.endurain.endurain.watchlink.WatchActivityType
import android.text.format.DateUtils

// Workout values as localized text, for the screens and for the surfaces
// outside the app (ongoing activity, tile, complication).

/** [WorkoutFormat.distance] with its localized unit, such as "1.50 km". */
internal fun Resources.distanceText(meters: Double?): String {
    val distance = WorkoutFormat.distance(meters)
    return getString(if (distance.imperial) R.string.distance_mi else R.string.distance_km, distance.value)
}

internal fun Resources.heartRateText(bpm: Int): String = getString(R.string.heart_rate_display, bpm)

/**
 * Speed for a ride and pace for the other activities, with the localized
 * unit, such as "24.3 km/h" or "5:12 /km"; "--:--" while standing still.
 */
internal fun Resources.paceOrSpeedText(
    type: WatchActivityType,
    metersPerSecond: Double?,
): String {
    val imperial = WorkoutFormat.imperial()
    if (type == WatchActivityType.RIDE) {
        return getString(
            if (imperial) R.string.speed_mph else R.string.speed_kmh,
            WorkoutFormat.speed(metersPerSecond, imperial),
        )
    }
    val pace = WorkoutFormat.pace(metersPerSecond, imperial) ?: getString(R.string.pace_none)
    return getString(if (imperial) R.string.pace_mi else R.string.pace_km, pace)
}

/** The distance (when known) and duration of [summary], such as "5.20 km · 32:10". */
internal fun Resources.workoutMetrics(summary: WorkoutSummary): String =
    listOfNotNull(summary.distanceMeters?.let { distanceText(it) }, WorkoutFormat.duration(summary.elapsedMillis))
        .joinToString(getString(R.string.metric_separator))

/** The activity and metrics of [summary], such as "Run · 5.20 km · 32:10". */
internal fun Resources.workoutLine(summary: WorkoutSummary): String =
    getString(summary.activityType.label) + getString(R.string.metric_separator) + workoutMetrics(summary)

/** The day [summary] ended, such as "Nov 27", with the year when it is not this one. */
internal fun Context.workoutDate(summary: WorkoutSummary): String =
    DateUtils.formatDateTime(this, summary.endedAtMillis, DateUtils.FORMAT_SHOW_DATE or DateUtils.FORMAT_ABBREV_MONTH)
