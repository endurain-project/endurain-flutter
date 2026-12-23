package com.endurain.endurain.activity

import android.app.Application
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import java.lang.reflect.Modifier
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/**
 * Checks the recorder channel constants against
 * test/fixtures/recorder_channel_contract.json, which the Dart and Swift tests
 * also read, so the three sides of the channel cannot drift. The constants are
 * collected by name prefix, so a new one fails here until the contract lists
 * it. Robolectric provides the main looper the coordinator binds to when its
 * class loads.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class RecorderChannelContractTest {
    private val contract = SharedFixtures.load("recorder_channel_contract.json")

    @Test
    fun payloadVersionAndChannelNamesMatchTheContract() {
        assertEquals(contract.getInt("payloadVersion"), ActivityRecorderChannel.PAYLOAD_VERSION)
        assertEquals(contract.getString("methodChannel"), ActivityRecorderChannel.METHOD_CHANNEL)
        assertEquals(contract.getString("eventChannel"), ActivityRecorderChannel.EVENT_CHANNEL)
    }

    @Test
    fun methodNamesMatchTheContract() {
        assertEquals(
            androidEntries("methods"),
            constants(ActivityRecorderChannel::class.java, "METHOD_") -
                setOf(ActivityRecorderChannel.METHOD_CHANNEL),
        )
    }

    @Test
    fun eventTypesMatchTheContract() {
        assertEquals(
            androidEntries("eventTypes"),
            constants(ActivityRecorderCoordinator::class.java, "TYPE_"),
        )
    }

    @Test
    fun failureReasonsMatchTheContract() {
        assertEquals(
            androidEntries("failureReasons"),
            constants(ActivityRecorderCoordinator::class.java, "REASON_"),
        )
    }

    @Test
    fun errorCodesMatchTheContract() {
        assertEquals(
            androidEntries("errorCodes"),
            constants(ActivityRecorderChannel::class.java, "ERROR_"),
        )
    }

    @Test
    fun theSensorReadingEventMatchesTheContract() {
        val expected = contract.getJSONObject("sensorReadingEvent")
        val sample = expected.getJSONObject("sample")
        val events = mutableListOf<Any?>()
        ActivityRecorderCoordinator.attach(object : EventChannel.EventSink {
            override fun success(event: Any?) {
                events.add(event)
            }
            override fun error(code: String, message: String?, details: Any?) = Unit
            override fun endOfStream() = Unit
        })
        try {
            ActivityRecorderCoordinator.emitSensorReading(
                RecordedSensorSampleData(sample.getString("kind"), sample.getString("t"), sample.getInt("value")),
                expected.getString("localSessionId"),
            )
            shadowOf(Looper.getMainLooper()).idle()

            assertEquals(listOf(asMap(expected)), events)
        } finally {
            ActivityRecorderCoordinator.detachAll()
        }
    }

    /** [json] as the maps and values the event channel carries. */
    private fun asMap(json: JSONObject): Map<String, Any> =
        json.keys().asSequence().associateWith { key ->
            val value = json.get(key)
            if (value is JSONObject) asMap(value) else value
        }

    /** The shared and Android-only entries of [key]. */
    private fun androidEntries(key: String): Set<String> {
        val lists: JSONObject = contract.getJSONObject(key)
        return listOf("shared", "androidOnly").flatMapTo(mutableSetOf()) { platform ->
            val list = lists.getJSONArray(platform)
            (0 until list.length()).map { list.getString(it) }
        }
    }

    /** The values of the static String constants of [type] named [prefix]`*`. */
    private fun constants(type: Class<*>, prefix: String): Set<String> =
        type.declaredFields
            .filter {
                Modifier.isStatic(it.modifiers) && it.type == String::class.java &&
                    it.name.startsWith(prefix)
            }
            .mapTo(mutableSetOf()) {
                it.isAccessible = true
                it.get(null) as String
            }
}
