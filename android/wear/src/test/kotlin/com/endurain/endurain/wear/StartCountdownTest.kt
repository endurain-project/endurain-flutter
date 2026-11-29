package com.endurain.endurain.wear

import org.junit.Assert.assertEquals
import org.junit.Test

class StartCountdownTest {
    @Test
    fun nextCyclesThroughTheOptionsAndWraps() {
        assertEquals(3, StartCountdown.next(0))
        assertEquals(5, StartCountdown.next(3))
        assertEquals(10, StartCountdown.next(5))
        assertEquals(0, StartCountdown.next(10))
    }

    @Test
    fun nextRestartsFromAnUnknownValue() {
        assertEquals(0, StartCountdown.next(7))
    }

    @Test
    fun sanitizeKeepsValidChoicesAndTurnsOthersOff() {
        assertEquals(5, StartCountdown.sanitize(5))
        assertEquals(0, StartCountdown.sanitize(42))
        assertEquals(0, StartCountdown.sanitize(-1))
    }

    @Test
    fun remainingSecondsRoundsUpUntilTheEnd() {
        assertEquals(3, StartCountdown.remainingSeconds(endsAtMillis = 10_000, nowMillis = 7_000))
        assertEquals(3, StartCountdown.remainingSeconds(endsAtMillis = 10_000, nowMillis = 7_001))
        assertEquals(1, StartCountdown.remainingSeconds(endsAtMillis = 10_000, nowMillis = 9_999))
        assertEquals(0, StartCountdown.remainingSeconds(endsAtMillis = 10_000, nowMillis = 10_000))
        assertEquals(0, StartCountdown.remainingSeconds(endsAtMillis = 10_000, nowMillis = 12_000))
    }
}

/**
 * test/fixtures/start_countdown_vectors.json: the Apple Watch (Swift) reads
 * all of it and the phone (Dart) the rounding and the cues.
 */
class StartCountdownVectorsTest {
    private val vectors = SharedFixtures.load("start_countdown_vectors.json")

    @Test
    fun offersTheSharedChoicesAndCues() {
        val options = vectors.getJSONArray("options")
        assertEquals((0 until options.length()).map { options.getInt(it) }, StartCountdown.OPTIONS)
        assertEquals(vectors.getInt("cueSeconds"), StartCountdown.CUE_SECONDS)
    }

    @Test
    fun sanitizesAsTheSharedVectorsSay() {
        for (vector in vectors.objects("sanitize")) {
            assertEquals("${vector.getInt("stored")}", vector.getInt("expected"), StartCountdown.sanitize(vector.getInt("stored")))
        }
    }

    @Test
    fun roundsTheSecondsLeftAsTheSharedVectorsSay() {
        val end = 100_000L
        for (vector in vectors.objects("remainingSeconds")) {
            assertEquals(
                vector.getString("name"),
                vector.getInt("expected"),
                StartCountdown.remainingSeconds(endsAtMillis = end, nowMillis = end - vector.getLong("millisLeft")),
            )
        }
    }
}
