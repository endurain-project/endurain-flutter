package com.endurain.endurain.health

import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.DistanceRecord
import androidx.health.connect.client.records.ExerciseRoute
import androidx.health.connect.client.records.ExerciseSegment
import androidx.health.connect.client.records.ExerciseSessionRecord
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.Record
import androidx.health.connect.client.records.metadata.Device
import androidx.health.connect.client.records.metadata.Metadata
import androidx.health.connect.client.units.Length
import java.time.Instant
import java.time.ZoneId

/** The Health Connect exercise type of an Endurain activity type. */
object HealthConnectExerciseType {
    /**
     * The exercise type a recording of [apiValue] (`ActivityType.apiValue`) is
     * saved as; anything else is saved as other.
     */
    fun forApiValue(apiValue: String?): Int = when (apiValue) {
        "run", "trail_run", "track_run" -> ExerciseSessionRecord.EXERCISE_TYPE_RUNNING
        "ride", "gravel_ride", "mtb_ride", "commuting_ride", "ebike_ride", "ebike_mountain_ride" ->
            ExerciseSessionRecord.EXERCISE_TYPE_BIKING
        "walk" -> ExerciseSessionRecord.EXERCISE_TYPE_WALKING
        "hike" -> ExerciseSessionRecord.EXERCISE_TYPE_HIKING
        "snow_shoeing" -> ExerciseSessionRecord.EXERCISE_TYPE_SNOWSHOEING
        "sailing" -> ExerciseSessionRecord.EXERCISE_TYPE_SAILING
        "rowing" -> ExerciseSessionRecord.EXERCISE_TYPE_ROWING
        "kayaking", "stand_up_paddling" -> ExerciseSessionRecord.EXERCISE_TYPE_PADDLING
        "surf", "windsurf" -> ExerciseSessionRecord.EXERCISE_TYPE_SURFING
        "open_water_swimming" -> ExerciseSessionRecord.EXERCISE_TYPE_SWIMMING_OPEN_WATER
        "alpine_ski", "nordic_ski" -> ExerciseSessionRecord.EXERCISE_TYPE_SKIING
        "snowboard" -> ExerciseSessionRecord.EXERCISE_TYPE_SNOWBOARDING
        "ice_skate" -> ExerciseSessionRecord.EXERCISE_TYPE_ICE_SKATING
        "inline_skating" -> ExerciseSessionRecord.EXERCISE_TYPE_SKATING
        else -> ExerciseSessionRecord.EXERCISE_TYPE_OTHER_WORKOUT
    }
}

/**
 * A recording the phone saves to Health Connect, as Dart sends it. Mirrors
 * `HealthWorkoutSaveChannelContract` in
 * `lib/features/health/services/health_package_workout_save_adapter.dart`,
 * pinned by `test/fixtures/health_workout_save.json`.
 *
 * [pauses] is flat `[startMs, endMs, ...]`, [route] flat
 * `[timeMs, latitude, longitude, elevation, ...]` with NaN for a missing
 * elevation, and [heartRate] flat `[timeMs, bpm, ...]`.
 */
