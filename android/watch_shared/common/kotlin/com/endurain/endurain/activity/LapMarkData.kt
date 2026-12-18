package com.endurain.endurain.activity

import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import org.json.JSONArray
import org.json.JSONObject

/**
 * One Lap press: when it happened and the recording's moving seconds then
 * (`SessionTiming.elapsedSeconds`). Lap N runs from mark N-1 (or the start)
 * to mark N (or the stop).
 */
data class LapMarkData(
    val at: String,
    val elapsedSeconds: Int,
    /** The watch's own distance at the press; phone marks never carry one. */
    val distanceMeters: Double? = null,
) {
    /** Writes `distanceMeters` only when the mark has one. */
    fun toJson(): JSONObject =
        JSONObject().put("at", at).put("elapsedSeconds", elapsedSeconds).also { json ->
            distanceMeters?.let { json.put("distanceMeters", it) }
        }

    fun toMap(): Map<String, Any?> =
        buildMap {
            put("at", at)
            put("elapsedSeconds", elapsedSeconds)
            distanceMeters?.let { put("distanceMeters", it) }
        }

    companion object {
        /**
         * Reads a session's `laps` value: anything but an array is no laps,
         * and an entry without an `at` timestamp and a non-negative integer
         * `elapsedSeconds` is skipped (a numeric string is not one). A mark keeps
         * its `distanceMeters` only when that is a finite, non-negative number;
         * any other value is no distance and the mark itself stays.
         */
        fun listFromJson(value: Any?): List<LapMarkData> {
            val array = value as? JSONArray ?: return emptyList()
            return (0 until array.length()).mapNotNull { index ->
                val entry = array.opt(index) as? JSONObject ?: return@mapNotNull null
                val at = entry.opt("at") as? String
                val elapsedSeconds = entry.opt("elapsedSeconds") as? Int
                if (at == null || IsoTime.toEpochMillisExact(at) == null || elapsedSeconds == null || elapsedSeconds < 0) {
                    null
                } else {
                    LapMarkData(at, elapsedSeconds, distanceFrom(entry.opt("distanceMeters")))
                }
            }
        }

        private fun distanceFrom(value: Any?): Double? {
            if (value !is Number) return null
            return value.toDouble().takeIf { it.isFinite() && it >= 0 }
        }
    }
}

/**
 * The Lap press rule shared by the phone recorders and the watch recording:
 * a press is ignored when it comes less than a second after the previous
 * mark (the start before the first one) or adds no moving second to it, so a
 * lap is never empty.
 */
object LapMarkRule {
    /** A press sooner than this after the previous mark is a double tap. */
    const val MIN_INTERVAL_MILLIS = 1000L

    /**
     * The mark for a press at [nowMillis] with [elapsedSeconds] moving
     * seconds, or `null` when the press is ignored. [startMillis] is the
     * reference before the first mark; a reference that cannot be parsed
     * skips the interval check.
     */
    fun next(
        previous: LapMarkData?,
        startMillis: Long?,
        nowMillis: Long,
        elapsedSeconds: Int,
        distanceMeters: Double? = null,
    ): LapMarkData? {
        val referenceMillis = if (previous != null) IsoTime.toEpochMillisExact(previous.at) else startMillis
        if (referenceMillis != null && nowMillis - referenceMillis < MIN_INTERVAL_MILLIS) {
            return null
        }
        if (elapsedSeconds <= (previous?.elapsedSeconds ?: 0)) {
            return null
        }
        return LapMarkData(IsoTime.format(Date(nowMillis)), elapsedSeconds, distanceMeters)
    }
}

/** UTC ISO-8601 helpers compatible with Dart `DateTime.toIso8601String()`. */
object IsoTime {
    fun nowUtc(): String = format(Date())

    fun format(date: Date): String {
        val formatter = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.US)
        formatter.timeZone = TimeZone.getTimeZone("UTC")
        return formatter.format(date)
    }

    /**
     * Parses an ISO-8601 UTC timestamp to epoch millis at second precision.
     *
     * The Dart side always emits `...Z` UTC strings, so fractional seconds and
     * the trailing `Z` are stripped before parsing. Returns `null` on any
     * malformed input.
     */
    fun toEpochMillis(iso: String?): Long? {
        if (iso.isNullOrEmpty()) {
            return null
        }
        return try {
            val core = iso.substringBefore('.').removeSuffix("Z")
            val formatter = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.US)
            formatter.timeZone = TimeZone.getTimeZone("UTC")
            formatter.parse(core)?.time
        } catch (_: Exception) {
            null
        }
    }

    /**
     * Like [toEpochMillis], keeping the milliseconds of the fraction, so two
     * instants less than a second apart can be told apart.
     */
    fun toEpochMillisExact(iso: String?): Long? {
        val seconds = toEpochMillis(iso) ?: return null
        val fraction = iso.orEmpty().substringAfter('.', "").removeSuffix("Z")
        val millis = fraction.take(3).padEnd(3, '0').toLongOrNull() ?: return null
        return seconds + millis
    }
}

internal fun JSONObject.optStringOrNull(key: String): String? {
    if (!has(key) || isNull(key)) {
        return null
    }
    val value = optString(key, "")
    return value.ifEmpty { null }
}

internal fun JSONObject.optDoubleOrNull(key: String): Double? {
    if (!has(key) || isNull(key)) {
        return null
    }
    val value = optDouble(key, Double.NaN)
    return if (value.isNaN()) null else value
}

internal fun JSONObject.optIntOrNull(key: String): Int? {
    if (!has(key) || isNull(key)) {
        return null
    }
    return optInt(key)
}
