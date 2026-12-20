package com.endurain.endurain.wear

import com.endurain.endurain.watchlink.WatchFavoriteActivityTypes
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** Runs test/fixtures/favorite_activity_type_vectors.json, which the Dart and Apple Watch tests run too. */
class FavoriteActivityTypesTest {
    private val fixture = SharedFixtures.load("favorite_activity_type_vectors.json")

    @Test
    fun theDefaultsAreTheSharedOnes() {
        val defaults = fixture.getJSONArray("defaults")
        assertEquals(
            (0 until defaults.length()).map { defaults.getString(it) },
            WatchFavoriteActivityTypes.DEFAULTS.map { it.apiValue },
        )
    }

    @Test
    fun thePayloadResolvesToFourTypesAsOnTheOtherSides() {
        val cases = fixture.objects("cases")
        assertTrue(cases.isNotEmpty())
        for (case in cases) {
            val expect = case.getJSONArray("expect")
            assertEquals(
                case.getString("name"),
                (0 until expect.length()).map { expect.getString(it) },
                WatchFavoriteActivityTypes.resolve(case.optionalString("payload")).map { it.apiValue },
            )
        }
    }
}
