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
        }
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
