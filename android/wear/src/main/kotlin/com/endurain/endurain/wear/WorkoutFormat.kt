package com.endurain.endurain.wear

import android.icu.text.MeasureFormat
import android.icu.text.NumberFormat
import android.icu.util.LocaleData
import android.icu.util.Measure
import android.icu.util.MeasureUnit
import android.icu.util.ULocale
import com.endurain.endurain.watchlink.WatchActivityType
import java.util.Locale
import kotlin.math.roundToLong

object WorkoutFormat {
    fun duration(millis: Long): String {
        val total = maxOf(0L, millis / 1000)
        val hours = total / 3600
        val minutes = (total % 3600) / 60
        val seconds = total % 60
        return if (hours > 0) {
            String.format(Locale.ROOT, "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            String.format(Locale.ROOT, "%02d:%02d", minutes, seconds)
        }
    }

    /**
     * A duration in words for TalkBack, such as "1 hour, 2 minutes", leaving
     * out the units that are zero, as the Apple Watch's `SpokenDuration`.
     */
    fun spokenDuration(
        millis: Long,
        locale: Locale = Locale.getDefault(),
    ): String {
        val total = maxOf(0L, millis / 1000)
        val units =
            listOf(
                Measure(total / 3600, MeasureUnit.HOUR),
                Measure((total % 3600) / 60, MeasureUnit.MINUTE),
                Measure(total % 60, MeasureUnit.SECOND),
            )
        // At zero there would be nothing left to say.
        val spoken = units.filter { it.number != 0L }.ifEmpty { units.takeLast(1) }
        return MeasureFormat.getInstance(locale, MeasureFormat.FormatWidth.WIDE).formatMeasures(*spoken.toTypedArray())
    }

    /** [distance] in words for TalkBack, such as "1.25 kilometers". */
    fun spokenDistance(
        meters: Double?,
        imperial: Boolean,
        locale: Locale = Locale.getDefault(),
    ): String {
        val numbers =
            NumberFormat.getInstance(locale).apply {
                minimumFractionDigits = 2
                maximumFractionDigits = 2
            }
        val measure = Measure(distanceIn(meters, imperial), if (imperial) MeasureUnit.MILE else MeasureUnit.KILOMETER)
        return MeasureFormat.getInstance(locale, MeasureFormat.FormatWidth.WIDE, numbers).formatMeasures(measure)
    }

    /** A distance formatted without its unit, which the string resources add. */
    data class Distance(val value: String, val imperial: Boolean)

    /** Kilometres, or miles with [imperial]. */
    fun distance(
        meters: Double?,
        imperial: Boolean,
        locale: Locale = Locale.getDefault(),
    ): Distance = Distance(String.format(locale, "%.2f", distanceIn(meters, imperial)), imperial)

    private fun distanceIn(
        meters: Double?,
        imperial: Boolean,
    ): Double = (meters ?: 0.0) / if (imperial) METERS_PER_MILE else 1000.0

    /**
     * Whether the watch shows miles: as the phone app does once it sent its
     * [phoneChoice], and before that as the watch's own measurement system
     * for [locale], the default the phone app also starts from.
     */
    fun imperial(
        phoneChoice: Boolean?,
        locale: ULocale = ULocale.getDefault(),
    ): Boolean = phoneChoice ?: (LocaleData.getMeasurementSystem(locale) != LocaleData.MeasurementSystem.SI)

    /**
     * Time per kilometre, or per mile with [imperial], such as "5:12"; null
     * below [MIN_PACE_SPEED], where a pace would be meaninglessly long.
     */
    fun pace(
        metersPerSecond: Double?,
        imperial: Boolean,
    ): String? {
        if (metersPerSecond == null || metersPerSecond < MIN_PACE_SPEED) return null
        val unitMeters = if (imperial) METERS_PER_MILE else 1000.0
        val seconds = (unitMeters / metersPerSecond).roundToLong()
        return if (seconds >= 3600) {
            String.format(Locale.ROOT, "%d:%02d:%02d", seconds / 3600, (seconds % 3600) / 60, seconds % 60)
        } else {
            String.format(Locale.ROOT, "%d:%02d", seconds / 60, seconds % 60)
        }
    }

    /** Whether [type] shows a pace: an activity on foot does, the others show a speed. */
    fun showsPace(type: WatchActivityType): Boolean = type.isOnFoot

    /** Kilometres, or miles with [imperial], per hour with one decimal, without the unit. */
    fun speed(
        metersPerSecond: Double?,
        imperial: Boolean,
        locale: Locale = Locale.getDefault(),
    ): String {
        val perHour = (metersPerSecond ?: 0.0) * 3600 / if (imperial) METERS_PER_MILE else 1000.0
        return String.format(locale, "%.1f", perHour)
    }

    /**
     * Whole kilocalories without the unit, an exact half rounding up; null
     * when not known. Pinned by test/fixtures/watch_calories_vectors.json.
     */
    fun calories(
        kilocalories: Double?,
        locale: Locale = Locale.getDefault(),
    ): String? = kilocalories?.let { String.format(locale, "%d", it.roundToLong()) }

    // The rules here are pinned by test/fixtures/pace_speed_vectors.json,
    // which the phone and the Apple Watch are tested against too.

    /** 0.25 m/s, a pace of about 67 minutes per kilometre: slower than that is standing still. */
    internal const val MIN_PACE_SPEED = 0.25
    private const val METERS_PER_MILE = 1609.344
}
