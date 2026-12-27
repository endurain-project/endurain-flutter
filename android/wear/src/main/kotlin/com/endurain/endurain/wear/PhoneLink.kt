package com.endurain.endurain.wear

import android.content.Context
import android.util.Log
import com.endurain.endurain.watchlink.HandoffFileStore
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

/**
 * Watch end of the link to the Endurain phone app.
 *
 * Every finished workout is kept in a durable outbox and published as a
 * Wearable Data Layer item ([PhoneDataLayer]). Google Play Services stores
 * the item and syncs it whenever the phone connects, so a workout finished
 * out of range still arrives. The outbox copy and the item stay until the
 * phone confirms that Endurain stored the workout, so a session the phone
 * cannot store yet (for example one from a newer watch app) is never lost on
 * the watch. However long that takes, only the user removes a workout the
 * phone has not confirmed ([delete]): the watch may hold the only copy.
 *
 * It also keeps the [WatchSettingsStore] in step with the settings item the
 * phone publishes (the listener service handles changes while it runs).
 */
class PhoneLink(
    val outbox: HandoffFileStore,
    private val dataLayer: PhoneDataLayer,
    private val settingsStore: WatchSettingsStore,
    private val scope: CoroutineScope,
    private val onWaitingCountChanged: () -> Unit,
) : HandoffSink {
    constructor(context: Context, settingsStore: WatchSettingsStore) : this(
        // noBackupFilesDir keeps workout routes out of device backups.
        outbox = HandoffFileStore(File(context.applicationContext.noBackupFilesDir, "watch_outbox")),
        dataLayer = WearablePhoneDataLayer(context),
        settingsStore = settingsStore,
        scope = CoroutineScope(SupervisorJob() + Dispatchers.IO),
        onWaitingCountChanged = { WorkoutGlance.requestUpdate(context.applicationContext) },
    )

    private val unconfirmed = MutableStateFlow<List<HandoffFileStore.Entry>>(emptyList())

    /** The workouts not yet confirmed by the phone, oldest first. */
    val waiting: StateFlow<List<HandoffFileStore.Entry>> = unconfirmed.asStateFlow()

    @Throws(IOException::class)
    override fun enqueue(data: ByteArray, sessionId: String) {
        outbox.save(data, sessionId)
        refreshWaiting()
        scope.launch { publish(sessionId, data) }
    }

    /**
     * Reconciles with the phone at launch: drops what the phone already
     * acknowledged (an ack event missed while the app was not running would
     * otherwise keep the workout in the outbox), then publishes every
     * remaining outbox entry again. Publishing an unchanged
     * item is a no-op for the Data Layer, so that only matters for an item
     * that was lost (for example after Play Services data was cleared).
     */
    fun republishPending() {
        scope.launch {
            readPhoneSettings()?.let(settingsStore::save)
            readAcknowledgedSessions().forEach { acknowledged(it) }
            for (entry in outbox.entries()) {
                val data =
                    try {
                        entry.file.readBytes()
                    } catch (_: IOException) {
                        continue
                    }
                publish(entry.sessionId, data)
            }
            refreshWaiting()
        }
    }

    /** The phone stored [sessionId]: drop the watch's copy. */
    fun acknowledged(sessionId: String) = drop(sessionId)

    /** The user gave up on [sessionId], which the phone has not confirmed: drop it for good. */
    fun delete(sessionId: String) {
        scope.launch { drop(sessionId) }
    }

    private fun drop(sessionId: String) {
        outbox.remove(sessionId)
        refreshWaiting()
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
        // Dropped while it was being published: the item must not outlive it.
        if (outbox.entry(sessionId) == null) deleteHandoffItem(sessionId)
    }

    /** Settings changed while the app was not running reach no listener, so they are read at launch. */
    private suspend fun readPhoneSettings(): PhoneSettings? =
        try {
            dataLayer.phoneSettings()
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

    /** Lists the outbox again, and reports a changed count (the tile and complication show it). */
    private fun refreshWaiting() {
        var count = 0
        val previous = unconfirmed.getAndUpdate { outbox.entries().also { count = it.size } }
        if (previous.size != count) onWaitingCountChanged()
    }
}
