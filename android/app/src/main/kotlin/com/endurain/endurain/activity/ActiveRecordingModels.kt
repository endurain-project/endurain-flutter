package com.endurain.endurain.activity

import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import org.json.JSONArray
import org.json.JSONObject

/**
 * Native mirror of the Dart `ActiveActivitySession` model.
 *
 * The JSON schema must stay byte-compatible with
 * `lib/features/activity/models/active_activity_session.dart` so the Dart side
 * can recover sessions written by either recorder. Status values mirror the
 * Dart `ActiveActivityStatus` enum names.
 */
data class ActiveActivitySessionData(
    val localSessionId: String,
    val activityType: String,
    val status: String,
    val startedAt: String,
    val connectionOrigin: String? = null,
    val connectionProfileId: String? = null,
    val heartRateDeviceId: String? = null,
    val powerDeviceId: String? = null,
    val cadenceDeviceId: String? = null,
    val resumedAt: String? = null,
    val pausedAt: String? = null,
    val endedAt: String? = null,
    val elapsedDurationSeconds: Int = 0,
    val currentSegmentIndex: Int = 0,
    val autoPauseEnabled: Boolean = false,
    val autoPauseDelaySeconds: Int = DEFAULT_AUTO_PAUSE_DELAY_SECONDS,
    val pausedAutomatically: Boolean = false,
    /** The Lap presses of this recording, oldest first (see [LapMarks]). */
    val laps: List<LapMarkData> = emptyList(),
    val schemaVersion: Int = SCHEMA_VERSION,
) {
    val isActive: Boolean
        get() = status == STATUS_RECORDING || status == STATUS_PAUSED

    val requiresLocationMonitoring: Boolean
        get() = status == STATUS_RECORDING ||
            (status == STATUS_PAUSED && pausedAutomatically)

    /**
     * Whether this session binds at least one external BLE sensor.
     *
     * Drives whether the foreground service may declare the `connectedDevice`
     * service type on Android 14+ (see
     * `ForegroundServiceCompat.canDeclareConnectedDeviceType`).
     */
    fun hasAnySensorBinding(): Boolean {
        return !heartRateDeviceId.isNullOrEmpty() ||
            !powerDeviceId.isNullOrEmpty() ||
            !cadenceDeviceId.isNullOrEmpty()
    }

    fun toJson(): JSONObject {
        return JSONObject().apply {
            put("schemaVersion", schemaVersion)
            put("localSessionId", localSessionId)
            put("activityType", activityType)
            put("status", status)
            put("startedAt", startedAt)
            connectionOrigin?.let { put("connectionOrigin", it) }
            connectionProfileId?.let { put("connectionProfileId", it) }
            heartRateDeviceId?.let { put("hrDeviceId", it) }
            powerDeviceId?.let { put("powerDeviceId", it) }
            cadenceDeviceId?.let { put("cadenceDeviceId", it) }
            resumedAt?.let { put("resumedAt", it) }
            pausedAt?.let { put("pausedAt", it) }
            endedAt?.let { put("endedAt", it) }
            put("elapsedDurationSeconds", elapsedDurationSeconds)
            put("currentSegmentIndex", currentSegmentIndex)
            put("autoPauseEnabled", autoPauseEnabled)
            put("autoPauseDelaySeconds", autoPauseDelaySeconds)
            put("pausedAutomatically", pausedAutomatically)
            put("laps", JSONArray(laps.map { it.toJson() }))
        }
    }

    /** Builds a channel-safe map using the same keys the Dart model expects. */
    fun toMap(): Map<String, Any?> {
        val map = LinkedHashMap<String, Any?>()
        map["schemaVersion"] = schemaVersion
        map["localSessionId"] = localSessionId
        map["activityType"] = activityType
        map["status"] = status
        map["startedAt"] = startedAt
        connectionOrigin?.let { map["connectionOrigin"] = it }
        connectionProfileId?.let { map["connectionProfileId"] = it }
        heartRateDeviceId?.let { map["hrDeviceId"] = it }
        powerDeviceId?.let { map["powerDeviceId"] = it }
        cadenceDeviceId?.let { map["cadenceDeviceId"] = it }
        resumedAt?.let { map["resumedAt"] = it }
        pausedAt?.let { map["pausedAt"] = it }
        endedAt?.let { map["endedAt"] = it }
        map["elapsedDurationSeconds"] = elapsedDurationSeconds
        map["currentSegmentIndex"] = currentSegmentIndex
        map["autoPauseEnabled"] = autoPauseEnabled
        map["autoPauseDelaySeconds"] = autoPauseDelaySeconds
        map["pausedAutomatically"] = pausedAutomatically
        map["laps"] = laps.map { it.toMap() }
        return map
    }

    companion object {
        const val SCHEMA_VERSION = 4

        /** The Dart `AutoPauseSettingsRepository.defaultDelaySeconds`. */
        const val DEFAULT_AUTO_PAUSE_DELAY_SECONDS = 5

        const val STATUS_RECORDING = "recording"
        const val STATUS_PAUSED = "paused"
        const val STATUS_COMPLETED = "completed"
        const val STATUS_FAILED = "failed"

        fun fromJson(json: JSONObject): ActiveActivitySessionData? {
            val localSessionId = json.optString("localSessionId", "")
            val startedAt = json.optString("startedAt", "")
            if (localSessionId.isEmpty() || startedAt.isEmpty()) {
                return null
            }
            return ActiveActivitySessionData(
                localSessionId = localSessionId,
                activityType = json.optString("activityType", ""),
                status = json.optString("status", STATUS_FAILED),
                startedAt = startedAt,
                connectionOrigin = json.optStringOrNull("connectionOrigin"),
                connectionProfileId = json.optStringOrNull("connectionProfileId"),
                heartRateDeviceId = json.optStringOrNull("hrDeviceId"),
                powerDeviceId = json.optStringOrNull("powerDeviceId"),
                cadenceDeviceId = json.optStringOrNull("cadenceDeviceId"),
                resumedAt = json.optStringOrNull("resumedAt"),
                pausedAt = json.optStringOrNull("pausedAt"),
                endedAt = json.optStringOrNull("endedAt"),
                elapsedDurationSeconds = json.optInt("elapsedDurationSeconds", 0),
                currentSegmentIndex = json.optInt("currentSegmentIndex", 0),
                // Absent on sessions persisted before schema version 3: default
                // to disabled rather than the current app preference, so an
                // in-flight recording recovered after an app update never
                // silently starts auto-pausing.
                autoPauseEnabled = json.optBoolean("autoPauseEnabled", false),
                autoPauseDelaySeconds = json.optInt("autoPauseDelaySeconds", DEFAULT_AUTO_PAUSE_DELAY_SECONDS),
                pausedAutomatically = json.optBoolean("pausedAutomatically", false),
                // Absent on sessions persisted before schema version 4.
                laps = LapMarkData.listFromJson(json.opt("laps")),
                schemaVersion = json.optInt("schemaVersion", SCHEMA_VERSION),
            )
        }
    }
}

