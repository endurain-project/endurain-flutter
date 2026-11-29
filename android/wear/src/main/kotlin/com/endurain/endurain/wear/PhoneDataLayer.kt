package com.endurain.endurain.wear

import android.content.Context
import com.endurain.endurain.watchlink.WatchProtocol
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

    /** The auto-pause choice in the settings item the phone last published, or null when there is none. */
    suspend fun autoPauseEnabled(): Boolean?
}

/**
 * The auto-pause choice of a settings item, or null when it has none or is
 * from a newer phone app. The item also carries the phone's pause delay,
 * which Health Services has no use for.
 */
fun DataMap.autoPauseEnabled(): Boolean? {
    val version = if (containsKey(WatchProtocol.KEY_VERSION)) getInt(WatchProtocol.KEY_VERSION) else null
    if (!WatchProtocol.isSupportedVersion(version)) return null
    if (!containsKey(WatchProtocol.KEY_AUTO_PAUSE_ENABLED)) return null
    return getBoolean(WatchProtocol.KEY_AUTO_PAUSE_ENABLED)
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

    override suspend fun autoPauseEnabled(): Boolean? {
        val uri = WatchProtocol.dataLayerUri(WatchProtocol.SETTINGS_PATH)
        val buffer = dataClient.getDataItems(uri).await()
        return try {
            buffer.firstOrNull()?.let { DataMapItem.fromDataItem(it).dataMap.autoPauseEnabled() }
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
