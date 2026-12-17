package com.endurain.endurain.activity

import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * Runs test/fixtures/track_outlier_filter_vectors.json, which the Dart
 * `ActivityTrackOutlierFilter` also runs, so the announcer counts the
 * distance the screen shows.
 */
class AnnouncementDistanceFilterTest {

    @Test
    fun sharedVectors() {
        val fixture = SharedFixtures.load("track_outlier_filter_vectors.json")
        val tolerance = fixture.getDouble("toleranceMeters")
        val cases = fixture.getJSONArray("cases")
        assertTrue(cases.length() > 0)
        for (index in 0 until cases.length()) {
            val spec = cases.getJSONObject(index)
            val name = spec.getString("name")
            val cap = spec.getDouble("maxSpeedMetersPerSecond")
            val segments = spec.getJSONArray("segments")
            val refs = mutableMapOf<AnnouncementFix, List<Int>>()
            val output = mutableListOf<MutableList<AnnouncementFix>>()
            var state = AnnouncementFilterState()
            for (s in 0 until segments.length()) {
                val events = mutableListOf<AnnouncementFilterEvent>()
                val started = AnnouncementDistanceFilter.startSegment(state, cap)
                events += started.events
                state = started.state
                val fixes = segments.getJSONArray(s)
                for (i in 0 until fixes.length()) {
                    val json = fixes.getJSONObject(i)
                    // Round-trip the state through JSON, as a restarted recorder would.
                    state = AnnouncementFilterState.fromJson(JSONObject(state.toJson().toString()))
                    val fix = AnnouncementFix(
                        latitude = json.getDouble("latitude"),
                        longitude = json.getDouble("longitude"),
                        timeMillis = json.getLong("timeMillis"),
                        elapsedSeconds = i,
                    )
                    refs[fix] = listOf(s, i)
                    val added = AnnouncementDistanceFilter.addFix(state, fix, cap)
                    events += added.events
                    state = added.state
                }
                for (event in events) {
                    when (event) {
                        AnnouncementFilterEvent.StartSegment -> output += mutableListOf<AnnouncementFix>()
                        is AnnouncementFilterEvent.Keep -> output.last() += event.fix
                    }
                }
            }

            assertEquals(
                name,
                expectedRefs(spec.getJSONArray("kept")),
                output.map { segment -> segment.map { refs.getValue(it) } },
            )
            val distance = output.sumOf { segment ->
                segment.zipWithNext().sumOf { (a, b) ->
                    GeodesicDistance.meters(a.latitude, a.longitude, b.latitude, b.longitude)
                }
            }
            assertEquals(name, spec.getDouble("keptDistanceMeters"), distance, tolerance)
        }
    }

    private fun expectedRefs(kept: JSONArray): List<List<List<Int>>> =
        (0 until kept.length()).map { s ->
            val segment = kept.getJSONArray(s)
            (0 until segment.length()).map { i ->
                val ref = segment.getJSONArray(i)
                listOf(ref.getInt(0), ref.getInt(1))
            }
        }
}
