package com.endurain.endurain.watchlink

import com.endurain.endurain.activity.LapMarkData
import com.endurain.endurain.activity.LapMarkRule
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject
import java.io.File
import java.io.IOException

/** A pause of a recording, between the clock stopping and starting again. */
data class WatchPause(
    val startMillis: Long,
    val endMillis: Long,
) {
    fun toJson(): JSONObject =
        JSONObject().apply {
            put("start", startMillis)
            put("end", endMillis)
        }

    /** The pause as the handoff envelope lists it. */
    fun toEnvelopeJson(): JSONObject =
        JSONObject().apply {
            put("start", WatchProtocol.timestamp(startMillis))
            put("end", WatchProtocol.timestamp(endMillis))
        }

    companion object {
        fun fromJson(json: JSONObject): WatchPause? {
            if (!json.has("start") || !json.has("end")) return null
            return WatchPause(json.optLong("start"), json.optLong("end"))
        }
    }
}

/**
 * Timing state of a workout being recorded on the watch.
 *
 * Persisted on every pause and resume, so a session interrupted by a crash
 * can still be finished with the right duration. Each resume starts a new
 * segment, matching the phone recorders, so a pause shows as a track break.
 */
data class WatchRecording(
    val sessionId: String,
    val activityType: WatchActivityType,
    val startedAtMillis: Long,
    val segmentIndex: Int = 0,
    /** Active time accumulated before the current run of the clock. */
    val activeMillisBeforeCurrentRun: Long = 0,
    /** When the clock last started; null while paused. */
    val currentRunStartedAtMillis: Long? = startedAtMillis,
    /** Last total distance reported, so a re-attached recording does not show 0. */
    val lastDistanceMeters: Double? = null,
    /** Whether Health Services pauses and resumes this workout on its own. */
    val autoPauseEnabled: Boolean = false,
    /** Whether the phone has auto-pause on but this watch cannot auto-pause the activity, which the watch tells the user. */
    val autoPauseUnavailable: Boolean = false,
    /** Whether the current pause was made by auto-pause rather than the user. */
    val pausedAutomatically: Boolean = false,
    /** The pauses that ended, in time order. */
    val pauses: List<WatchPause> = emptyList(),
    /** When the current pause began; null while the clock runs. */
    val currentPauseStartedAtMillis: Long? = null,
    /**
     * The split alerts of this workout, with the interval fixed at its
     * start; null for a recording saved before splits were tracked, which
     * goes on without them.
     */
    val splits: WatchSplitTracker? = null,
    /**
     * The phone account signed in when the workout started, kept for its
     * whole run so a switch on the phone never moves it; null when none was,
     * or for a recording saved before the account was kept.
     */
    val account: WatchAccount? = null,
    /** The Lap presses of this workout, oldest first; none for a recording saved before laps existed. */
    val laps: List<LapMarkData> = emptyList(),
) {
    val isPaused: Boolean
        get() = currentRunStartedAtMillis == null

    /** Active (unpaused) milliseconds as of [nowMillis]. */
    fun elapsedMillis(nowMillis: Long): Long {
        val runStart = currentRunStartedAtMillis ?: return activeMillisBeforeCurrentRun
        return activeMillisBeforeCurrentRun + maxOf(0L, nowMillis - runStart)
    }

    /** Whether the clock ran at [atMillis]: not before the start, nor in a pause. */
    fun isRunningAt(atMillis: Long): Boolean {
        if (atMillis < startedAtMillis) return false
        if (currentPauseStartedAtMillis?.let { atMillis >= it } == true) return false
        return pauses.none { atMillis >= it.startMillis && atMillis < it.endMillis }
    }

    /**
     * The segment the clock was in at [atMillis], or null when it did not run
     * then: each pause that ended later had not yet started its new segment.
     */
    fun segmentIndexAt(atMillis: Long): Int? =
        if (isRunningAt(atMillis)) segmentIndex - pauses.count { atMillis < it.endMillis } else null

    /** Stops the clock at [atMillis]; [automatically] says auto-pause made the pause. */
    fun paused(
        atMillis: Long,
        automatically: Boolean = false,
    ): WatchRecording =
        if (isPaused) {
            this
        } else {
            copy(
                activeMillisBeforeCurrentRun = elapsedMillis(atMillis),
                currentRunStartedAtMillis = null,
                currentPauseStartedAtMillis = atMillis,
                pausedAutomatically = automatically,
            )
        }

    fun resumed(atMillis: Long): WatchRecording =
        if (!isPaused) {
            this
        } else {
            copy(
                currentRunStartedAtMillis = atMillis,
                segmentIndex = segmentIndex + 1,
                pausedAutomatically = false,
                pauses = currentPauseStartedAtMillis?.let { pauses + WatchPause(it, maxOf(it, atMillis)) } ?: pauses,
                currentPauseStartedAtMillis = null,
            )
        }

    /**
     * This recording with a mark for a press at [nowMillis] appended, or null
     * when [LapMarkRule] ignores the press. [movingSeconds] is the workout's
     * active time then and [distanceMeters] the watch's distance, when it has one.
     */
    fun lapped(
        nowMillis: Long,
        movingSeconds: Int,
        distanceMeters: Double?,
    ): WatchRecording? {
        val mark =
            LapMarkRule.next(laps.lastOrNull(), startedAtMillis, nowMillis, movingSeconds, distanceMeters)
                ?: return null
        return copy(laps = laps + mark)
    }

    /**
     * The milliseconds from [fromMillis] to [toMillis] the clock ran: the
     * time between them less every pause as of [toMillis] that overlaps it.
     */
    fun activeMillisBetween(
        fromMillis: Long,
        toMillis: Long,
    ): Long {
        if (toMillis <= fromMillis) return 0L
        val paused =
            pausesEndingAt(toMillis).sumOf { maxOf(0L, minOf(it.endMillis, toMillis) - maxOf(it.startMillis, fromMillis)) }
        return maxOf(0L, toMillis - fromMillis - paused)
    }

    /** Every pause as of [endedAtMillis]: the ended ones, and the one still open closed there. */
    fun pausesEndingAt(endedAtMillis: Long): List<WatchPause> =
        pauses + listOfNotNull(currentPauseStartedAtMillis?.let { WatchPause(it, maxOf(it, endedAtMillis)) })

    fun toJson(): JSONObject =
        JSONObject().apply {
            put("sessionId", sessionId)
            put("activityType", activityType.apiValue)
            put("startedAt", startedAtMillis)
            put("segmentIndex", segmentIndex)
            put("activeMillisBeforeCurrentRun", activeMillisBeforeCurrentRun)
            currentRunStartedAtMillis?.let { put("currentRunStartedAt", it) }
            lastDistanceMeters?.let { put("lastDistanceMeters", it) }
            put("autoPauseEnabled", autoPauseEnabled)
            put("autoPauseUnavailable", autoPauseUnavailable)
            put("pausedAutomatically", pausedAutomatically)
            put("pauses", JSONArray().apply { pauses.forEach { put(it.toJson()) } })
            currentPauseStartedAtMillis?.let { put("currentPauseStartedAt", it) }
            splits?.let { put("splits", it.toJson()) }
            putAccount(account)
            if (laps.isNotEmpty()) put("laps", JSONArray().apply { laps.forEach { put(it.toJson()) } })
        }

    companion object {
        fun fromJson(json: JSONObject): WatchRecording? {
            val sessionId = json.optString("sessionId", "")
            val type = WatchActivityType.fromApiValue(json.optString("activityType", ""))
            if (sessionId.isEmpty() || type == null || !json.has("startedAt")) return null
            val startedAt = json.optLong("startedAt")
            val segmentIndex = json.optInt("segmentIndex", 0)
            val activeBeforeRun = json.optLong("activeMillisBeforeCurrentRun", 0)
            val currentRunStartedAt =
                if (json.has("currentRunStartedAt")) json.optLong("currentRunStartedAt") else null
            return WatchRecording(
                sessionId = sessionId,
                activityType = type,
                startedAtMillis = startedAt,
                segmentIndex = segmentIndex,
                activeMillisBeforeCurrentRun = activeBeforeRun,
                currentRunStartedAtMillis = currentRunStartedAt,
                lastDistanceMeters =
                    json.optDouble("lastDistanceMeters", Double.NaN).takeIf { it.isFinite() },
                // Recordings saved before auto-pause existed ran without it.
                autoPauseEnabled = json.optBoolean("autoPauseEnabled", false),
                autoPauseUnavailable = json.optBoolean("autoPauseUnavailable", false),
                pausedAutomatically = json.optBoolean("pausedAutomatically", false),
                // Recordings saved before the pauses were kept have no history.
                pauses = json.optJSONArray("pauses").pauseList(),
                currentPauseStartedAtMillis =
                    when {
                        json.has("currentPauseStartedAt") -> json.optLong("currentPauseStartedAt")
                        // A recording saved paused before pause times were kept. With no
                        // earlier pause (only resuming ends one and starts a segment), the
                        // pause began when the active time before it ran out. After an
                        // earlier pause the older app saved nothing to derive the start
                        // from, so it stays unknown.
                        currentRunStartedAt == null && segmentIndex == 0 -> startedAt + activeBeforeRun
                        else -> null
                    },
                splits = json.optJSONObject("splits")?.let(WatchSplitTracker::fromJson),
                account =
                    WatchAccount.of(
                        json.opt(WatchProtocol.KEY_CONNECTION_ORIGIN),
                        json.opt(WatchProtocol.KEY_CONNECTION_PROFILE_ID),
                    ),
                // Absent in a recording saved before laps existed.
                laps = LapMarkData.listFromJson(json.opt("laps")),
            )
        }

        private fun JSONArray?.pauseList(): List<WatchPause> =
            if (this == null) {
                emptyList()
            } else {
                (0 until length()).mapNotNull { optJSONObject(it)?.let(WatchPause::fromJson) }
            }
    }
}

