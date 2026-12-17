package com.endurain.endurain.health

import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.DistanceRecord
import androidx.health.connect.client.records.ExerciseRouteResult
import androidx.health.connect.client.records.ExerciseSegment
import androidx.health.connect.client.records.ExerciseSessionRecord
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_BIKING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_HIKING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_PADDLING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_ROWING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_SAILING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_SKATING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_SKIING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_SNOWBOARDING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_SNOWSHOEING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_SURFING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_SWIMMING_OPEN_WATER
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_ICE_SKATING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_OTHER_WORKOUT
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_RUNNING
import androidx.health.connect.client.records.ExerciseSessionRecord.Companion.EXERCISE_TYPE_WALKING
import androidx.health.connect.client.records.HeartRateRecord
import com.endurain.endurain.activity.SharedFixtures
import java.time.Instant
import java.time.ZoneOffset
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class HealthWorkoutSaveTest {
    private val start = 1_800_000_000_000L
    private val allGranted = setOf(
        HealthPermission.getWritePermission(ExerciseSessionRecord::class),
        HealthPermission.PERMISSION_WRITE_EXERCISE_ROUTE,
        HealthWorkoutSavePayload.WRITE_DISTANCE,
        HealthWorkoutSavePayload.WRITE_HEART_RATE,
    )

    private fun arguments(
        distanceMeters: Double? = 1234.0,
        pauses: LongArray = longArrayOf(),
        route: DoubleArray = doubleArrayOf(),
        heartRate: DoubleArray = doubleArrayOf(),
    ): Map<String, Any?> = mapOf(
        "version" to 1,
        "id" to "local-1",
        "activityType" to "ride",
        "startMs" to start,
        "endMs" to start + 600_000,
        "distanceMeters" to distanceMeters,
        "pauses" to pauses,
        "route" to route,
        "heartRate" to heartRate,
    )

    private fun records(arguments: Map<String, Any?>, granted: Set<String> = allGranted) =
        HealthWorkoutSavePayload.fromArguments(arguments)!!.records(ZoneOffset.UTC, granted)

    @Test
    fun everyWireValueMapsToTheExerciseTypeOfTheVectors() {
        val names = mapOf(
            "RUNNING" to EXERCISE_TYPE_RUNNING,
            "BIKING" to EXERCISE_TYPE_BIKING,
            "WALKING" to EXERCISE_TYPE_WALKING,
            "HIKING" to EXERCISE_TYPE_HIKING,
            "PADDLING" to EXERCISE_TYPE_PADDLING,
            "ROWING" to EXERCISE_TYPE_ROWING,
            "SAILING" to EXERCISE_TYPE_SAILING,
            "SKATING" to EXERCISE_TYPE_SKATING,
            "SKIING" to EXERCISE_TYPE_SKIING,
            "SNOWBOARDING" to EXERCISE_TYPE_SNOWBOARDING,
            "SNOWSHOEING" to EXERCISE_TYPE_SNOWSHOEING,
            "SURFING" to EXERCISE_TYPE_SURFING,
            "SWIMMING_OPEN_WATER" to EXERCISE_TYPE_SWIMMING_OPEN_WATER,
            "ICE_SKATING" to EXERCISE_TYPE_ICE_SKATING,
            "OTHER_WORKOUT" to EXERCISE_TYPE_OTHER_WORKOUT,
        )
        val types = SharedFixtures.load("activity_type_vectors.json").getJSONArray("types")
        assertTrue(types.length() > 0)
        for (i in 0 until types.length()) {
            val vector = types.getJSONObject(i)
            val apiValue = if (vector.isNull("apiValue")) null else vector.getString("apiValue")
            assertEquals(
                "$apiValue",
                names.getValue(vector.getString("healthConnect")),
                HealthConnectExerciseType.forApiValue(apiValue),
            )
        }
    }

    @Test
    fun savesTheSessionWithItsPausesRouteDistanceAndHeartRate() {
        val records = records(
            arguments(
                pauses = longArrayOf(start + 60_000, start + 120_000),
                route = doubleArrayOf(
                    start.toDouble(), 41.1, -8.6, 12.5,
                    start + 1_000.0, 41.2, -8.5, Double.NaN,
                ),
                heartRate = doubleArrayOf(start.toDouble(), 120.0, start + 1_000.0, 125.0),
            ),
        )

        val session = records[0] as ExerciseSessionRecord
        assertEquals("local-1", session.metadata.clientRecordId)
        assertEquals(1L, session.metadata.clientRecordVersion)
        assertEquals(EXERCISE_TYPE_BIKING, session.exerciseType)
        assertEquals(Instant.ofEpochMilli(start), session.startTime)
        assertEquals(Instant.ofEpochMilli(start + 600_000), session.endTime)
        assertEquals(
            listOf(ExerciseSegment.EXERCISE_SEGMENT_TYPE_PAUSE),
            session.segments.map { it.segmentType },
        )
        val route = (session.exerciseRouteResult as ExerciseRouteResult.Data).exerciseRoute
        assertEquals(2, route.route.size)
        assertEquals(12.5, route.route[0].altitude!!.inMeters, 1e-9)
        assertNull(route.route[1].altitude)

        val distance = records[1] as DistanceRecord
        assertEquals("local-1-distance", distance.metadata.clientRecordId)
        assertEquals(1234.0, distance.distance.inMeters, 1e-9)

        val heartRate = records[2] as HeartRateRecord
        assertEquals("local-1-heart-rate", heartRate.metadata.clientRecordId)
        assertEquals(listOf(120L, 125L), heartRate.samples.map { it.beatsPerMinute })
    }

    @Test
    fun leavesOutWhatTheAppMayNotWrite() {
        val records = records(
            arguments(
                route = doubleArrayOf(start.toDouble(), 41.1, -8.6, 12.5),
                heartRate = doubleArrayOf(start.toDouble(), 120.0),
            ),
            granted = setOf(HealthPermission.getWritePermission(ExerciseSessionRecord::class)),
        )

        assertEquals(1, records.size)
        assertTrue((records[0] as ExerciseSessionRecord).exerciseRouteResult is ExerciseRouteResult.NoData)
    }

    @Test
    fun leavesOutAZeroDistanceAndReadingsOutsideTheSession() {
        val records = records(
            arguments(
                distanceMeters = null,
                heartRate = doubleArrayOf(start - 1_000.0, 120.0),
            ),
        )

        assertEquals(1, records.size)
    }

    @Test
    fun rejectsAMalformedPayload() {
        assertNull(HealthWorkoutSavePayload.fromArguments(arguments() + ("version" to 2)))
        assertNull(HealthWorkoutSavePayload.fromArguments(arguments() + ("route" to listOf(1.0))))
        assertNull(HealthWorkoutSavePayload.fromArguments(arguments() + ("endMs" to start - 1)))
        assertNull(HealthWorkoutSavePayload.fromArguments("not a map"))
    }
}
