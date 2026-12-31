package com.endurain.endurain.health

import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.BodyFatRecord
import androidx.health.connect.client.records.BodyWaterMassRecord
import androidx.health.connect.client.records.DistanceRecord
import androidx.health.connect.client.records.ExerciseSessionRecord
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.HeartRateVariabilityRmssdRecord
import androidx.health.connect.client.records.HydrationRecord
import androidx.health.connect.client.records.OxygenSaturationRecord
import androidx.health.connect.client.records.RespiratoryRateRecord
import androidx.health.connect.client.records.RestingHeartRateRecord
import androidx.health.connect.client.records.SkinTemperatureRecord
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.records.WeightRecord

/**
 * The Health Connect permissions behind the app's Health access requests, one
 * for workouts and one for daily health data, and the method-channel contract
 * Dart uses to make them. Mirrors `healthConnect` in
 * `test/fixtures/health_access.json`, which the Dart side reads too.
 *
 * READ_HEALTH_DATA_HISTORY and READ_HEALTH_DATA_IN_BACKGROUND are separate
 * opt-ins the `health` plugin asks for, so they are not part of these sets.
 */
object HealthConnectAccess {
    const val CHANNEL_NAME = "endurain/health_connect_access"
    const val METHOD_REQUEST_PERMISSIONS = "requestPermissions"
    const val METHOD_PERMISSION_STATUS = "permissionStatus"
    const val METHOD_REQUEST_DAILY_PERMISSIONS = "requestDailyPermissions"
    const val METHOD_DAILY_PERMISSION_STATUS = "dailyPermissionStatus"
    const val KEY_REQUESTED = "requested"
    const val KEY_GRANTED = "granted"

    /** Health Connect is missing, not usable, or no screen could ask for access. */
    const val ERROR_UNAVAILABLE = "UNAVAILABLE"

    /** A request came while an earlier one, of either set, was still waiting for the user. */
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
     * The permissions the workout request asks for: every [READ] and [WRITE]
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

    /**
     * What the import of daily health data reads: a request of its own, made
     * only when the user sets that import up. It always asks for the whole
     * set, whichever kinds the user chose, since Health Connect stops asking
     * after two refusals.
     */
    val DAILY_READ: List<String> = listOf(
        HealthPermission.getReadPermission(StepsRecord::class),
        HealthPermission.getReadPermission(SleepSessionRecord::class),
        HealthPermission.getReadPermission(WeightRecord::class),
        HealthPermission.getReadPermission(BodyFatRecord::class),
        HealthPermission.getReadPermission(BodyWaterMassRecord::class),
        HealthPermission.getReadPermission(HydrationRecord::class),
        HealthPermission.getReadPermission(RestingHeartRateRecord::class),
        HealthPermission.getReadPermission(HeartRateRecord::class),
        HealthPermission.getReadPermission(HeartRateVariabilityRmssdRecord::class),
        HealthPermission.getReadPermission(OxygenSaturationRecord::class),
        HealthPermission.getReadPermission(RespiratoryRateRecord::class),
        HealthPermission.getReadPermission(SkinTemperatureRecord::class),
    )

    /**
     * What the daily request asks for: [DAILY_READ], without skin temperature
     * where Health Connect does not have it, as it could never be granted.
     */
    fun dailyRequested(hasSkinTemperature: Boolean): List<String> =
        if (hasSkinTemperature) {
            DAILY_READ
        } else {
            DAILY_READ - HealthPermission.getReadPermission(SkinTemperatureRecord::class)
        }
}
