package com.endurain.endurain.health

import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.DistanceRecord
import androidx.health.connect.client.records.ExerciseSessionRecord
import androidx.health.connect.client.records.HeartRateRecord

/**
 * The Health Connect permissions behind the app's one Health access request,
 * and the method-channel contract Dart uses to make it. Mirrors
 * `healthConnect` in `test/fixtures/health_access.json`, which the Dart side
 * reads too.
 *
 * READ_HEALTH_DATA_HISTORY and READ_HEALTH_DATA_IN_BACKGROUND are separate
 * opt-ins the `health` plugin asks for, so they are not part of this set.
 */
object HealthConnectAccess {
    const val CHANNEL_NAME = "endurain/health_connect_access"
    const val METHOD_REQUEST_PERMISSIONS = "requestPermissions"
    const val METHOD_PERMISSION_STATUS = "permissionStatus"
    const val KEY_REQUESTED = "requested"
    const val KEY_GRANTED = "granted"

    /** Health Connect is missing, not usable, or no screen could ask for access. */
    const val ERROR_UNAVAILABLE = "UNAVAILABLE"

    /** A `requestPermissions` call came while an earlier one was still waiting for the user. */
    const val ERROR_REQUEST_IN_PROGRESS = "REQUEST_IN_PROGRESS"

    /** Workouts, their routes, heart rate and distance: what Health sync imports. */
    val READ: List<String> = listOf(
        HealthPermission.getReadPermission(ExerciseSessionRecord::class),
        HealthPermission.PERMISSION_READ_EXERCISE_ROUTES,
        HealthPermission.getReadPermission(HeartRateRecord::class),
        HealthPermission.getReadPermission(DistanceRecord::class),
    )

    /** The same data, for saving recordings (`HealthWorkoutSaveChannel`). */
    val WRITE: List<String> = listOf(
        HealthPermission.getWritePermission(ExerciseSessionRecord::class),
        HealthPermission.PERMISSION_WRITE_EXERCISE_ROUTE,
        HealthPermission.getWritePermission(HeartRateRecord::class),
        HealthPermission.getWritePermission(DistanceRecord::class),
    )

    /**
     * The permissions the access request asks for: every [READ] and [WRITE]
     * permission except READ_EXERCISE_ROUTES. On every Health Connect version
     * that defines it (the Health Connect app on Android 9-13, the framework
     * module on Android 14+), Health Connect grants route reading only from
     * its own settings or from the per-route request screen
     * (`ExerciseRouteRequestContract`), and ignores an app's request for it
     * (`android.health.connect.HealthPermissions.READ_EXERCISE_ROUTES`, API
     * 35-37 docs). Asking for it would show nothing, so it would read as
     * refused while the user was never asked; its grant is still reported in
     * the status, as with every other granted health permission.
     */
    val REQUESTED: List<String> = (READ + WRITE) - HealthPermission.PERMISSION_READ_EXERCISE_ROUTES
}
