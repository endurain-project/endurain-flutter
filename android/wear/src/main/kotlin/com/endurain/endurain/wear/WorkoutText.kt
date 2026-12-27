package com.endurain.endurain.wear

import android.content.Context
import android.content.res.Resources
import com.endurain.endurain.watchlink.HandoffFileStore
import com.endurain.endurain.watchlink.WatchActivityType
import android.text.format.DateUtils

// Workout values as localized text, for the screens and for the surfaces
// outside the app (ongoing activity, tile, complication).

/**
 * A metric as shown: the whole localized [text] with its unit, such as
 * "1.50 km", and the [value] inside it ("1.50"), which the workout screen
 * sets larger than the unit wherever the language puts it.
 */
internal data class MetricText(val text: String, val value: String)

/**
 * Whether the watch shows miles: the phone app's units as last received,
 * or the watch's own measurement system before ([WorkoutFormat.imperial]).
 */
internal fun Context.imperialUnits(): Boolean = WorkoutFormat.imperial(WatchSettingsPreferences(this).imperialUnits())

/** [WorkoutFormat.distance] with its localized unit, such as "1.50 km" or "0.93 mi". */
internal fun Resources.distanceMetric(
    meters: Double?,
    imperial: Boolean,
): MetricText {
    val distance = WorkoutFormat.distance(meters, imperial)
    return MetricText(
        getString(if (distance.imperial) R.string.distance_mi else R.string.distance_km, distance.value),
        distance.value,
    )
}

internal fun Resources.distanceText(
    meters: Double?,
    imperial: Boolean,
): String = distanceMetric(meters, imperial).text

internal fun Resources.heartRateText(bpm: Int): String = getString(R.string.heart_rate_display, bpm)

/** The heart rate, such as "♥ 142", or "♥ --" before there is one. */
internal fun Resources.heartRateMetric(bpm: Int?): MetricText =
    if (bpm != null) {
        MetricText(heartRateText(bpm), bpm.toString())
    } else {
        MetricText(getString(R.string.heart_rate_none), getString(R.string.heart_rate_none_value))
    }

/**
 * Pace for the activities that [WorkoutFormat.showsPace] and speed for a
 * ride, with the localized unit, such as "5:12 /km" or "24.3 km/h"; the pace
 * is "--:--" while standing still, and either shows dashes without a speed.
 */
internal fun Resources.paceOrSpeedMetric(
    type: WatchActivityType,
    metersPerSecond: Double?,
    imperial: Boolean,
): MetricText {
    if (!WorkoutFormat.showsPace(type)) {
        val speed = metersPerSecond?.let { WorkoutFormat.speed(it, imperial) } ?: getString(R.string.speed_none)
        return MetricText(getString(if (imperial) R.string.speed_mph else R.string.speed_kmh, speed), speed)
    }
    val pace = WorkoutFormat.pace(metersPerSecond, imperial) ?: getString(R.string.pace_none)
    return MetricText(getString(if (imperial) R.string.pace_mi else R.string.pace_km, pace), pace)
}

/** The calories burned, such as "187 kcal", or "-- kcal" before Health Services reports them. */
internal fun Resources.caloriesMetric(kilocalories: Double?): MetricText {
    val value = WorkoutFormat.calories(kilocalories) ?: getString(R.string.calories_none)
    return MetricText(getString(R.string.calories_kcal, value), value)
}

/** The distance (when known) and duration of [summary], such as "5.20 km · 32:10". */
internal fun Resources.workoutMetrics(
    summary: WorkoutSummary,
    imperial: Boolean,
): String =
    listOfNotNull(summary.distanceMeters?.let { distanceText(it, imperial) }, WorkoutFormat.duration(summary.elapsedMillis))
        .joinToString(getString(R.string.metric_separator))

/** The activity and metrics of [summary], such as "Run · 5.20 km · 32:10". */
internal fun Resources.workoutLine(
    summary: WorkoutSummary,
    imperial: Boolean,
): String = getString(summary.activityType.label) + getString(R.string.metric_separator) + workoutMetrics(summary, imperial)

/** The day [summary] ended, such as "Nov 27", with the year when it is not this one. */
internal fun Context.workoutDate(summary: WorkoutSummary): String =
    DateUtils.formatDateTime(this, summary.endedAtMillis, DateUtils.FORMAT_SHOW_DATE or DateUtils.FORMAT_ABBREV_MONTH)

/** When [workout] was queued for the phone, such as "Nov 27, 10:42 AM", with the year when it is not this one. */
internal fun Context.queuedTime(workout: HandoffFileStore.Entry): String =
    DateUtils.formatDateTime(
        this,
        workout.savedAtMillis,
        DateUtils.FORMAT_SHOW_DATE or DateUtils.FORMAT_SHOW_TIME or DateUtils.FORMAT_ABBREV_MONTH,
    )
