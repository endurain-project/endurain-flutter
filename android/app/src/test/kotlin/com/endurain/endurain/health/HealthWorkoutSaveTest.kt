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
import org.json.JSONObject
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

    // test/fixtures/health_workout_save.json, which the Dart and Swift tests
    // read too.
    private val contract = SharedFixtures.load("health_workout_save.json")

    private fun JSONObject.objects(key: String): List<JSONObject> =
        getJSONArray(key).let { array -> (0 until array.length()).map(array::getJSONObject) }

    private fun JSONObject.doubleOrNull(key: String): Double? = if (isNull(key)) null else getDouble(key)

    /** The fixture's `arguments` as the Flutter codec hands them over. */
    private fun JSONObject.asChannelArguments(): Map<String, Any?> =
        keys().asSequence().associateWith { key ->
            when (key) {
                "pauses" -> getJSONArray(key).let { list -> LongArray(list.length(), list::getLong) }
                "route", "heartRate" ->
                    getJSONArray(key).let { list ->
                        DoubleArray(list.length()) { if (list.isNull(it)) Double.NaN else list.getDouble(it) }
                    }
                else -> get(key).takeUnless { it == JSONObject.NULL }
            }
        }

    @Test
    fun theChannelMatchesTheFixture() {
        val errorCodes = contract.getJSONObject("errorCodes")

        assertEquals(contract.getString("channel"), HealthWorkoutSaveChannel.CHANNEL_NAME)
        assertEquals(contract.getString("method"), HealthWorkoutSaveChannel.METHOD_SAVE)
        assertEquals(contract.getInt("payloadVersion"), HealthWorkoutSavePayload.PAYLOAD_VERSION)
        assertEquals(errorCodes.getString("permissionDenied"), HealthWorkoutSaveChannel.ERROR_PERMISSION_DENIED)
        assertEquals(errorCodes.getString("notSupported"), HealthWorkoutSaveChannel.ERROR_NOT_SUPPORTED)
        assertEquals(errorCodes.getString("healthError"), HealthWorkoutSaveChannel.ERROR_HEALTH)
        assertEquals(errorCodes.getString("invalidArgument"), HealthWorkoutSaveChannel.ERROR_INVALID_ARGUMENT)
    }

    @Test
    fun savesTheWorkoutsOfTheFixture() {
        for (vector in contract.objects("workouts")) {
            val name = vector.getString("name")
            val workout = vector.getJSONObject("workout")

            val records = records(vector.getJSONObject("arguments").asChannelArguments())

            val session = records.filterIsInstance<ExerciseSessionRecord>().single()
            assertEquals(name, workout.getString("id"), session.metadata.clientRecordId)
            assertEquals(
                name,
                HealthConnectExerciseType.forApiValue(workout.getString("activityType")),
                session.exerciseType,
            )
            assertEquals(name, workout.getLong("startMs"), session.startTime.toEpochMilli())
            assertEquals(name, workout.getLong("endMs"), session.endTime.toEpochMilli())
            assertEquals(
                name,
                workout.objects("pauses").map { it.getLong("startMs") to it.getLong("endMs") },
                session.segments.map { it.startTime.toEpochMilli() to it.endTime.toEpochMilli() },
            )
            val route = (session.exerciseRouteResult as? ExerciseRouteResult.Data)?.exerciseRoute?.route.orEmpty()
            assertEquals(
                name,
                workout.objects("route").map {
                    listOf(
                        it.getLong("timeMs"),
                        it.getDouble("latitude"),
                        it.getDouble("longitude"),
                        it.doubleOrNull("elevation"),
                    )
                },
                route.map { listOf(it.time.toEpochMilli(), it.latitude, it.longitude, it.altitude?.inMeters) },
            )
            assertEquals(
                name,
                workout.doubleOrNull("distanceMeters"),
                records.filterIsInstance<DistanceRecord>().singleOrNull()?.distance?.inMeters,
            )
            assertEquals(
                name,
                workout.objects("heartRate").map { it.getLong("timeMs") to it.getLong("bpm") },
                records.filterIsInstance<HeartRateRecord>().flatMap { it.samples }
                    .map { it.time.toEpochMilli() to it.beatsPerMinute },
            )
        }
    }

    @Test
    fun rejectsAMalformedPayload() {
        val valid = contract.objects("workouts").first().getJSONObject("arguments").asChannelArguments()
        for (case in contract.objects("malformed")) {
            val set = case.getJSONObject("set")
            val changed = set.keys().asSequence().associateWith { key ->
                set.optJSONArray(key)?.let { list -> List(list.length(), list::getDouble) } ?: set.get(key)
            }
            val removed = case.getJSONArray("remove").let { list -> List(list.length(), list::getString) }
            val arguments = valid + changed - removed.toSet()

            assertNull(case.getString("name"), HealthWorkoutSavePayload.fromArguments(arguments))
        }
        assertNull(HealthWorkoutSavePayload.fromArguments("not a map"))
    }
}
