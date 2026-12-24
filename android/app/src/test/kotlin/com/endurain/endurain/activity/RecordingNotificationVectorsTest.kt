package com.endurain.endurain.activity

import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.Date

/**
 * Runs test/fixtures/recording_notification_vectors.json and
 * test/fixtures/pace_speed_vectors.json, which the Dart recording screen's
 * code also runs, so the notification shows the same numbers without Flutter.
 */
class RecordingNotificationVectorsTest {
    private val vectors = SharedFixtures.load("recording_notification_vectors.json")

    private fun JSONArray.objects(): List<JSONObject> = (0 until length()).map(::getJSONObject)

    private fun format(
        imperial: Boolean,
        showsPace: Boolean = true,
        decimalSeparator: String = ".",
        groupingSeparator: String = ",",
    ) = RecordingMetricsFormat(
        maxSpeedMetersPerSecond = 12.0,
        showsPace = showsPace,
        useImperialUnits = imperial,
        decimalSeparator = decimalSeparator,
        groupingSeparator = groupingSeparator,
        shortDistanceTemplate = if (imperial) "{value} ft" else "{value} m",
        longDistanceTemplate = if (imperial) "{value} mi" else "{value} km",
        speedTemplate = "{value}",
    )

    @Test
    fun trackVectors() {
        val tolerance = vectors.getDouble("tolerance")
        val cases = vectors.getJSONArray("track").objects()
        assertTrue(cases.isNotEmpty())
        for (case in cases) {
            val meter = RecordingTrackMeter(case.getDouble("maxSpeedMetersPerSecond"))
            case.getJSONArray("fixes").objects().forEachIndexed { index, fix ->
                val name = "${case.getString("name")}, fix $index"
                meter.add(
                    RecordedActivityPointData(
                        timestamp = IsoTime.format(Date(fix.getLong("timeMillis"))),
                        latitude = fix.getDouble("latitude"),
                        longitude = fix.getDouble("longitude"),
                        segmentIndex = fix.getInt("segmentIndex"),
                    ),
                )

                assertEquals(name, fix.getDouble("distanceMeters"), meter.distanceMeters, tolerance)
                assertNotNull(name, meter.speedMetersPerSecond)
                assertEquals(name, fix.getDouble("speedMetersPerSecond"), meter.speedMetersPerSecond!!, tolerance)
            }
        }
    }

    @Test
    fun distanceVectors() {
        val cases = vectors.getJSONArray("distance").objects()
        assertTrue(cases.isNotEmpty())
        for (case in cases) {
            val format = format(
                imperial = case.getBoolean("useImperialUnits"),
                decimalSeparator = case.getString("decimalSeparator"),
                groupingSeparator = case.getString("groupingSeparator"),
            )

            assertEquals(case.getString("name"), case.getString("expected"), format.distance(case.getDouble("meters")))
        }
    }

    @Test
    fun paceAndSpeedVectors() {
        val shared = SharedFixtures.load("pace_speed_vectors.json")
        for (key in listOf("pace", "speed")) {
            val cases = shared.getJSONArray(key).objects()
            assertTrue(cases.isNotEmpty())
            for (case in cases) {
                val format = format(imperial = case.getBoolean("imperial"), showsPace = key == "pace")
                val speed = if (case.isNull("metersPerSecond")) null else case.getDouble("metersPerSecond")
                val expected = if (case.isNull("expected")) "-" else case.getString("expected")

                assertEquals("$key: ${case.getString("name")}", expected, format.paceOrSpeed(speed))
            }
        }
    }
}
