package com.endurain.endurain.wear

import android.content.Context
import android.util.Log
import com.endurain.endurain.watchlink.HandoffFileStore
import com.endurain.endurain.watchlink.WatchSettings
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.getAndUpdate
import kotlinx.coroutines.launch
import java.io.File
import java.io.IOException
import java.util.concurrent.TimeUnit

/**
 * Watch end of the link to the Endurain phone app.
 *
 * Every finished workout is kept in a durable outbox and published as a
 * Wearable Data Layer item ([PhoneDataLayer]). Google Play Services stores
 * the item and syncs it whenever the phone connects, so a workout finished
 * out of range still arrives. The outbox copy and the item stay until the
 * phone confirms that Endurain stored the workout, so a session the phone
 * cannot store yet (for example one without a GPS route) is never lost on
 * the watch. Workouts the phone never confirms are dropped after
 * [RETENTION_MILLIS]; by then the phone has long had its own copy.
 *
 * It also keeps the [WatchSettingsStore] in step with the settings item the
 * phone publishes (the listener service handles changes while it runs).
 */
class PhoneLink(
    val outbox: HandoffFileStore,
    private val dataLayer: PhoneDataLayer,
    private val settingsStore: WatchSettingsStore,
    private val scope: CoroutineScope,
    private val nowMillis: () -> Long,
    private val onWaitingCountChanged: () -> Unit,
) : HandoffSink {
    constructor(context: Context, settingsStore: WatchSettingsStore) : this(
        // noBackupFilesDir keeps workout routes out of device backups.
        outbox = HandoffFileStore(File(context.applicationContext.noBackupFilesDir, "watch_outbox")),
        dataLayer = WearablePhoneDataLayer(context),
        settingsStore = settingsStore,
        scope = CoroutineScope(SupervisorJob() + Dispatchers.IO),
        nowMillis = System::currentTimeMillis,
        onWaitingCountChanged = { WorkoutGlance.requestUpdate(context.applicationContext) },
    )

    private val waiting = MutableStateFlow(0)

    /** Workouts not yet confirmed by the phone. */
    val waitingCount: StateFlow<Int> = waiting.asStateFlow()

    @Throws(IOException::class)
    override fun enqueue(data: ByteArray, sessionId: String) {
        outbox.save(data, sessionId)
        refreshWaitingCount()
        scope.launch { publish(sessionId, data) }
    }

    /**
     * Reconciles with the phone at launch: drops what the phone already
     * acknowledged (an ack event missed while the app was not running would
     * otherwise keep the workout in the outbox for [RETENTION_MILLIS]), then
     * publishes every remaining outbox entry again. Publishing an unchanged
     * item is a no-op for the Data Layer, so that only matters for an item
     * that was lost (for example after Play Services data was cleared).
     */
    fun republishPending() {
        scope.launch {
            readSettings()?.let(settingsStore::save)
            readAcknowledgedSessions().forEach { acknowledged(it) }
            val cutoff = nowMillis() - RETENTION_MILLIS
            outbox.pruneSavedBefore(cutoff).forEach { deleteHandoffItem(it) }
            for (entry in outbox.entries()) {
                val data =
                    try {
                        entry.file.readBytes()
                    } catch (_: IOException) {
                        continue
                    }
                publish(entry.sessionId, data)
            }
            refreshWaitingCount()
        }
    }

    /** The phone stored [sessionId]: drop the watch's copy. */
    fun acknowledged(sessionId: String) {
        outbox.remove(sessionId)
        refreshWaitingCount()
        scope.launch { deleteHandoffItem(sessionId) }
    }

    private suspend fun publish(sessionId: String, data: ByteArray) {
        try {
            dataLayer.publishHandoff(sessionId, data)
        } catch (error: CancellationException) {
            throw error
        } catch (error: Exception) {
            // Retried by republishPending() at the next launch.
            Log.w(TAG, "Could not publish a workout to the phone", error)
        }
    }

    /** Settings changed while the app was not running reach no listener, so they are read at launch. */
    private suspend fun readSettings(): WatchSettings? =
        try {
            dataLayer.settings()
        } catch (error: CancellationException) {
            throw error
        } catch (error: Exception) {
            Log.w(TAG, "Could not read the phone's settings", error)
            null
        }

    private suspend fun readAcknowledgedSessions(): List<String> =
        try {
            dataLayer.acknowledgedSessionIds()
        } catch (error: CancellationException) {
            throw error
        } catch (error: Exception) {
            Log.w(TAG, "Could not read the phone's acknowledgements", error)
            emptyList()
        }

    private suspend fun deleteHandoffItem(sessionId: String) {
        try {
            dataLayer.deleteHandoff(sessionId)
        } catch (error: CancellationException) {
            throw error
        } catch (error: Exception) {
            Log.w(TAG, "Could not delete a delivered workout item", error)
        }
    }

    /** Recounts the outbox, and reports a changed count (the tile and complication show it). */
    private fun refreshWaitingCount() {
        val count = outbox.entries().size
        if (waiting.getAndUpdate { count } != count) onWaitingCountChanged()
    }

    companion object {
        val RETENTION_MILLIS = TimeUnit.DAYS.toMillis(90)
    }
}
