package com.endurain.endurain

import com.endurain.endurain.activity.SharedFixtures
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class DeviceMeasurementSystemChannelTest {
    @Test
    fun mapsRegionsToTheirMeasurementSystemBeforeAndroid9() {
        val forCountry = DeviceMeasurementSystemChannel::measurementSystemForCountry
        assertEquals("imperial", forCountry("US"))
        assertEquals("imperial", forCountry("lr"))
        assertEquals("imperial", forCountry("MM"))
        assertEquals("imperial", forCountry("GB"))
        assertEquals("metric", forCountry("PT"))
        assertEquals("metric", forCountry("DE"))
        assertEquals(null, forCountry(""))
    }

    /** The regions Dart falls back to (test/fixtures/imperial_regions.json). */
    @Test
    fun theImperialRegionsBeforeAndroid9MatchTheSharedFixture() {
        val regions = SharedFixtures.load("imperial_regions.json").getJSONArray("regions")
        val fixture = (0 until regions.length()).map { regions.getString(it) }.toSet()
        val imperial = ('A'..'Z').flatMap { a -> ('A'..'Z').map { b -> "$a$b" } }
            .filter { DeviceMeasurementSystemChannel.measurementSystemForCountry(it) == "imperial" }
            .toSet()

        assertEquals(fixture, imperial)
    }

    @Test
    fun returnsResolvedMeasurementSystem() {
        val result = CapturingResult()
        val channel = DeviceMeasurementSystemChannel { "imperial" }

        channel.onMethodCall(MethodCall("getMeasurementSystem", null), result)

        assertEquals("imperial", result.value)
    }

    @Test
    fun returnsNullWhenResolutionFails() {
        val result = CapturingResult()
        val channel = DeviceMeasurementSystemChannel {
            throw IllegalStateException("Unavailable")
        }

        channel.onMethodCall(MethodCall("getMeasurementSystem", null), result)

        assertTrue(result.succeeded)
        assertEquals(null, result.value)
    }

    @Test
    fun rejectsUnknownMethods() {
        val result = CapturingResult()
        val channel = DeviceMeasurementSystemChannel { "metric" }

        channel.onMethodCall(MethodCall("unknown", null), result)

        assertTrue(result.notImplemented)
    }

    private class CapturingResult : MethodChannel.Result {
        var value: Any? = null
        var succeeded = false
        var notImplemented = false

        override fun success(result: Any?) {
            value = result
            succeeded = true
        }

        override fun error(code: String, message: String?, details: Any?) {
            throw AssertionError("Unexpected error: $code $message $details")
        }

        override fun notImplemented() {
            notImplemented = true
        }
    }
}