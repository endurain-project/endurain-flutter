package com.endurain.endurain.wear

import android.content.Context
import com.endurain.endurain.watchlink.WatchProtocol
import com.endurain.endurain.watchlink.WatchSettings
import com.google.android.gms.wearable.Asset
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataMap
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import kotlinx.coroutines.tasks.await

/**
 * The Wearable Data Layer items [PhoneLink] reads and writes, so the outbox
 * logic runs on the JVM. Every call throws when Play Services fails.
 */
interface PhoneDataLayer {
    /** Publishes the handoff item of [sessionId], which the phone downloads. */
    suspend fun publishHandoff(
        sessionId: String,
        data: ByteArray,
    )

    suspend fun deleteHandoff(sessionId: String)

    /** Session ids of the acknowledgement items the phone left. */
    suspend fun acknowledgedSessionIds(): List<String>

    /** The settings item the phone last published, or null when there is none. */
    suspend fun settings(): WatchSettings?
}

/** The [WatchSettings] of a settings item, or null when it is incomplete or from a newer phone app. */
fun DataMap.watchSettings(): WatchSettings? {
    if (!WatchProtocol.isSupportedVersion(getInt(WatchProtocol.KEY_VERSION))) return null
    if (!containsKey(WatchProtocol.KEY_AUTO_PAUSE_ENABLED) || !containsKey(WatchProtocol.KEY_AUTO_PAUSE_DELAY_SECONDS)) {
        return null
    }
    return WatchSettings(
        autoPauseEnabled = getBoolean(WatchProtocol.KEY_AUTO_PAUSE_ENABLED),
        autoPauseDelaySeconds = getInt(WatchProtocol.KEY_AUTO_PAUSE_DELAY_SECONDS),
    )
}

class WearablePhoneDataLayer(context: Context) : PhoneDataLayer {
    private val dataClient by lazy { Wearable.getDataClient(context.applicationContext) }

    override suspend fun publishHandoff(
        sessionId: String,
        data: ByteArray,
    ) {
        val request =
            PutDataMapRequest.create(WatchProtocol.handoffPath(sessionId)).apply {
                dataMap.putString(WatchProtocol.KEY_SESSION_ID, sessionId)
                dataMap.putInt(WatchProtocol.KEY_VERSION, WatchProtocol.PAYLOAD_VERSION)
                dataMap.putAsset(WatchProtocol.KEY_PAYLOAD, Asset.createFromBytes(data))
            }
        dataClient.putDataItem(request.asPutDataRequest().setUrgent()).await()
    }

    override suspend fun deleteHandoff(sessionId: String) {
        dataClient.deleteDataItems(WatchProtocol.dataLayerUri(WatchProtocol.handoffPath(sessionId))).await()
    }

    override suspend fun settings(): WatchSettings? {
        val uri = WatchProtocol.dataLayerUri(WatchProtocol.SETTINGS_PATH)
        val buffer = dataClient.getDataItems(uri).await()
        return try {
            buffer.firstOrNull()?.let { DataMapItem.fromDataItem(it).dataMap.watchSettings() }
        } finally {
            buffer.release()
        }
    }

    override suspend fun acknowledgedSessionIds(): List<String> {
        val uri = WatchProtocol.dataLayerUri(WatchProtocol.ACK_PATH_PREFIX)
        val buffer = dataClient.getDataItems(uri, DataClient.FILTER_PREFIX).await()
        return try {
            AcknowledgementReader.sessionIds(buffer.map { it.uri.path })
        } finally {
            buffer.release()
        }
    }
}
