package com.endurain.endurain.wear

import com.endurain.endurain.watchlink.WatchActivityType
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import java.util.Locale

class WorkoutFormatTest {
    @Test
    fun durationUsesMinutesThenHours() {
        assertEquals("00:00", WorkoutFormat.duration(0))
        assertEquals("00:59", WorkoutFormat.duration(59_999))
        assertEquals("01:05", WorkoutFormat.duration(65_000))
        assertEquals("1:01:01", WorkoutFormat.duration(3_661_000))
    }

    @Test
    fun durationClampsNegativeValues() {
        assertEquals("00:00", WorkoutFormat.duration(-5_000))
    }

    @Test
    fun distanceIsKilometresOutsideImperialRegions() {
        val distance = WorkoutFormat.distance(1500.0, Locale.GERMANY)
        assertFalse(distance.imperial)
        assertEquals("1,50", distance.value)
    }

    @Test
    fun distanceIsMilesInImperialRegions() {
        val distance = WorkoutFormat.distance(1609.344, Locale.US)
        assertTrue(distance.imperial)
        assertEquals("1.00", distance.value)
    }

    @Test
    fun missingDistanceIsZero() {
        assertEquals("0.00", WorkoutFormat.distance(null, Locale.forLanguageTag("en-AU")).value)
    }

    @Test
    fun imperialRegionsMatchTheSharedFixture() {
        val regions = fixture("imperial_regions.json").getJSONArray("regions")
        val fixture = (0 until regions.length()).map { regions.getString(it) }.toSet()
        assertEquals(fixture, WorkoutFormat.IMPERIAL_REGIONS)
    }

    @Test
    fun paceAndSpeedMatchTheSharedVectors() {
        val vectors = fixture("pace_speed_vectors.json")
        assertEquals(vectors.getDouble("minPaceMetersPerSecond"), WorkoutFormat.MIN_PACE_SPEED, 0.0)
        val showsPace = vectors.getJSONObject("showsPace")
        WatchActivityType.entries.forEach { type ->
            assertEquals(type.apiValue, showsPace.getBoolean(type.apiValue), WorkoutFormat.showsPace(type))
        }
        vectors.cases("pace").forEach { case ->
            val expected = if (case.isNull("expected")) null else case.getString("expected")
            assertEquals(case.getString("name"), expected, WorkoutFormat.pace(case.speed(), case.getBoolean("imperial")))
        }
        vectors.cases("speed").forEach { case ->
            assertEquals(
                case.getString("name"),
                case.getString("expected"),
                WorkoutFormat.speed(case.speed(), case.getBoolean("imperial"), Locale.ROOT),
            )
        }
    }

    private fun JSONObject.cases(key: String): List<JSONObject> {
        val array = getJSONArray(key)
        return (0 until array.length()).map { array.getJSONObject(it) }
    }

    private fun JSONObject.speed(): Double? = if (isNull("metersPerSecond")) null else getDouble("metersPerSecond")

    /** Reads test/fixtures/[name]; Gradle's working directory is android/wear, so walk up to the repo root. */
    private fun fixture(name: String): JSONObject {
        var dir: File? = File(System.getProperty("user.dir")!!).absoluteFile
        while (dir != null) {
            val candidate = File(dir, "test/fixtures/$name")
            if (candidate.isFile) return JSONObject(candidate.readText())
            dir = dir.parentFile
        }
        throw AssertionError("$name not found")
    }

    @Test
    fun paceIsMinutesPerKilometreOrMile() {
        // 4 m/s: 250 s per km, 402 s per mile.
        assertEquals("4:10", WorkoutFormat.pace(4.0, imperial = false))
        assertEquals("6:42", WorkoutFormat.pace(4.0, imperial = true))
        assertEquals("1:00:00", WorkoutFormat.pace(1000.0 / 3600, imperial = false))
    }

    @Test
    fun paceIsUnknownWhileStandingStill() {
        assertEquals(null, WorkoutFormat.pace(null, imperial = false))
        assertEquals(null, WorkoutFormat.pace(0.0, imperial = false))
        assertEquals(null, WorkoutFormat.pace(0.2, imperial = false))
    }

    @Test
    fun speedIsKilometresOrMilesPerHour() {
        assertEquals("36,0", WorkoutFormat.speed(10.0, imperial = false, locale = Locale.GERMANY))
        assertEquals("22.4", WorkoutFormat.speed(10.0, imperial = true, locale = Locale.US))
        assertEquals("0.0", WorkoutFormat.speed(null, imperial = false, locale = Locale.US))
    }

    @Test
    fun imperialRegionsUseMiles() {
        assertTrue(WorkoutFormat.imperial(Locale.US))
        assertFalse(WorkoutFormat.imperial(Locale.GERMANY))
    }
}
