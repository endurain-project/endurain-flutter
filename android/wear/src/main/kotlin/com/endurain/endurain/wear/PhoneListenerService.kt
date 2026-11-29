package com.endurain.endurain.wear

import android.util.Log
import com.endurain.endurain.watchlink.WatchProtocol
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.WearableListenerService

/**
 * Receives the phone's items: the confirmation that Endurain stored a
 * workout, and the settings the watch records with.
 */
class PhoneListenerService : WearableListenerService() {
    override fun onDataChanged(dataEvents: DataEventBuffer) {
        val app = application as EndurainWearApplication
        for (event in dataEvents) {
            if (event.type != DataEvent.TYPE_CHANGED) continue
            try {
                val item = event.dataItem
                if (item.uri.path == WatchProtocol.SETTINGS_PATH) {
                    DataMapItem.fromDataItem(item).dataMap.autoPauseEnabled()?.let(app.phoneSettings::saveAutoPauseEnabled)
                    continue
                }
                val sessionId = AcknowledgementReader.sessionIds(listOf(item.uri.path)).firstOrNull() ?: continue
                app.phoneLink.acknowledged(sessionId)
            } catch (error: Exception) {
                // One malformed item must not stop the others from being handled.
                Log.w(TAG, "Could not read an item from the phone", error)
            }
        }
    }
}
