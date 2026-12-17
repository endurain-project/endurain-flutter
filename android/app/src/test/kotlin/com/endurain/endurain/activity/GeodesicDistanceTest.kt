package com.endurain.endurain.activity

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** Runs test/fixtures/geodesic_distance_vectors.json, which the Dart track distance also runs. */
class GeodesicDistanceTest {
    @Test
    fun sharedVectors() {
        val fixture = SharedFixtures.load("geodesic_distance_vectors.json")
        val tolerance = fixture.getDouble("toleranceMeters")
        val cases = fixture.getJSONArray("cases")
        assertTrue(cases.length() > 0)
        for (index in 0 until cases.length()) {
            val spec = cases.getJSONObject(index)
            val from = spec.getJSONObject("from")
            val to = spec.getJSONObject("to")
            assertEquals(
                spec.getString("name"),
                spec.getDouble("meters"),
                GeodesicDistance.meters(
                    from.getDouble("latitude"),
                    from.getDouble("longitude"),
                    to.getDouble("latitude"),
                    to.getDouble("longitude"),
                ),
                tolerance,
            )
        }
    }
}
