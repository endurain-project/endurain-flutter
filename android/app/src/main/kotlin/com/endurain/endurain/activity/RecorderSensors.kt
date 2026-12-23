package com.endurain.endurain.activity

import android.content.Context
import java.util.Date

/**
 * The paired external sensors (heart rate, power, cadence) recorded in the
 * active session, so their latest readings can be stamped onto points inside
 * the same foreground service that owns GPS. Each reading also goes to Flutter
 * as it arrives, so the live values keep up while no point is stored (e.g.
 * while standing still). Started and stopped from the recorder thread; the
 * readings themselves are `@Volatile` in the clients.
 */
internal class RecorderSensors(
    private val context: Context,
    private val store: ActiveActivityStore,
    private val worker: RecorderWorker,
) {
    private var heartRateClient: HeartRateGattClient? = null
    private var powerClient: CyclingPowerGattClient? = null
    private var cadenceClient: CadenceGattClient? = null

    val heartRateBpm: Int?
        get() = heartRateClient?.latestBpm

    val powerWatts: Int?
        get() = powerClient?.latestWatts

    val cadenceRpm: Int?
        get() = cadenceClient?.latestRpm

    /** (Re)connects to the sensors bound in [session], if any. */
    fun start(session: ActiveActivitySessionData?) {
        stop()
        if (session == null) return
        fun reporter(kind: String): (Int) -> Unit = { report(session.localSessionId, kind, it) }
        session.heartRateDeviceId?.takeIf { it.isNotEmpty() }?.let { deviceId ->
            heartRateClient = HeartRateGattClient(context, reporter(RecordedSensorSampleData.KIND_HEART_RATE))
                .also { it.start(deviceId) }
        }
        session.powerDeviceId?.takeIf { it.isNotEmpty() }?.let { deviceId ->
            powerClient = CyclingPowerGattClient(context, reporter(RecordedSensorSampleData.KIND_POWER))
                .also { it.start(deviceId) }
        }
        session.cadenceDeviceId?.takeIf { it.isNotEmpty() }?.let { deviceId ->
            cadenceClient = CadenceGattClient(context, reporter(RecordedSensorSampleData.KIND_CADENCE))
                .also { it.start(deviceId) }
        }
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
        heartRateClient?.stop()
        heartRateClient = null
        powerClient?.stop()
        powerClient = null
        cadenceClient?.stop()
        cadenceClient = null
    }
}
