package com.endurain.endurain.watchlink

import com.endurain.endurain.activity.AnnouncementThresholdCalculator
import org.json.JSONException
import org.json.JSONObject

/** Whether a split closes on distance or on moving time, by the Dart `SplitIntervalUnit` API value. */
enum class WatchSplitUnit(val apiValue: String) {
    DISTANCE("distance"),
    TIME("time"),
}

/**
 * How long one split is, for one activity type: the Dart `SplitInterval`,
 * of which only the value matching [unit] counts. Pinned by
 * test/fixtures/watch_split_vectors.json ('intervalCases').
 */
data class WatchSplitInterval(
    val unit: WatchSplitUnit = WatchSplitUnit.DISTANCE,
    val distanceMeters: Double = DEFAULT_DISTANCE_METERS,
    val timeSeconds: Int = DEFAULT_TIME_SECONDS,
) {
    /** The interval as the Dart `SplitInterval.toJson` writes it. */
    fun toJson(): JSONObject =
        JSONObject().apply {
            put("unit", unit.apiValue)
            put("distanceMeters", distanceMeters)
            put("timeSeconds", timeSeconds)
        }

    companion object {
        private const val DEFAULT_DISTANCE_METERS = 1000.0
        private const val DEFAULT_TIME_SECONDS = 300
        private const val MIN_DISTANCE_METERS = 100.0
        private const val MAX_DISTANCE_METERS = 50_000.0
        private const val MIN_TIME_SECONDS = 60
        private const val MAX_TIME_SECONDS = 3600
        private const val METERS_PER_MILE = 1609.344

        /**
         * The interval of [type] in the phone's split settings [payload]
         * (`WatchProtocol.KEY_SPLIT_INTERVALS`): its entry for the type, or
         * the type's default in miles with [imperial] when the payload is
         * missing, is not a JSON object or leaves the type out.
         */
        fun resolve(
            payload: String?,
            type: WatchActivityType,
            imperial: Boolean,
        ): WatchSplitInterval {
            val entries =
                payload?.let {
                    try {
                        JSONObject(it)
                    } catch (_: JSONException) {
                        null
                    }
                }
            if (entries == null || entries.isNull(type.apiValue)) return defaultsFor(type, imperial)
            return fromJson(entries.get(type.apiValue))
        }

        /** The Dart `SplitInterval.defaultsFor`: 5 km or 5 mi for a cycling type, 1 km or 1 mi otherwise. */
        private fun defaultsFor(
            type: WatchActivityType,
            imperial: Boolean,
        ): WatchSplitInterval {
            val units = if (type.group == WatchActivityTypeGroup.CYCLING) 5 else 1
            return WatchSplitInterval(distanceMeters = units * if (imperial) METERS_PER_MILE else 1000.0)
        }

        /**
         * The Dart `SplitInterval.fromJson`: any unit but time is distance,
         * a missing value takes its default and both are clamped, so no
         * split is zero or negative; [json] that is not an object is the
         * plain default.
         */
        fun fromJson(json: Any?): WatchSplitInterval {
            if (json !is JSONObject) return WatchSplitInterval()
            val distance = (json.opt("distanceMeters") as? Number)?.toDouble() ?: DEFAULT_DISTANCE_METERS
            val time = (json.opt("timeSeconds") as? Number)?.toInt() ?: DEFAULT_TIME_SECONDS
            return WatchSplitInterval(
                unit = if (json.opt("unit") == WatchSplitUnit.TIME.apiValue) WatchSplitUnit.TIME else WatchSplitUnit.DISTANCE,
                distanceMeters = distance.coerceIn(MIN_DISTANCE_METERS, MAX_DISTANCE_METERS),
                timeSeconds = time.coerceIn(MIN_TIME_SECONDS, MAX_TIME_SECONDS),
            )
        }
    }
}

/** A split just closed: its number and what it took. */
sealed interface WatchSplitAlert {
    val splitIndex: Int

    /** A distance split, with the moving time it took. */
    data class Distance(override val splitIndex: Int, val splitSeconds: Double) : WatchSplitAlert

