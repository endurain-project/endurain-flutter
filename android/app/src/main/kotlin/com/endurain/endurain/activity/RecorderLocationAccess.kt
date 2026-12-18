package com.endurain.endurain.activity

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import androidx.core.content.ContextCompat

/** Whether location access allows the recorder to record. */
internal object RecorderLocationAccess {
    /**
     * Why location access does not allow recording, as a failure reason,
     * or null when it does. Recording needs fine location: approximate
     * fixes all fail the accuracy gate of [LocationFixProcessor], so the
     * recording would have no route. Without any location, a recorder
     * started with `startForegroundService` also cannot claim the
     * `location` foreground type on Android 14+, so callers check this
     * before starting it.
     */
    fun failure(context: Context): String? = when {
        isGranted(context, Manifest.permission.ACCESS_FINE_LOCATION) -> null
        isGranted(context, Manifest.permission.ACCESS_COARSE_LOCATION) ->
            ActivityRecorderCoordinator.REASON_PRECISION_REQUIRED
        else -> ActivityRecorderCoordinator.REASON_PERMISSION_LOST
    }

    private fun isGranted(context: Context, permission: String): Boolean =
        ContextCompat.checkSelfPermission(context, permission) ==
            PackageManager.PERMISSION_GRANTED
}
