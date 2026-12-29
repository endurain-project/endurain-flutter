package com.endurain.endurain.wear

import android.content.Context
import android.content.res.Resources
import androidx.annotation.StringRes
import com.endurain.endurain.watchlink.HandoffFileStore
import com.endurain.endurain.watchlink.WatchActivityType
import android.text.format.DateUtils

// Workout values as localized text, for the screens and for the surfaces
// outside the app (ongoing activity, tile, complication).

/**
 * A metric as shown: the whole localized [text] with its unit, such as
 * "1.50 km", the [value] inside it ("1.50"), which the workout screen sets
 * larger than the unit wherever the language puts it, and the [description]
 * TalkBack reads instead, which names the metric: "Distance, 1.50 kilometers".
 */
internal data class MetricText(val text: String, val value: String, val description: String)

/** The [MetricText.description] of the metric named [label], whose value is not known when [spoken] is null. */
private fun Resources.metricDescription(
    @StringRes label: Int,
    spoken: String?,
): String = getString(R.string.metric_description, getString(label), spoken ?: getString(R.string.not_available))

/** A time named [label], such as the elapsed time, as "32:10". */
internal fun Resources.durationMetric(
    @StringRes label: Int,
    millis: Long,
): MetricText {
    val duration = WorkoutFormat.duration(millis)
    return MetricText(duration, duration, metricDescription(label, WorkoutFormat.spokenDuration(millis)))
}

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
        metricDescription(R.string.distance, WorkoutFormat.spokenDistance(meters, imperial)),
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
        MetricText(heartRateText(bpm), bpm.toString(), getString(R.string.heart_rate_description, bpm))
    } else {
        MetricText(
            getString(R.string.heart_rate_none),
            getString(R.string.heart_rate_none_value),
            getString(R.string.hr_unavailable),
        )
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
        val speed = metersPerSecond?.let { WorkoutFormat.speed(it, imperial) }
        return withUnit(R.string.speed, if (imperial) R.string.speed_mph else R.string.speed_kmh, speed, R.string.speed_none)
    }
    val pace = WorkoutFormat.pace(metersPerSecond, imperial)
    return withUnit(R.string.pace, if (imperial) R.string.pace_mi else R.string.pace_km, pace, R.string.pace_none)
}

/** The calories burned, such as "187 kcal", or "-- kcal" before Health Services reports them. */
internal fun Resources.caloriesMetric(kilocalories: Double?): MetricText =
    withUnit(R.string.calories, R.string.calories_kcal, WorkoutFormat.calories(kilocalories), R.string.calories_none)

/** The metric named [label] as its [value] with its [unit], or the [placeholder] with it while the value is not known. */
private fun Resources.withUnit(
    @StringRes label: Int,
    @StringRes unit: Int,
    value: String?,
    @StringRes placeholder: Int,
): MetricText {
    val shown = value ?: getString(placeholder)
    val text = getString(unit, shown)
    return MetricText(text, shown, metricDescription(label, text.takeIf { value != null }))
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