/** Puts the keys of [account] into this object, or neither when there is none. */
internal fun JSONObject.putAccount(account: WatchAccount?) {
    if (account == null) return
    put(WatchProtocol.KEY_CONNECTION_ORIGIN, account.connectionOrigin)
    put(WatchProtocol.KEY_CONNECTION_PROFILE_ID, account.connectionProfileId)
}

/**
 * One GPS fix recorded on the watch.
 *
 * Serializes with the short keys of the Dart `RecordedActivityPoint`, so the
 * phone can hand the points to Dart unchanged. Health Services location
 * samples carry no speed, so unlike the Apple Watch's points these have none.
 */
data class WatchRecordedPoint(
    val timestampMillis: Long,
    val latitude: Double,
    val longitude: Double,
    val segmentIndex: Int,
    val elevationMeters: Double? = null,
    val horizontalAccuracyMeters: Double? = null,
    val verticalAccuracyMeters: Double? = null,
    val headingDegrees: Double? = null,
    val heartRateBpm: Int? = null,
) {
    fun toJson(): JSONObject =
        JSONObject().apply {
            put("t", WatchProtocol.timestamp(timestampMillis))
            put("lat", latitude)
            put("lon", longitude)
            put("seg", segmentIndex)
            elevationMeters?.let { put("ele", it) }
            horizontalAccuracyMeters?.let { put("hAcc", it) }
            verticalAccuracyMeters?.let { put("vAcc", it) }
            headingDegrees?.let { put("head", it) }
            heartRateBpm?.let { put("hr", it) }
        }

    companion object {
        fun fromJson(json: JSONObject): WatchRecordedPoint? {
            val time = WatchProtocol.parseTimestamp(json.optString("t", "")) ?: return null
            val latitude = json.finiteDouble("lat") ?: return null
            val longitude = json.finiteDouble("lon") ?: return null
            if (latitude !in -90.0..90.0 || longitude !in -180.0..180.0) return null
            return WatchRecordedPoint(
                timestampMillis = time,
                latitude = latitude,
                longitude = longitude,
                segmentIndex = json.optInt("seg", 0),
                elevationMeters = json.finiteDouble("ele"),
                horizontalAccuracyMeters = json.finiteDouble("hAcc"),
                verticalAccuracyMeters = json.finiteDouble("vAcc"),
                headingDegrees = json.finiteDouble("head"),
                heartRateBpm = if (json.has("hr")) json.optInt("hr") else null,
            )
        }

        private fun JSONObject.finiteDouble(key: String): Double? {
            if (!has(key)) return null
            val value = optDouble(key, Double.NaN)
            return value.takeIf { it.isFinite() }
        }
    }
}