/**
 * One Lap press: when it happened and the recording's moving seconds then
 * (`SessionTiming.elapsedSeconds`). Lap N runs from mark N-1 (or the start)
 * to mark N (or the stop).
 */
data class LapMarkData(
    val at: String,
    val elapsedSeconds: Int,
) {
    fun toJson(): JSONObject = JSONObject().put("at", at).put("elapsedSeconds", elapsedSeconds)

    fun toMap(): Map<String, Any?> = mapOf("at" to at, "elapsedSeconds" to elapsedSeconds)

    companion object {
        /**
         * Reads a session's `laps` value: anything but an array is no laps,
         * and an entry without an `at` timestamp and a non-negative integer
         * `elapsedSeconds` is skipped (a numeric string is not one).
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
                    LapMarkData(at, elapsedSeconds)
                }
            }
        }
    }
}

/**
 * Native mirror of the Dart `RecordedActivityPoint` model.
 *
 * Uses the same short JSON keys (`t`, `lat`, `lon`, `seg`, ...) so points
 * written here can be drained directly by the Dart channel parser.
 */
data class RecordedActivityPointData(
    val timestamp: String,
    val latitude: Double,
    val longitude: Double,
    val segmentIndex: Int,
    val elevationMeters: Double? = null,
    val horizontalAccuracyMeters: Double? = null,
    val verticalAccuracyMeters: Double? = null,
    val headingDegrees: Double? = null,
    val headingAccuracyDegrees: Double? = null,
    val speedMetersPerSecond: Double? = null,
    val speedAccuracyMetersPerSecond: Double? = null,
    val heartRateBpm: Int? = null,
    val powerWatts: Int? = null,
    val cadenceRpm: Int? = null,
) {
    fun toJson(): JSONObject {
        return JSONObject().apply {
            put("t", timestamp)
            put("lat", latitude)
            put("lon", longitude)
            put("seg", segmentIndex)
            elevationMeters?.let { put("ele", it) }
            horizontalAccuracyMeters?.let { put("hAcc", it) }
            verticalAccuracyMeters?.let { put("vAcc", it) }
            headingDegrees?.let { put("head", it) }
            headingAccuracyDegrees?.let { put("headAcc", it) }
            speedMetersPerSecond?.let { put("spd", it) }
            speedAccuracyMetersPerSecond?.let { put("spdAcc", it) }
            heartRateBpm?.let { put("hr", it) }
            powerWatts?.let { put("pow", it) }
            cadenceRpm?.let { put("cad", it) }
        }
    }

    /** Single JSON line for append-only `points.jsonl` storage. */
    fun toJsonLine(): String = toJson().toString()

    /** Channel-safe map using the same keys the Dart parser expects. */
    fun toMap(): Map<String, Any?> {
        val map = LinkedHashMap<String, Any?>()
        map["t"] = timestamp
        map["lat"] = latitude
        map["lon"] = longitude
        map["seg"] = segmentIndex
        elevationMeters?.let { map["ele"] = it }
        horizontalAccuracyMeters?.let { map["hAcc"] = it }
        verticalAccuracyMeters?.let { map["vAcc"] = it }
        headingDegrees?.let { map["head"] = it }
        headingAccuracyDegrees?.let { map["headAcc"] = it }
        speedMetersPerSecond?.let { map["spd"] = it }
        speedAccuracyMetersPerSecond?.let { map["spdAcc"] = it }
        heartRateBpm?.let { map["hr"] = it }
        powerWatts?.let { map["pow"] = it }
        cadenceRpm?.let { map["cad"] = it }
        return map
    }

    companion object {
        fun fromJson(json: JSONObject): RecordedActivityPointData? {
            val timestamp = json.optStringOrNull("t") ?: return null
            if (!json.has("lat") || !json.has("lon")) {
                return null
            }
            val latitude = json.optDouble("lat", Double.NaN)
            val longitude = json.optDouble("lon", Double.NaN)
            if (latitude.isNaN() || longitude.isNaN()) {
                return null
            }
            if (latitude < -90 || latitude > 90 ||
                longitude < -180 || longitude > 180
            ) {
                return null
            }
            return RecordedActivityPointData(
                timestamp = timestamp,
                latitude = latitude,
                longitude = longitude,
                segmentIndex = json.optInt("seg", 0),
                elevationMeters = json.optDoubleOrNull("ele"),
                horizontalAccuracyMeters = json.optDoubleOrNull("hAcc"),
                verticalAccuracyMeters = json.optDoubleOrNull("vAcc"),
                headingDegrees = json.optDoubleOrNull("head"),
                headingAccuracyDegrees = json.optDoubleOrNull("headAcc"),
                speedMetersPerSecond = json.optDoubleOrNull("spd"),
                speedAccuracyMetersPerSecond = json.optDoubleOrNull("spdAcc"),
                heartRateBpm = json.optIntOrNull("hr"),
                powerWatts = json.optIntOrNull("pow"),
                cadenceRpm = json.optIntOrNull("cad"),
            )
        }

        /**
         * Parses a single stored JSONL line, returning `null` for blank or
         * malformed lines so a single corrupt entry never aborts recovery.
         */
        fun tryParseLine(line: String): RecordedActivityPointData? {
            val trimmed = line.trim()
            if (trimmed.isEmpty()) {
                return null
            }
            return try {
                fromJson(JSONObject(trimmed))
            } catch (_: Exception) {
                null
            }
        }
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
