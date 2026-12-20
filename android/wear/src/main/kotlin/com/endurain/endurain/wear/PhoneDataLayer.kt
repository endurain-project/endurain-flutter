package com.endurain.endurain.wear

import android.content.Context
import com.endurain.endurain.watchlink.WatchAccount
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

    /** The settings item the phone last published, or null when there is none. */
    suspend fun phoneSettings(): PhoneSettings?
}

/**
 * The phone's settings the watch follows. A null value is one the item did
 * not carry, for example the units from a phone app released before it
 * shared them.
 */
data class PhoneSettings(
    val autoPauseEnabled: Boolean?,
    /** Whether the phone app shows miles. */
    val imperialUnits: Boolean?,
    /** The phone's split of each activity type, the JSON [com.endurain.endurain.watchlink.WatchSplitInterval.resolve] reads. */
    val splitIntervals: String? = null,
    /** The user's favorite activity types, the JSON [com.endurain.endurain.watchlink.WatchFavoriteActivityTypes.resolve] reads. */
    val favoriteActivityTypes: String? = null,
    /** The account signed in on the phone; null while none is. */
    val account: WatchAccount? = null,
)

/**
 * The settings of a settings item, or null when it is from a newer phone
 * app. The item also carries the phone's pause delay, which Health Services
 * has no use for.
 */
fun DataMap.phoneSettings(): PhoneSettings? {
    val version = if (containsKey(WatchProtocol.KEY_VERSION)) getInt(WatchProtocol.KEY_VERSION) else null
    if (!WatchProtocol.isSupportedSettingsVersion(version)) return null
    return PhoneSettings(
        autoPauseEnabled =
            if (containsKey(WatchProtocol.KEY_AUTO_PAUSE_ENABLED)) getBoolean(WatchProtocol.KEY_AUTO_PAUSE_ENABLED) else null,
        imperialUnits =
            WatchProtocol.knownMeasurementSystem(getString(WatchProtocol.KEY_MEASUREMENT_SYSTEM))
                ?.let { it == WatchProtocol.MEASUREMENT_SYSTEM_IMPERIAL },
        splitIntervals = getString(WatchProtocol.KEY_SPLIT_INTERVALS),
        favoriteActivityTypes = getString(WatchProtocol.KEY_FAVORITE_ACTIVITY_TYPES),
        account =
            WatchAccount.of(
                getString(WatchProtocol.KEY_CONNECTION_ORIGIN),
                getString(WatchProtocol.KEY_CONNECTION_PROFILE_ID),
            ),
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

    override suspend fun phoneSettings(): PhoneSettings? {
        val uri = WatchProtocol.dataLayerUri(WatchProtocol.SETTINGS_PATH)
        val buffer = dataClient.getDataItems(uri).await()
        return try {
            buffer.firstOrNull()?.let { DataMapItem.fromDataItem(it).dataMap.phoneSettings() }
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
