package com.endurain.endurain.activity

import android.app.Application
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.content.Context
import java.util.UUID
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/** The link life cycle of [BleNotifyClient]: which GATT objects it closes and when. */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], application = Application::class)
class BleNotifyClientTest {
    private val context: Context = RuntimeEnvironment.getApplication()
    private val adapter = context.getSystemService(BluetoothManager::class.java).adapter
    private val reconnects = mutableListOf<Runnable>()
    private val client =
        TestClient(context) { _, task ->
            reconnects += task
            val cancel: () -> Unit = { reconnects.remove(task) }
            cancel
        }

    @Before
    fun enableBluetooth() {
        shadowOf(adapter).setEnabled(true)
    }

    private fun gatts(address: String): List<BluetoothGatt> =
        shadowOf(adapter.getRemoteDevice(address)).bluetoothGatts

    private fun BluetoothGatt.isClosed() = shadowOf(this).isClosed

    private fun BluetoothGatt.fail() =
        shadowOf(this).gattCallback.onConnectionStateChange(this, STATUS_GATT_ERROR, BluetoothProfile.STATE_DISCONNECTED)

    private fun BluetoothGatt.reportServices() =
        shadowOf(this).gattCallback.onServicesDiscovered(this, BluetoothGatt.GATT_SUCCESS)

    @Test
    fun aFailedLinkIsClosedAndRebuilt() {
        client.start(SENSOR_A)
        val first = gatts(SENSOR_A).single()

        first.fail()

        assertTrue(first.isClosed())
        assertEquals(1, reconnects.size)
        reconnects.removeAt(0).run()
        assertFalse(gatts(SENSOR_A).last().isClosed())
        assertEquals(2, gatts(SENSOR_A).size)
    }

    @Test
    fun aLateFailureOfAReplacedLinkLeavesTheNewOneOpen() {
        client.start(SENSOR_A)
        val old = gatts(SENSOR_A).single()
        client.start(SENSOR_B)
        val current = gatts(SENSOR_B).single()

        old.fail()

        assertTrue(old.isClosed())
        assertFalse(current.isClosed())
        assertTrue(reconnects.isEmpty())
    }

    @Test
    fun aSensorWithoutTheCharacteristicIsReleasedForGood() {
        client.start(SENSOR_A)
        val link = gatts(SENSOR_A).single()

        link.reportServices()

        assertTrue(link.isClosed())
        assertTrue(reconnects.isEmpty())
    }

    @Test
    fun aSensorThatCannotNotifyIsReleasedForGood() {
        client.characteristic = BluetoothGattCharacteristic(bluetoothUuid(0x2A37), 0, 0)
        client.start(SENSOR_A)
        val link = gatts(SENSOR_A).single()

        link.reportServices()

        assertTrue(link.isClosed())
        assertTrue(reconnects.isEmpty())
    }

    @Test
    fun stopClosesTheLinkAndDropsAPendingReconnect() {
        client.start(SENSOR_A)
        gatts(SENSOR_A).single().fail()
        client.start(SENSOR_A)
        val current = gatts(SENSOR_A).last()

        client.stop()

        assertTrue(current.isClosed())
        assertTrue(reconnects.isEmpty())
    }

    private class TestClient(context: Context, scheduler: ReconnectScheduler) :
        BleNotifyClient(context, "BleNotifyClientTest", scheduler) {
        /** The characteristic the sensor offers, if any. */
        var characteristic: BluetoothGattCharacteristic? = null

        override fun selectCharacteristic(gatt: BluetoothGatt): BluetoothGattCharacteristic? = characteristic

        override fun onValue(uuid: UUID, value: ByteArray) = Unit

        override fun onLinkLost() = Unit
    }

    private companion object {
        const val SENSOR_A = "00:11:22:33:44:55"
        const val SENSOR_B = "66:77:88:99:AA:BB"
        const val STATUS_GATT_ERROR = 133
    }
}
