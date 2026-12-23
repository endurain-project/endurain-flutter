package com.endurain.endurain.activity

import android.app.Application
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothManager
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import java.util.Date
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/** The readings [RecorderSensors] reports to Flutter as the sensors notify them. */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], application = Application::class)
class RecorderSensorsTest {
    private val application = RuntimeEnvironment.getApplication()
    private val adapter = application.getSystemService(BluetoothManager::class.java).adapter
    private val events = mutableListOf<Map<*, *>>()
    private lateinit var store: ActiveActivityStore
    private lateinit var sensors: RecorderSensors

    @Before
    fun setUp() {
        shadowOf(adapter).setEnabled(true)
        // Readings are reported on the test thread (see RecorderWorker).
        RecorderWorker.looperOverride = Looper.getMainLooper()
        store = ActiveActivityStore.of(application)
        store.clear()
        store.saveSession(session)
        ActivityRecorderCoordinator.attach(object : EventChannel.EventSink {
            override fun success(event: Any?) {
                events.add(event as Map<*, *>)
            }
            override fun error(code: String, message: String?, details: Any?) = Unit
            override fun endOfStream() = Unit
        })
        sensors = RecorderSensors(application, store, RecorderWorker.create())
        sensors.start(session)
    }

    @After
    fun tearDown() {
        sensors.stop()
        ActivityRecorderCoordinator.detachAll()
        RecorderWorker.looperOverride = null
        store.clear()
    }

    private fun notify(address: String, characteristic: Int, vararg value: Int) {
        val gatt: BluetoothGatt = shadowOf(adapter.getRemoteDevice(address)).bluetoothGatts.last()
        shadowOf(gatt).gattCallback.onCharacteristicChanged(
            gatt,
            BluetoothGattCharacteristic(bluetoothUuid(characteristic), 0, 0),
            ByteArray(value.size) { value[it].toByte() },
        )
        shadowOf(Looper.getMainLooper()).idle()
    }

    private fun samples(): List<Pair<Any?, Any?>> =
        events.map { it["sample"] as Map<*, *> }.map { it["kind"] to it["value"] }

    @Test
    fun everySensorsReadingsAreReportedAsTheyArrive() {
        notify(HEART_RATE, 0x2a37, 0x00, 142)
        notify(HEART_RATE, 0x2a37, 0x00, 142)
        notify(POWER, 0x2a63, 0x00, 0x00, 0xF0, 0x00)
        // Running cadence: flags, speed (UINT16), then steps per minute.
        notify(CADENCE, 0x2a53, 0x00, 0x00, 0x00, 88)

        assertEquals(
            listOf("heartRate" to 142, "heartRate" to 142, "power" to 240, "cadence" to 88),
            samples(),
        )
        val event = events.first()
        assertEquals("sensorReading", event["type"])
        assertEquals("sensor_session", event["localSessionId"])
        assertEquals(ActivityRecorderChannel.PAYLOAD_VERSION, event["version"])
        val sample = event["sample"] as Map<*, *>
        assertEquals(1, sample["schemaVersion"])
        assertNotNull(IsoTime.toEpochMillis(sample["t"] as String))
    }

    @Test
    fun aPausedRecordingReportsNoReading() {
        store.saveSession(session.copy(status = ActiveActivitySessionData.STATUS_PAUSED))

        notify(HEART_RATE, 0x2a37, 0x00, 142)

        assertTrue(events.isEmpty())
    }

    @Test
    fun aLinkOfAnEarlierRecordingReportsNoReading() {
        store.saveSession(session.copy(localSessionId = "next_session"))

        notify(HEART_RATE, 0x2a37, 0x00, 142)

        assertTrue(events.isEmpty())
    }

    private companion object {
        const val HEART_RATE = "00:11:22:33:44:55"
        const val POWER = "66:77:88:99:AA:BB"
        const val CADENCE = "CC:DD:EE:FF:00:11"

        val session = ActiveActivitySessionData(
            localSessionId = "sensor_session",
            activityType = "ride",
            status = ActiveActivitySessionData.STATUS_RECORDING,
            startedAt = IsoTime.format(Date()),
            heartRateDeviceId = HEART_RATE,
            powerDeviceId = POWER,
            cadenceDeviceId = CADENCE,
        )
    }
}