/**
 * One heart-rate reading of a recording, kept apart from the GPS points so a
 * workout without a route still has its heart rate.
 *
 * Serializes with the keys of the Dart `WatchHeartRateReading`. A line of an
 * older log may carry a segment index; it is ignored.
 */
data class WatchHeartRateReading(
    val timestampMillis: Long,
    val bpm: Int,
) {
    fun toJson(): JSONObject =
        JSONObject().apply {
            put("t", WatchProtocol.timestamp(timestampMillis))
            put("bpm", bpm)
        }

    companion object {
        fun fromJson(json: JSONObject): WatchHeartRateReading? {
            val time = WatchProtocol.parseTimestamp(json.optString("t", "")) ?: return null
            if (!json.has("bpm")) return null
            return WatchHeartRateReading(time, json.optInt("bpm"))
        }
    }
}

/** A recording read back from disk: its timing state, GPS points and heart-rate readings. */
data class WatchSavedRecording(
    val recording: WatchRecording,
    val points: List<WatchRecordedPoint>,
    val heartRate: List<WatchHeartRateReading>,
)

/**
 * Durable copy of the workout being recorded on the watch: the timing state
 * in `recording.json`, the points appended to `points.jsonl` and the
 * heart-rate readings appended to `heart_rate.jsonl`.
 *
 * Lets a workout interrupted by a crash or a killed process be resumed, or
 * at least finished and sent, instead of being lost.
 */