    /** A time split, with the distance covered in it. */
    data class Time(override val splitIndex: Int, val splitMeters: Double) : WatchSplitAlert
}

/** The tracker after an update, and the alert of the split that update closed. */
data class WatchSplitUpdate(
    val tracker: WatchSplitTracker,
    val alert: WatchSplitAlert?,
)

/**
 * Turns the distance and moving time a workout shows into split alerts:
 * the last split alerted ([splitIndex]), where it closed (the boundary) and
 * the last values seen. Saved with the recording, so a restored workout
 * neither alerts a split twice nor changes its [interval]. Pinned by
 * test/fixtures/watch_split_vectors.json ('trackerCases').
 */
data class WatchSplitTracker(
    val interval: WatchSplitInterval,
    val splitIndex: Int = 0,
    val boundaryDistanceMeters: Double = 0.0,
    val boundarySeconds: Double = 0.0,
    val lastDistanceMeters: Double = 0.0,
    val lastSeconds: Double = 0.0,
) {
    /**
     * Feeds the shown [distanceMeters] and [movingSeconds], each kept from
     * going back. A split crossed between the last values and these alerts
     * the other value interpolated at its threshold, minus that of the last
     * alerted split; a gap over several splits alerts the latest once, with
     * the value per split.
     */
    fun update(
        distanceMeters: Double,
        movingSeconds: Double,
    ): WatchSplitUpdate {
        val distance = maxOf(lastDistanceMeters, distanceMeters)
        val seconds = maxOf(lastSeconds, movingSeconds)
        val moved = copy(lastDistanceMeters = distance, lastSeconds = seconds)
        val byTime = interval.unit == WatchSplitUnit.TIME
        val crossing =
            if (byTime) {
                AnnouncementThresholdCalculator.latestCrossing(interval.timeSeconds.toDouble(), lastSeconds, seconds, splitIndex)
            } else {
                AnnouncementThresholdCalculator.latestCrossing(interval.distanceMeters, lastDistanceMeters, distance, splitIndex)
            } ?: return WatchSplitUpdate(moved, null)

        val fraction = crossing.interpolationFraction
        val atDistance =
            if (byTime) lastDistanceMeters + fraction * (distance - lastDistanceMeters) else crossing.thresholdValue
        val atSeconds = if (byTime) crossing.thresholdValue else lastSeconds + fraction * (seconds - lastSeconds)
        val splits = crossing.thresholdIndex - splitIndex
        val alert =
            if (byTime) {
                WatchSplitAlert.Time(crossing.thresholdIndex, (atDistance - boundaryDistanceMeters) / splits)
            } else {
                WatchSplitAlert.Distance(crossing.thresholdIndex, (atSeconds - boundarySeconds) / splits)
            }
        val closed =
            moved.copy(
                splitIndex = crossing.thresholdIndex,
                boundaryDistanceMeters = atDistance,
                boundarySeconds = atSeconds,
            )
        return WatchSplitUpdate(closed, alert)
    }

    fun toJson(): JSONObject =
        JSONObject().apply {
            put("interval", interval.toJson())
            put("splitIndex", splitIndex)
            put("boundaryDistanceMeters", boundaryDistanceMeters)
            put("boundarySeconds", boundarySeconds)
            put("lastDistanceMeters", lastDistanceMeters)
            put("lastSeconds", lastSeconds)
        }

    companion object {
        fun fromJson(json: JSONObject): WatchSplitTracker =
            WatchSplitTracker(
                interval = WatchSplitInterval.fromJson(json.opt("interval")),
                splitIndex = json.optInt("splitIndex", 0),
                boundaryDistanceMeters = json.optDouble("boundaryDistanceMeters", 0.0),
                boundarySeconds = json.optDouble("boundarySeconds", 0.0),
                lastDistanceMeters = json.optDouble("lastDistanceMeters", 0.0),
                lastSeconds = json.optDouble("lastSeconds", 0.0),
            )
    }
}