class HealthWorkoutSavePayload(
    val id: String,
    val activityType: String,
    val start: Instant,
    val end: Instant,
    val distanceMeters: Double?,
    val pauses: LongArray,
    val route: DoubleArray,
    val heartRate: DoubleArray,
) {
    /**
     * The records to insert: the session (with its pauses and, when allowed,
     * its route), its distance and its heart rate, each of them only when the
     * [granted] permissions let the app write it. Each record has a client id
     * derived from [id], so saving the same recording again replaces them.
     */
    fun records(zone: ZoneId, granted: Set<String>): List<Record> {
        val startOffset = zone.rules.getOffset(start)
        val endOffset = zone.rules.getOffset(end)
        val records = mutableListOf<Record>(
            ExerciseSessionRecord(
                startTime = start,
                startZoneOffset = startOffset,
                endTime = end,
                endZoneOffset = endOffset,
                metadata = metadata(id),
                exerciseType = HealthConnectExerciseType.forApiValue(activityType),
                segments = pauseSegments(),
                exerciseRoute = if (HealthPermission.PERMISSION_WRITE_EXERCISE_ROUTE in granted) {
                    exerciseRoute()
                } else {
                    null
                },
            ),
        )
        val distance = distanceMeters
        if (distance != null && distance > 0 && end > start && WRITE_DISTANCE in granted) {
            records += DistanceRecord(
                startTime = start,
                startZoneOffset = startOffset,
                endTime = end,
                endZoneOffset = endOffset,
                distance = Length.meters(distance),
                metadata = metadata("$id-distance"),
            )
        }
        val samples = heartRateSamples()
        if (samples.isNotEmpty() && WRITE_HEART_RATE in granted) {
            records += HeartRateRecord(
                startTime = start,
                startZoneOffset = startOffset,
                endTime = end,
                endZoneOffset = endOffset,
                samples = samples,
                metadata = metadata("$id-heart-rate"),
            )
        }
        return records
    }

    private fun pauseSegments(): List<ExerciseSegment> =
        (0 until pauses.size / 2).mapNotNull { i ->
            val pauseStart = Instant.ofEpochMilli(pauses[2 * i]).coerceIn(start, end)
            val pauseEnd = Instant.ofEpochMilli(pauses[2 * i + 1]).coerceIn(start, end)
            if (pauseEnd > pauseStart) {
                ExerciseSegment(
                    startTime = pauseStart,
                    endTime = pauseEnd,
                    segmentType = ExerciseSegment.EXERCISE_SEGMENT_TYPE_PAUSE,
                )
            } else {
                null
            }
        }

    /** The route, without points outside the session, which Health Connect refuses. */
    private fun exerciseRoute(): ExerciseRoute? {
        val locations = (0 until route.size / 4).mapNotNull { i ->
            val time = instantOf(route[4 * i])
            if (time < start || time > end) return@mapNotNull null
            val elevation = route[4 * i + 3]
            ExerciseRoute.Location(
                time = time,
                latitude = route[4 * i + 1],
                longitude = route[4 * i + 2],
                altitude = if (elevation.isNaN()) null else Length.meters(elevation),
            )
        }
        return if (locations.isEmpty()) null else ExerciseRoute(locations)
    }

    private fun heartRateSamples(): List<HeartRateRecord.Sample> =
        (0 until heartRate.size / 2).mapNotNull { i ->
            val time = instantOf(heartRate[2 * i])
            if (time < start || time > end) return@mapNotNull null
            HeartRateRecord.Sample(time = time, beatsPerMinute = heartRate[2 * i + 1].toLong())
        }

    companion object {
        const val PAYLOAD_VERSION = 1

        internal val WRITE_DISTANCE = HealthPermission.getWritePermission(DistanceRecord::class)
        internal val WRITE_HEART_RATE = HealthPermission.getWritePermission(HeartRateRecord::class)

        /**
         * Health Connect requires a device for actively recorded data; the
         * payload does not say whether the phone or a Wear OS watch recorded
         * it, so the device type is unknown.
         */
        private fun metadata(clientRecordId: String) =
            Metadata.activelyRecorded(
                device = Device(type = Device.TYPE_UNKNOWN),
                clientRecordId = clientRecordId,
                clientRecordVersion = 1L,
            )

        private fun instantOf(ms: Double): Instant = Instant.ofEpochMilli(ms.toLong())

        /** The payload of a `saveWorkout` call, or null when it is malformed. */
        fun fromArguments(arguments: Any?): HealthWorkoutSavePayload? {
            val args = arguments as? Map<*, *> ?: return null
            if ((args["version"] as? Number)?.toInt() != PAYLOAD_VERSION) return null
            val startMs = (args["startMs"] as? Number)?.toLong() ?: return null
            val endMs = (args["endMs"] as? Number)?.toLong() ?: return null
            if (endMs < startMs) return null
            return HealthWorkoutSavePayload(
                id = args["id"] as? String ?: return null,
                activityType = args["activityType"] as? String ?: return null,
                start = Instant.ofEpochMilli(startMs),
                end = Instant.ofEpochMilli(endMs),
                distanceMeters = (args["distanceMeters"] as? Number)?.toDouble(),
                pauses = args["pauses"] as? LongArray ?: return null,
                route = args["route"] as? DoubleArray ?: return null,
                heartRate = args["heartRate"] as? DoubleArray ?: return null,
            )
        }
    }
}
