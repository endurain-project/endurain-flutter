package com.endurain.endurain.activity

import android.app.Application
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.content.Context
import android.content.Intent
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import java.time.Duration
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

/**
 * The readings [RecorderSensors] reports to Flutter as the sensors notify them,
 * and its links while Bluetooth is turned off and on.
 */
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

    private fun links(address: String): List<BluetoothGatt> =
        shadowOf(adapter.getRemoteDevice(address)).bluetoothGatts

    private fun openLinks(address: String) = links(address).filterNot { shadowOf(it).isClosed }

    /** Turns Bluetooth on or off, as Android announces it. */
    private fun setBluetooth(on: Boolean) {
        shadowOf(adapter).setEnabled(on)
        application.sendBroadcast(
            Intent(BluetoothAdapter.ACTION_STATE_CHANGED).putExtra(
                BluetoothAdapter.EXTRA_STATE,
                if (on) BluetoothAdapter.STATE_ON else BluetoothAdapter.STATE_OFF,
            ),
        )
        shadowOf(Looper.getMainLooper()).idle()
    }

    private fun drop(address: String, status: Int) {
        val gatt = links(address).last()
        shadowOf(gatt).gattCallback.onConnectionStateChange(gatt, status, BluetoothProfile.STATE_DISCONNECTED)
    }

    private fun bluetoothReceivers() =
        shadowOf(application).registeredReceivers.filter {
            it.intentFilter.hasAction(BluetoothAdapter.ACTION_STATE_CHANGED)
        }

    @Test
    fun everySensorIsConnectedAgainWhenBluetoothComesBack() {
        val before = SENSORS.associateWith { links(it).size }

        setBluetooth(on = false)
        SENSORS.forEach { assertTrue("$it has a link", openLinks(it).isEmpty()) }
        setBluetooth(on = true)

        SENSORS.forEach {
            assertEquals("links of $it", before.getValue(it) + 1, links(it).size)
            assertEquals("open links of $it", 1, openLinks(it).size)
        }
        notify(HEART_RATE, 0x2a37, 0x00, 142)
        assertEquals(listOf("heartRate" to 142), samples())
    }

    @Test
    fun aLinkThatFailsAsBluetoothGoesOffIsConnectedAgainOnce() {
        val before = links(HEART_RATE).size
        // The failure can arrive before the state change does.
        shadowOf(adapter).setEnabled(false)
        drop(HEART_RATE, STATUS_GATT_ERROR)
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofSeconds(2))
        setBluetooth(on = false)

        setBluetooth(on = true)
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMinutes(2))

        assertEquals(before + 1, links(HEART_RATE).size)
        assertEquals(1, openLinks(HEART_RATE).size)
    }

    @Test
    fun aSensorIsConnectedWhenBluetoothWasOffAtTheStart() {
        sensors.stop()
        setBluetooth(on = false)
        sensors.start(session)
        assertTrue(openLinks(HEART_RATE).isEmpty())

        setBluetooth(on = true)

        SENSORS.forEach { assertEquals("open links of $it", 1, openLinks(it).size) }
    }

    @Test
    fun bluetoothIsNotFollowedOnceTheRecordingEnds() {
        val receiver = bluetoothReceivers().single()
        // Bluetooth is not the system's user id, so it only reaches an exported one.
        assertEquals(Context.RECEIVER_EXPORTED, receiver.flags and Context.RECEIVER_EXPORTED)

        sensors.stop()

        assertTrue(bluetoothReceivers().isEmpty())
        setBluetooth(on = false)
        setBluetooth(on = true)
        SENSORS.forEach { assertTrue("$it has a link", openLinks(it).isEmpty()) }
    }

    @Test
    fun bluetoothIsNotFollowedWithoutASensor() {
        sensors.start(session.copy(heartRateDeviceId = null, powerDeviceId = "", cadenceDeviceId = null))

        assertTrue(bluetoothReceivers().isEmpty())
    }

    @Test
    fun aFailedLinkIsRebuiltOnTheRecorderThread() {
        sensors.stop()
        RecorderWorker.looperOverride = null
        val worker = RecorderWorker.create()
        sensors = RecorderSensors(application, store, worker)
        worker.run { sensors.start(session) }
        shadowOf(worker.looper).idle()
        val before = links(HEART_RATE).size

        drop(HEART_RATE, STATUS_GATT_ERROR)
        // The main thread stays idle: the recorder's own thread stops the links.
        shadowOf(worker.looper).idleFor(Duration.ofSeconds(2))

        assertEquals(before + 1, links(HEART_RATE).size)
        worker.run { sensors.stop() }
        shadowOf(worker.looper).idle()
        worker.quitWhenIdle()
    }

    private companion object {
        const val HEART_RATE = "00:11:22:33:44:55"
        const val POWER = "66:77:88:99:AA:BB"
        const val CADENCE = "CC:DD:EE:FF:00:11"
        val SENSORS = listOf(HEART_RATE, POWER, CADENCE)
        const val STATUS_GATT_ERROR = 133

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
