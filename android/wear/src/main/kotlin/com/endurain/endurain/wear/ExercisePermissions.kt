package com.endurain.endurain.wear

import android.Manifest

/** What a workout can measure; mapped to Health Services data types by [WorkoutRecorder]. */
enum class WorkoutMetric {
    HEART_RATE,
    LOCATION,
    DISTANCE,
    SPEED,

    /** The total burned since the start, resting and active (Health Services `CALORIES_TOTAL`). */
    CALORIES,
}

/** What the start screen offers after the user declined location, which a workout needs. */
enum class LocationDenial {
    /** The system prompt can be shown again. */
    ASK_AGAIN,

    /** Android no longer shows the prompt: only the app's system settings can grant it. */
    OPEN_SETTINGS,
}

/**
 * The runtime permission each [WorkoutMetric] needs, kept free of Android
 * types other than the permission names so it is testable on the JVM.
 *
 * Health Services rejects an exercise that requests a data type whose
 * permission is missing, so the start flow, which only insists on location,
 * must leave out what the user declined.
 */
object ExercisePermissions {
    /** API 36 replaced BODY_SENSORS with the Health Connect heart-rate permission. */
    fun heartRate(sdkInt: Int): String =
        if (sdkInt >= 36) "android.permission.health.READ_HEART_RATE" else Manifest.permission.BODY_SENSORS

    fun required(
        metric: WorkoutMetric,
        sdkInt: Int,
    ): String =
        when (metric) {
            WorkoutMetric.HEART_RATE -> heartRate(sdkInt)
            WorkoutMetric.LOCATION -> Manifest.permission.ACCESS_FINE_LOCATION
            WorkoutMetric.DISTANCE, WorkoutMetric.SPEED, WorkoutMetric.CALORIES ->
                Manifest.permission.ACTIVITY_RECOGNITION
        }

    /**
     * What the start flow asks for in one prompt. Android lets the user
     * downgrade to approximate location, so both location permissions are
     * requested together; only the precise one is accepted to start.
     */
    fun requestedAtStart(sdkInt: Int): Array<String> =
        buildList {
            add(Manifest.permission.ACCESS_FINE_LOCATION)
            add(Manifest.permission.ACCESS_COARSE_LOCATION)
            add(Manifest.permission.ACTIVITY_RECOGNITION)
            add(heartRate(sdkInt))
            if (sdkInt >= 33) add(Manifest.permission.POST_NOTIFICATIONS)
        }.toTypedArray()

    /** The metrics whose permission [isGranted] reports as granted. */
    fun permitted(
        sdkInt: Int,
        isGranted: (String) -> Boolean,
    ): Set<WorkoutMetric> = WorkoutMetric.entries.filter { isGranted(required(it, sdkInt)) }.toSet()

    /** The [supported] metrics a workout leaves out because their permission is denied. */
    fun missing(
        supported: Set<WorkoutMetric>,
        sdkInt: Int,
        isGranted: (String) -> Boolean,
    ): Set<WorkoutMetric> = supported - permitted(sdkInt, isGranted)

    /**
     * Right after the prompt denied location, Android reports no rationale
     * only when it will not show the prompt again (the user chose "Don't
     * allow" twice, or "Don't ask again").
     */
    fun locationDenial(shouldShowRationale: Boolean): LocationDenial =
        if (shouldShowRationale) LocationDenial.ASK_AGAIN else LocationDenial.OPEN_SETTINGS
}
