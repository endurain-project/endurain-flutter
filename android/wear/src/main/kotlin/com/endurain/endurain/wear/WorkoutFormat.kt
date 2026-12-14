package com.endurain.endurain.wear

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

    /** A distance formatted without its unit, which the string resources add. */
    data class Distance(val value: String, val imperial: Boolean)

    /** Kilometres, or miles in the regions that use them. */
    fun distance(
        meters: Double?,
        locale: Locale = Locale.getDefault(),
    ): Distance {
        val value = meters ?: 0.0
        val imperial = imperial(locale)
        val converted = if (imperial) value / METERS_PER_MILE else value / 1000
        return Distance(String.format(locale, "%.2f", converted), imperial)
    }

    /** Whether [locale]'s region measures distance in miles. */
    fun imperial(locale: Locale = Locale.getDefault()): Boolean = locale.country in IMPERIAL_REGIONS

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

    /** Whether [type] shows a pace; a ride shows a speed. */
    fun showsPace(type: WatchActivityType): Boolean = type != WatchActivityType.RIDE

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

    // Mirrors MeasurementSystem.forLocale in the phone app; both are checked
    // against test/fixtures/imperial_regions.json.
    internal val IMPERIAL_REGIONS = setOf("US", "AS", "GU", "MP", "PR", "VI", "LR", "MM", "GB")
}
