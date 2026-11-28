package com.endurain.endurain.wear

import android.content.Context
import com.endurain.endurain.watchlink.WatchProtocol
import com.google.android.gms.wearable.Asset
import com.google.android.gms.wearable.DataClient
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
