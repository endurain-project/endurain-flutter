package com.endurain.endurain.watchlink

import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.roundToLong

/**
 * Builds the handoff envelope for a finished watch workout.
 *
 * The result is exactly what the Dart `WatchSessionHandoff.fromJson` reads:
 * the session in the shape of `ActiveActivitySession`, the points in the
 * shape of `RecordedActivityPoint`, every heart-rate reading (also for a
 * workout without GPS, which the phone uploads without a map), every pause,
 * the lap marks when there are any, the total distance when there is one and
 * the account the workout belongs to when it has one. The Wear OS app saves
 * no workout to a health platform, so unlike the Apple Watch's envelope this one never
 * carries a `healthWorkoutId`.
 */
object WatchHandoffBuilder {
    fun envelope(
        recording: WatchRecording,
        points: List<WatchRecordedPoint>,
        heartRate: List<WatchHeartRateReading>,
        distanceMeters: Double?,
        endedAtMillis: Long,
        elapsedMillis: Long,
    ): JSONObject {
        val session =
            JSONObject().apply {
                put("schemaVersion", WatchProtocol.SESSION_SCHEMA_VERSION)
                put("localSessionId", recording.sessionId)
                put("activityType", recording.activityType.apiValue)
                put("status", "completed")
                put("startedAt", WatchProtocol.timestamp(recording.startedAtMillis))
                put("endedAt", WatchProtocol.timestamp(maxOf(endedAtMillis, recording.startedAtMillis)))
                put("elapsedDurationSeconds", maxOf(0L, (elapsedMillis / 1000.0).roundToLong()))
                put("currentSegmentIndex", recording.segmentIndex)
                put("autoPauseEnabled", recording.autoPauseEnabled)
                // Health Services decides when to pause on its own; the
                // phone's default delay is recorded for the session's shape only.
                put("autoPauseDelaySeconds", WatchProtocol.DEFAULT_AUTO_PAUSE_DELAY_SECONDS)
                put("pausedAutomatically", false)
                putAccount(recording.account)
                if (recording.laps.isNotEmpty()) {
                    put("laps", JSONArray().apply { recording.laps.forEach { put(it.toJson()) } })
                }
            }
        val endedAt = maxOf(endedAtMillis, recording.startedAtMillis)
        return JSONObject().apply {
            put("version", WatchProtocol.PAYLOAD_VERSION)
            put("source", WatchProtocol.SOURCE)
            put("session", session)
            distanceMeters?.takeIf { it > 0 }?.let { put("distanceMeters", it) }
            // A pause still open when the workout ends closes at its end.
            put("pauses", JSONArray().apply { recording.pausesEndingAt(endedAt).forEach { put(it.toEnvelopeJson()) } })
            put(
                "heartRate",
                JSONArray().apply {
                    heartRate.sortedBy { it.timestampMillis }.forEach { put(it.toJson()) }
                },
            )
            put(
                "points",
                JSONArray().apply {
                    points.sortedBy { it.timestampMillis }.forEach { put(it.toJson()) }
                },
            )
        }
    }

    fun bytes(
        recording: WatchRecording,
        points: List<WatchRecordedPoint>,
        heartRate: List<WatchHeartRateReading>,
        distanceMeters: Double?,
        endedAtMillis: Long,
        elapsedMillis: Long,
    ): ByteArray =
        envelope(recording, points, heartRate, distanceMeters, endedAtMillis, elapsedMillis)
            .toString()
            .toByteArray(Charsets.UTF_8)

    /** When a recording that was cut short ended: its last point or heart-rate reading, or its start. */
    fun endOfInterruptedRecording(
        recording: WatchRecording,
        points: List<WatchRecordedPoint>,
        heartRate: List<WatchHeartRateReading>,
    ): Long =
        maxOf(
            points.maxOfOrNull { it.timestampMillis } ?: recording.startedAtMillis,
            heartRate.maxOfOrNull { it.timestampMillis } ?: recording.startedAtMillis,
            recording.currentPauseStartedAtMillis ?: recording.startedAtMillis,
            recording.startedAtMillis,
        )
}
