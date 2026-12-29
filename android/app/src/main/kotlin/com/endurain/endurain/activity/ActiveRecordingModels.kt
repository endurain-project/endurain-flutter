package com.endurain.endurain.activity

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
    /**
     * The pauses that ended, oldest first (see [SessionTiming.pausesEndedAt]);
     * one still open starts at [pausedAt]. Null when they are not known: the
     * session was started before schema version 5, or rebuilt from its points.
     */
    val pauses: List<RecordingPauseData>? = null,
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
            pauses?.let { pauses -> put("pauses", JSONArray(pauses.map { JSONObject(it.toMap()) })) }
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
        pauses?.let { pauses -> map["pauses"] = pauses.map { it.toMap() } }
        return map
    }

    companion object {
        const val SCHEMA_VERSION = 5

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
                pauses = RecordingPauseData.listFromJson(json.opt("pauses")),
                schemaVersion = json.optInt("schemaVersion", SCHEMA_VERSION),
            )
        }
    }
}

/** A pause of the recording that ended, both times ISO-8601 UTC. */
data class RecordingPauseData(
    val start: String,
    val end: String,
) {
    fun toMap(): Map<String, String> = mapOf("start" to start, "end" to end)

    companion object {
        /**
         * Reads a session's `pauses` value: anything but an array is unknown
         * pauses (null), and an entry without two valid times is skipped.
         */
        fun listFromJson(value: Any?): List<RecordingPauseData>? {
            val array = value as? JSONArray ?: return null
            return (0 until array.length()).mapNotNull { index ->
                val entry = array.optJSONObject(index) ?: return@mapNotNull null
                val start = entry.optStringOrNull("start")
                val end = entry.optStringOrNull("end")
                if (start == null || end == null ||
                    IsoTime.toEpochMillisExact(start) == null || IsoTime.toEpochMillisExact(end) == null
                ) {
                    null
                } else {
                    RecordingPauseData(start, end)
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

/** One reading of an external sensor, as Dart's `RecordedSensorSample` parses it. */
data class RecordedSensorSampleData(
    val kind: String,
    val timestamp: String,
    val value: Int,
) {
    fun toMap(): Map<String, Any> =
        mapOf("schemaVersion" to 1, "kind" to kind, "t" to timestamp, "value" to value)

    companion object {
        const val KIND_HEART_RATE = "heartRate"
        const val KIND_POWER = "power"
        const val KIND_CADENCE = "cadence"
    }
}
