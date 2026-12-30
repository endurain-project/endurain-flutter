package com.endurain.endurain.health

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger

/**
 * The app's own Health Connect channels, which Dart calls on the app's engine
 * and on the headless one [HealthBackgroundSyncRunner] starts. Every engine
 * registers them through this class, so none lacks a channel the other has.
 */
class HealthChannels(
    context: Context,
    /** Shows the permission screen; throws when no activity can show it. */
    launchAccessRequest: (Set<String>) -> Unit,
) {
    private val access = HealthConnectAccessChannel(context, launchAccessRequest)
    private val workoutSave = HealthWorkoutSaveChannel(context)
    private val dailyData = HealthDailyDataChannel(context)
    private val appName = HealthConnectAppNameChannel(context.packageManager)

    fun register(messenger: BinaryMessenger) {
        access.register(messenger)
        workoutSave.register(messenger)
        dailyData.register(messenger)
        appName.register(messenger)
    }

    fun unregister() {
        access.unregister()
        workoutSave.unregister()
        dailyData.unregister()
        appName.unregister()
    }

    /** Called on the main thread with the permission screen's answer. */
    fun onAccessRequestFinished() = access.onRequestFinished()
}
