package com.endurain.endurain.wear

import org.junit.Assert.assertEquals
import org.junit.Test

class ExercisePermissionsTest {
    private val location = "android.permission.ACCESS_FINE_LOCATION"
    private val activityRecognition = "android.permission.ACTIVITY_RECOGNITION"
    private val bodySensors = "android.permission.BODY_SENSORS"
    private val readHeartRate = "android.permission.health.READ_HEART_RATE"

    @Test
    fun heartRateUsesTheHealthPermissionFromApi36() {
        assertEquals(bodySensors, ExercisePermissions.heartRate(35))
        assertEquals(readHeartRate, ExercisePermissions.heartRate(36))
    }

    @Test
    fun locationOnlyLeavesOutHeartRateAndDistance() {
        val permitted = ExercisePermissions.permitted(34) { it == location }
        assertEquals(setOf(WorkoutMetric.LOCATION), permitted)
    }

    @Test
    fun everyGrantedPermissionKeepsItsMetric() {
        val granted = setOf(location, activityRecognition, bodySensors)
        assertEquals(WorkoutMetric.entries.toSet(), ExercisePermissions.permitted(34, granted::contains))
    }

    @Test
    fun bodySensorsDoesNotCoverHeartRateFromApi36() {
        val granted = setOf(location, activityRecognition, bodySensors)
        assertEquals(
            setOf(WorkoutMetric.LOCATION, WorkoutMetric.DISTANCE, WorkoutMetric.SPEED, WorkoutMetric.CALORIES),
            ExercisePermissions.permitted(36, granted::contains),
        )
        assertEquals(
            WorkoutMetric.entries.toSet(),
            ExercisePermissions.permitted(36, (granted + readHeartRate)::contains),
        )
    }

    @Test
    fun speedNeedsActivityRecognitionLikeDistance() {
        assertEquals(activityRecognition, ExercisePermissions.required(WorkoutMetric.SPEED, 34))
    }

    @Test
    fun caloriesNeedActivityRecognition() {
        assertEquals(activityRecognition, ExercisePermissions.required(WorkoutMetric.CALORIES, 34))
    }

    @Test
    fun missingMetricsAreTheSupportedOnesWithoutTheirPermission() {
        val supported = setOf(WorkoutMetric.LOCATION, WorkoutMetric.HEART_RATE, WorkoutMetric.DISTANCE)
        val granted = setOf(location, activityRecognition)
        assertEquals(setOf(WorkoutMetric.HEART_RATE), ExercisePermissions.missing(supported, 34, granted::contains))
        assertEquals(emptySet<WorkoutMetric>(), ExercisePermissions.missing(supported, 34) { true })
    }

    @Test
    fun aLocationDenialWithoutARationaleCanOnlyBeUndoneInSettings() {
        assertEquals(LocationDenial.ASK_AGAIN, ExercisePermissions.locationDenial(shouldShowRationale = true))
        assertEquals(LocationDenial.OPEN_SETTINGS, ExercisePermissions.locationDenial(shouldShowRationale = false))
    }

    @Test
    fun theStartPromptAsksForBothLocationsAndTheOptionalSensors() {
        val old = ExercisePermissions.requestedAtStart(32).toList()
        assertEquals(
            listOf(location, "android.permission.ACCESS_COARSE_LOCATION", activityRecognition, bodySensors),
            old,
        )
        val current = ExercisePermissions.requestedAtStart(36).toList()
        assertEquals(readHeartRate, current[3])
        assertEquals("android.permission.POST_NOTIFICATIONS", current.last())
    }
}