class WatchRecordingStore(val directory: File) {
    private val recordingFile = File(directory, "recording.json")
    private val pointsFile = File(directory, "points.jsonl")
    private val heartRateFile = File(directory, "heart_rate.jsonl")

    /** Starts a new recording, discarding any previous one. */
    @Throws(IOException::class)
    fun begin(recording: WatchRecording) {
        clear()
        if (!directory.mkdirs() && !directory.isDirectory) {
            throw IOException("Could not create ${directory.name}")
        }
        update(recording)
        pointsFile.writeBytes(ByteArray(0))
        heartRateFile.writeBytes(ByteArray(0))
    }

    @Throws(IOException::class)
    fun update(recording: WatchRecording) {
        writeFileAtomically(recordingFile, recording.toJson().toString().toByteArray(Charsets.UTF_8))
    }

    /**
     * Appends [points], one line each, and flushes them to disk before
     * returning. A crash can cut the last line short; it is ended first, or
     * the first new point would be glued onto it and lost with it on load.
     */
    @Throws(IOException::class)
    fun append(points: List<WatchRecordedPoint>) {
        if (points.isEmpty()) return
        val lines = points.joinToString(separator = "") { it.toJson().toString() + "\n" }
        appendLogData(pointsFile, lines.toByteArray(Charsets.UTF_8))
    }

    /** Appends [readings] to the heart-rate log the way [append] does the points. */
    @Throws(IOException::class)
    fun appendHeartRate(readings: List<WatchHeartRateReading>) {
        if (readings.isEmpty()) return
        val lines = readings.joinToString(separator = "") { it.toJson().toString() + "\n" }
        appendLogData(heartRateFile, lines.toByteArray(Charsets.UTF_8))
    }

    /** Whether an unfinished recording is on disk, without reading its points. */
    fun hasRecording(): Boolean = recordingFile.isFile

    /**
     * The unfinished recording with its points and heart-rate readings, or
     * null when there is none. A recording saved before the heart-rate log
     * existed loads with no readings.
     *
     * A `recording.json` that exists but cannot be read or parsed is
     * unrecoverable (the timing state is lost), so it is cleared here: left
     * on disk, [hasRecording] would keep reporting a workout that can never
     * be restored, and a sticky service restart would treat it as a live one.
     * The caller learns of it from the null result while [hasRecording] was
     * true, and logs it (this shared code stays free of `android.util.Log`
     * so the phone's plain JVM tests can run it).
     */
    fun load(): WatchSavedRecording? {
        if (!recordingFile.isFile) return null
        val recording =
            try {
                WatchRecording.fromJson(JSONObject(recordingFile.readText()))
            } catch (_: IOException) {
                null
            } catch (_: JSONException) {
                null
            }
        if (recording == null) {
            clear()
            return null
        }
        val points = readLog(pointsFile, WatchRecordedPoint::fromJson)
        val heartRate = readLog(heartRateFile, WatchHeartRateReading::fromJson)
        return WatchSavedRecording(recording, points, heartRate)
    }

    /** The entries of a JSON-lines [file]; a line cut short by a crash is skipped. */
    private fun <T : Any> readLog(
        file: File,
        parse: (JSONObject) -> T?,
    ): List<T> =
        try {
            file.readLines()
        } catch (_: IOException) {
            emptyList()
        }.mapNotNull { line ->
            if (line.isBlank()) return@mapNotNull null
            try {
                parse(JSONObject(line))
            } catch (_: JSONException) {
                null
            }
        }


    fun clear() {
        directory.deleteRecursively()
    }
}
