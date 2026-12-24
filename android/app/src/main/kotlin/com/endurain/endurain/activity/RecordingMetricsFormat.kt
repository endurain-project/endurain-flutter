package com.endurain.endurain.activity

import java.math.BigDecimal
import java.math.RoundingMode
import kotlin.math.roundToInt

/**
 * How the recording screen counts and shows the distance and pace or speed of
 * a recording, sent by Flutter with every [RecordingNotificationMetrics] so
 * the notification keeps the same numbers going without it.
 *
 * Same rules as the Dart `ActivityStatsFormatter`, pinned by
 * test/fixtures/recording_notification_vectors.json and
 * test/fixtures/pace_speed_vectors.json.
 */
internal data class RecordingMetricsFormat(
    /** The speed limit the outlier filter applies to the track. */
    val maxSpeedMetersPerSecond: Double,
    /** Whether the recording shows a pace rather than a speed. */
    val showsPace: Boolean,
    val useImperialUnits: Boolean,
    val decimalSeparator: String,
    val groupingSeparator: String,
    /** Metres or feet, for a distance below a full kilometre or mile. */
    val shortDistanceTemplate: String,
    /** Kilometres or miles. */
    val longDistanceTemplate: String,
    /** The unit of the pace or speed. */
    val speedTemplate: String,
) {
    private val unitMeters =
        if (useImperialUnits) {
            AnnouncementSpeechBuilder.METERS_PER_MILE
        } else {
            AnnouncementSpeechBuilder.METERS_PER_KILOMETER
        }

    fun distance(meters: Double): String =
        if (meters < unitMeters) {
            val shortUnits = if (useImperialUnits) meters / METERS_PER_FOOT else meters
            shortDistanceTemplate.withValue(number(shortUnits, fractionDigits = 0))
        } else {
            longDistanceTemplate.withValue(number(meters / unitMeters, fractionDigits = 2))
        }

    /** The pace or speed at [metersPerSecond], or [PLACEHOLDER] when unknown or too slow for a pace. */
    fun paceOrSpeed(metersPerSecond: Double?): String = when {
        metersPerSecond == null -> PLACEHOLDER
        !showsPace -> speedTemplate.withValue(number(metersPerSecond * 3600 / unitMeters, fractionDigits = 1))
        metersPerSecond < AnnouncementSpeechBuilder.MIN_PACE_METERS_PER_SECOND -> PLACEHOLDER
        else -> speedTemplate.withValue(
            AnnouncementSpeechBuilder.formatClock((unitMeters / metersPerSecond).roundToInt()),
        )
    }

    private fun number(value: Double, fractionDigits: Int): String {
        val rounded = BigDecimal(value).setScale(fractionDigits, RoundingMode.HALF_UP).toPlainString()
        val whole = rounded.substringBefore('.').reversed().chunked(3).joinToString(groupingSeparator.reversed()).reversed()
        return if (fractionDigits == 0) whole else whole + decimalSeparator + rounded.substringAfter('.')
    }

    private fun String.withValue(value: String) = replace(AnnouncementSpeechBuilder.PLACEHOLDER_VALUE, value)

    companion object {
        /** Shown in place of a value there is none of. */
        const val PLACEHOLDER = "-"
        private const val METERS_PER_FOOT = 0.3048

        /** Reads the `metricsFormat` of the `updateLiveActivity` arguments; null when a part is missing. */
        fun fromArguments(arguments: Map<*, *>?): RecordingMetricsFormat? {
            fun text(key: String) = arguments?.get(key) as? String
            return RecordingMetricsFormat(
                maxSpeedMetersPerSecond =
                    (arguments?.get("maxSpeedMetersPerSecond") as? Number)?.toDouble() ?: return null,
                showsPace = arguments["showsPace"] as? Boolean ?: return null,
                useImperialUnits = arguments["useImperialUnits"] as? Boolean ?: return null,
                decimalSeparator = text("decimalSeparator") ?: return null,
                groupingSeparator = text("groupingSeparator") ?: return null,
                shortDistanceTemplate = text("shortDistanceTemplate") ?: return null,
                longDistanceTemplate = text("longDistanceTemplate") ?: return null,
                speedTemplate = text("speedTemplate") ?: return null,
            )
        }
    }
}
