package com.endurain.endurain.health

import com.endurain.endurain.activity.SharedFixtures
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.time.Instant
import java.time.LocalDate
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class HealthDailyDataChannelTest {
    private val store = FakeStore()
    private val channel = HealthDailyDataChannel(
        store,
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Unconfined),
        ioDispatcher = Dispatchers.Unconfined,
    )

    private fun call(method: String, arguments: Map<String, Any?>): Reply =
        Reply().also { channel.onMethodCall(MethodCall(method, arguments), it) }

    @Test
    fun contractMatchesTheSharedFixture() {
        val fixture = SharedFixtures.load("health_daily_data.json")
        val methods = fixture.getJSONObject("methods")
        val keys = fixture.getJSONObject("keys")
        val kinds = fixture.getJSONArray("kinds")

        assertEquals(fixture.getString("channel"), HealthDailyDataChannel.CHANNEL_NAME)
        assertEquals(methods.getString("stepTotals"), HealthDailyDataChannel.METHOD_STEP_TOTALS)
        assertEquals(methods.getString("heartRates"), HealthDailyDataChannel.METHOD_HEART_RATES)
        assertEquals(
            methods.getString("earliestSampleStart"),
            HealthDailyDataChannel.METHOD_EARLIEST_SAMPLE_START,
        )
        assertEquals(
            keys.keys().asSequence().map(keys::getString).toSet(),
            setOf(
                HealthDailyDataChannel.KEY_START_DAY,
                HealthDailyDataChannel.KEY_END_DAY,
                HealthDailyDataChannel.KEY_NIGHTS,
                HealthDailyDataChannel.KEY_SOURCES,
                HealthDailyDataChannel.KEY_START_MS,
                HealthDailyDataChannel.KEY_END_MS,
                HealthDailyDataChannel.KEY_AVERAGE,
                HealthDailyDataChannel.KEY_LOWEST,
                HealthDailyDataChannel.KEY_HIGHEST,
                HealthDailyDataChannel.KEY_KINDS,
            ),
        )
        assertEquals(
            (0 until kinds.length()).map(kinds::getString).toSet(),
            HealthConnectDailyDataStore.RECORD_TYPES.keys,
        )
    }

    @Test
    fun repliesTheStepsOfEachDayThatHasThem() {
        store.steps = mapOf(LocalDate.of(2026, 3, 29) to 8431L)

        val reply = call("stepTotals", mapOf("startDay" to "2026-03-28", "endDay" to "2026-03-29"))

        assertEquals(mapOf("2026-03-29" to 8431L), reply.value)
        assertEquals(LocalDate.of(2026, 3, 28) to LocalDate.of(2026, 3, 29), store.stepsAsked)
    }

    @Test
    fun repliesTheHeartRateOfEachNightInOrder() {
        store.heartRates["com.example.ring"] = HealthNightHeartRate(52, 44, 71)

        val reply = call(
            "heartRates",
            mapOf(
                "nights" to listOf(
                    mapOf("sources" to listOf("com.example.watch"), "startMs" to 0L, "endMs" to 1000L),
                    mapOf("sources" to listOf("com.example.ring"), "startMs" to 0, "endMs" to 1000),
                ),
            ),
        )

        assertEquals(
            listOf(null, mapOf("average" to 52L, "lowest" to 44L, "highest" to 71L)),
            reply.value,
        )
    }

    @Test
    fun theEarliestStartIsThatOfTheKindsTheAppMayRead() {
        store.earliest["steps"] = Instant.ofEpochMilli(5000)
        store.earliest["weight"] = Instant.ofEpochMilli(3000)
        store.denied = "sleep"

        val kinds = listOf("steps", "sleep", "weight", "water")

        assertEquals(3000L, call("earliestSampleStart", mapOf("kinds" to kinds)).value)
        val none = call("earliestSampleStart", mapOf("kinds" to listOf("sleep")))
        assertTrue(none.answered)
        assertNull(none.value)
    }

    @Test
    fun malformedArgumentsAreRefused() {
        val calls = listOf(
            "stepTotals" to mapOf("startDay" to "2026-02-31", "endDay" to "2026-03-01"),
            "stepTotals" to mapOf("startDay" to "2026-03-02", "endDay" to "2026-03-01"),
            "heartRates" to emptyMap(),
            "heartRates" to mapOf(
                "nights" to listOf(mapOf("sources" to emptyList<String>(), "startMs" to 0, "endMs" to 1)),
            ),
            "earliestSampleStart" to emptyMap(),
        )

        for ((method, arguments) in calls) {
            assertEquals(method, "INVALID_ARGUMENT", call(method, arguments).errorCode)
        }
        assertTrue(call("unknown", emptyMap()).notImplemented)
    }

    @Test
    fun aMissingHealthConnectIsNotSupported() {
        store.isAvailable = false

        assertEquals("NOT_SUPPORTED", call("earliestSampleStart", mapOf("kinds" to listOf("steps"))).errorCode)
    }

    @Test
    fun failuresCarryTheCodesOfTheHealthPlugin() {
        assertEquals("PERMISSION_DENIED", HealthDailyDataChannel.errorCode(SecurityException("no")))
        assertEquals("UNAVAILABLE", HealthDailyDataChannel.errorCode(IOException("busy")))
        assertEquals("HEALTH_ERROR", HealthDailyDataChannel.errorCode(IllegalStateException("?")))
        assertEquals(
            "RATE_LIMIT_EXCEEDED",
            HealthDailyDataChannel.errorCode(IllegalStateException(RuntimeException("API call quota exceeded"))),
        )
        store.denied = "steps"
        assertEquals(
            "PERMISSION_DENIED",
            call("stepTotals", mapOf("startDay" to "2026-03-28", "endDay" to "2026-03-29")).errorCode,
        )
    }

    private class FakeStore : HealthDailyDataStore {
        override var isAvailable = true
        var steps = emptyMap<LocalDate, Long>()
        var stepsAsked: Pair<LocalDate, LocalDate>? = null
        val heartRates = mutableMapOf<String, HealthNightHeartRate>()
        val earliest = mutableMapOf<String, Instant>()
        var denied: String? = null

        private fun check(kind: String) {
            if (kind == denied) throw SecurityException("$kind is not allowed")
        }

        override suspend fun stepTotals(start: LocalDate, end: LocalDate): Map<LocalDate, Long> {
            check("steps")
            stepsAsked = start to end
            return steps
        }

        override suspend fun heartRate(night: HealthNight) = heartRates[night.sources.single()]

        override suspend fun earliestSampleStart(kind: String): Instant? {
            check(kind)
            return earliest[kind]
        }
    }

    private class Reply : MethodChannel.Result {
        var value: Any? = null
        var errorCode: String? = null
        var notImplemented = false
        var answered = false

        override fun success(result: Any?) {
            answered = true
            value = result
        }

        override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
            answered = true
            this.errorCode = errorCode
        }

        override fun notImplemented() {
            notImplemented = true
        }
    }
}
