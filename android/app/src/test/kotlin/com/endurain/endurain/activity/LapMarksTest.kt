package com.endurain.endurain.activity

import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * Runs test/fixtures/lap_mark_vectors.json, which the Dart and Swift tests
 * also read: [LapMarks.mark] on an active session and reading a session's
 * `laps` through [ActiveActivitySessionData.fromJson].
 */
class LapMarksTest {
    private val vectors = SharedFixtures.load("lap_mark_vectors.json")

    private fun JSONArray.objects(): List<JSONObject> =
        (0 until length()).map { getJSONObject(it) }

    /** The fixture's session with the keys [ActiveActivitySessionData.fromJson] requires. */
    private fun sessionFrom(spec: JSONObject): ActiveActivitySessionData {
        val json = JSONObject(spec.toString())
        json.put("localSessionId", "vector")
        if (!json.has("startedAt")) {
            json.put("startedAt", "2026-03-01T10:00:00.000Z")
        }
        return ActiveActivitySessionData.fromJson(json)!!
    }

    private fun marksFrom(array: JSONArray): List<LapMarkData> =
        array.objects().map {
            LapMarkData(
                it.getString("at"),
                it.getInt("elapsedSeconds"),
                if (it.has("distanceMeters")) it.getDouble("distanceMeters") else null,
            )
        }

    @Test
    fun markVectors() {
        val cases = vectors.getJSONArray("markCases").objects()
        assertTrue(cases.isNotEmpty())
        for (spec in cases) {
            val name = spec.getString("name")
            val session = sessionFrom(spec.getJSONObject("session"))

            val marked = LapMarks.mark(session, spec.getLong("nowMillis"))

            if (spec.isNull("expect")) {
                assertNull(name, marked)
                continue
            }
            assertNotNull(name, marked)
            assertEquals(name, marksFrom(spec.getJSONArray("expect")), marked!!.laps)
            assertEquals(name, session.copy(laps = marked.laps), marked)
        }
    }

    @Test
    fun parseVectors() {
        val cases = vectors.getJSONArray("parseCases").objects()
        assertTrue(cases.isNotEmpty())
        for (spec in cases) {
            val session = sessionFrom(spec.getJSONObject("session"))

            assertEquals(spec.getString("name"), marksFrom(spec.getJSONArray("expect")), session.laps)
        }
    }

    @Test
    fun marksRoundTripThroughTheStoredJsonAndTheChannelMap() {
        val laps = listOf(
            LapMarkData("2026-03-01T10:02:05.000Z", 125),
            LapMarkData("2026-03-01T10:05:00.000Z", 300),
        )
        val session = ActiveActivitySessionData(
            localSessionId = "activity_1",
            activityType = "run",
            status = ActiveActivitySessionData.STATUS_RECORDING,
            startedAt = "2026-03-01T10:00:00.000Z",
            laps = laps,
        )

        assertEquals(session, ActiveActivitySessionData.fromJson(JSONObject(session.toJson().toString())))
        assertEquals(
            listOf(
                mapOf("at" to "2026-03-01T10:02:05.000Z", "elapsedSeconds" to 125),
                mapOf("at" to "2026-03-01T10:05:00.000Z", "elapsedSeconds" to 300),
            ),
            session.toMap()["laps"],
        )
    }

    @Test
    fun aMarkWritesItsDistanceOnlyWhenItHasOne() {
        val withDistance = LapMarkData("2026-03-01T10:02:05.000Z", 125, 410.5)
        val without = LapMarkData("2026-03-01T10:05:00.000Z", 300)

        assertEquals(410.5, withDistance.toJson().getDouble("distanceMeters"), 0.0)
        assertEquals(410.5, withDistance.toMap()["distanceMeters"])
        assertFalse(without.toJson().has("distanceMeters"))
        assertFalse(without.toMap().containsKey("distanceMeters"))
    }

    @Test
    fun theRuleCarriesTheDistanceAndKeepsThePhoneRule() {
        val first = LapMarkRule.next(null, 0L, 125_000L, 125, 410.5)

        assertEquals(125, first!!.elapsedSeconds)
        assertEquals(410.5, first.distanceMeters)
        assertNull(LapMarkRule.next(first, 0L, 125_900L, 126))
        assertNull(LapMarkRule.next(first, 0L, 130_000L, 125))
        assertNull(LapMarkRule.next(null, 0L, 900L, 5))
        // Without a time to measure the interval from, the press is ignored.
        assertNull(LapMarkRule.next(null, null, 100L, 5))
        assertNull(LapMarkRule.next(LapMarkData("broken", 10), 0L, 125_000L, 60))
    }

    @Test
    fun aSessionWithoutLapsStillWritesAnEmptyList() {
        val session = ActiveActivitySessionData(
            localSessionId = "activity_1",
            activityType = "run",
            status = ActiveActivitySessionData.STATUS_RECORDING,
            startedAt = "2026-03-01T10:00:00.000Z",
        )

        assertEquals(0, session.toJson().getJSONArray("laps").length())
        assertEquals(emptyList<Any>(), session.toMap()["laps"])
    }
}
