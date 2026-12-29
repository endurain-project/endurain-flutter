package com.endurain.endurain.activity

import android.bluetooth.BluetoothAdapter
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import androidx.core.content.ContextCompat
import java.util.Date

/**
 * The paired external sensors (heart rate, power, cadence) recorded in the
 * active session, so their latest readings can be stamped onto points inside
 * the same foreground service that owns GPS. Each reading also goes to Flutter
 * as it arrives, so the live values keep up while no point is stored (e.g.
 * while standing still). Started and stopped from the recorder thread, which
 * also tells the clients when Bluetooth is turned off or on; the readings
 * themselves are `@Volatile` in the clients.
 */
internal class RecorderSensors(
    private val context: Context,
    private val store: ActiveActivityStore,
    private val worker: RecorderWorker,
) {
    private var heartRateClient: HeartRateGattClient? = null
    private var powerClient: CyclingPowerGattClient? = null
    private var cadenceClient: CadenceGattClient? = null

    private val clients: List<BleNotifyClient>
        get() = listOfNotNull(heartRateClient, powerClient, cadenceClient)

    private val bluetoothReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.getIntExtra(BluetoothAdapter.EXTRA_STATE, BluetoothAdapter.ERROR)) {
                BluetoothAdapter.STATE_TURNING_OFF,
                BluetoothAdapter.STATE_OFF,
                -> clients.forEach { it.onBluetoothOff() }
                BluetoothAdapter.STATE_ON -> clients.forEach { it.onBluetoothOn() }
            }
        }
    }
    private var isFollowingBluetooth = false

    val heartRateBpm: Int?
        get() = heartRateClient?.latestBpm

    val powerWatts: Int?
        get() = powerClient?.latestWatts

    val cadenceRpm: Int?
        get() = cadenceClient?.latestRpm

    /** (Re)connects to the sensors bound in [session], if any. */
    fun start(session: ActiveActivitySessionData?) {
        stop()
        if (session == null || !session.hasAnySensorBinding()) return
        // Before connecting, so no change falls between the two.
        followBluetooth()
        fun reporter(kind: String): (Int) -> Unit = { report(session.localSessionId, kind, it) }
        session.heartRateDeviceId?.takeIf { it.isNotEmpty() }?.let { deviceId ->
            heartRateClient = HeartRateGattClient(context, worker.looper, reporter(RecordedSensorSampleData.KIND_HEART_RATE))
                .also { it.start(deviceId) }
        }
        session.powerDeviceId?.takeIf { it.isNotEmpty() }?.let { deviceId ->
            powerClient = CyclingPowerGattClient(context, worker.looper, reporter(RecordedSensorSampleData.KIND_POWER))
                .also { it.start(deviceId) }
        }
        session.cadenceDeviceId?.takeIf { it.isNotEmpty() }?.let { deviceId ->
            cadenceClient = CadenceGattClient(context, worker.looper, reporter(RecordedSensorSampleData.KIND_CADENCE))
                .also { it.start(deviceId) }
        }
    }

    private fun followBluetooth() {
        // Exported, because Bluetooth runs under its own user id and would not
        // reach the receiver otherwise; only the system may send this action.
        ContextCompat.registerReceiver(
            context,
            bluetoothReceiver,
            IntentFilter(BluetoothAdapter.ACTION_STATE_CHANGED),
            null,
            worker.handler,
            ContextCompat.RECEIVER_EXPORTED,
        )
        isFollowingBluetooth = true
    }

    /**
     * Reports a reading of [kind] for the recording [localSessionId], unless it
     * is paused (the links stay up then) or no longer the stored one (a late
     * callback of its links). The clients call this on a GATT binder thread.
     */
    private fun report(localSessionId: String, kind: String, value: Int) {
        val sample = RecordedSensorSampleData(kind, IsoTime.format(Date()), value)
        worker.run {
            val session = store.loadSession()
            if (session?.localSessionId == localSessionId &&
                session.status == ActiveActivitySessionData.STATUS_RECORDING
            ) {
                ActivityRecorderCoordinator.emitSensorReading(sample, localSessionId)
            }
        }
    }

    fun stop() {
        if (isFollowingBluetooth) {
            context.unregisterReceiver(bluetoothReceiver)
            isFollowingBluetooth = false
        }
        clients.forEach { it.stop() }
        heartRateClient = null
        powerClient = null
        cadenceClient = null
    }
}
