package com.endurain.endurain.wear

import com.endurain.endurain.watchlink.WatchActivityType
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * test/fixtures/activity_type_vectors.json: the phone (Dart) and the Apple
 * Watch (Swift) read the same values, so every side agrees on what the watch
 * can record and how Health Services records it.
 */
class ActivityTypeVectorsTest {
    @Test
    fun everyWireValueMapsAsTheOtherSidesDo() {
        val types = SharedFixtures.load("activity_type_vectors.json").objects("types")
        assertTrue(types.isNotEmpty())
        for (vector in types) {
            val apiValue = vector.optionalString("apiValue")
            val type = WatchActivityType.fromApiValue(apiValue)

            assertEquals("$apiValue", vector.optionalString("watch"), type?.apiValue)
            assertEquals(
                "$apiValue",
                vector.optionalString("healthServices"),
                type?.let { HealthServicesExerciseGateway.exerciseType(it).name },
            )
            // A value the watch does not know has no watch type to group; the phone reads it as other.
            if (type != null) assertEquals("$apiValue", vector.getString("group"), type.group.name.lowercase())
        }
    }

    @Test
    fun theTypesKeepThePhonesPickerOrder() {
        // The Dart ActivityType declaration order, which the lists follow.
        val phoneOrder =
            listOf(
                "run", "trail_run", "track_run",
                "ride", "gravel_ride", "mtb_ride", "commuting_ride", "ebike_ride", "ebike_mountain_ride",
                "walk", "hike", "snow_shoeing",
                "sailing", "rowing", "kayaking", "stand_up_paddling", "surf", "windsurf", "open_water_swimming",
                "alpine_ski", "nordic_ski", "snowboard", "ice_skate",
                "inline_skating", "other",
            )
        assertEquals(phoneOrder, WatchActivityType.entries.map { it.apiValue })
    }

    @Test
    fun theVectorsCoverEveryTypeTheWatchRecords() {
        val covered =
            SharedFixtures
                .load("activity_type_vectors.json")
                .objects("types")
                .mapNotNull { it.optionalString("watch") }
                .toSet()
        assertEquals(WatchActivityType.entries.map { it.apiValue }.toSet(), covered)
    }
}
