package com.endurain.endurain.wear

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import androidx.core.content.ContextCompat

/**
 * What the ongoing activity shows while a workout records: a stopwatch of
 * [activeMillis] of active time, frozen while [paused], and the latest
 * metrics, each left out while unknown.
 */
data class RecordingStatus(
    val activeMillis: Long,
    val paused: Boolean,
    val distanceMeters: Double?,
    val heartRateBpm: Int?,
)

/** What the recorder needs from the Android framework, so its state machine runs on the JVM. */
interface WorkoutPlatform {
    val sdkInt: Int

    fun isGranted(permission: String): Boolean

    /**
     * Puts [ExerciseService] in the foreground (or only switches its
     * notification). With a [status] the ongoing activity shows it.
     */
    fun startService(
        countingDown: Boolean = false,
        status: RecordingStatus? = null,
    )

    /** Shows [status] in the ongoing activity without restarting [ExerciseService]. */
    fun updateStatus(status: RecordingStatus)

    fun stopService()

    fun vibrateTick()

    /** Recording started, or auto-pause resumed it. */
    fun vibrateStart()

    /** Auto-pause paused the workout. */
    fun vibrateAutoPause()

    /** A split closed ([WorkoutRecorder]'s split card). */
    fun vibrateSplit()

    /** A workout whose exercise was gone was sent to the phone ([WorkoutNotices.postEndedEarly]). */
    fun notifyWorkoutEndedEarly()

    /** Drops the notice to return to a workout that no longer runs ([WorkoutNotices.cancelInterrupted]). */
    fun clearWorkoutInterrupted()

    fun nowMillis(): Long

    /** Whether the ongoing activity shows miles ([android.content.Context.imperialUnits]). */
    fun imperialUnits(): Boolean
}

class AndroidWorkoutPlatform(context: Context) : WorkoutPlatform {
    private val appContext = context.applicationContext

    private val vibrator: Vibrator? by lazy {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            appContext.getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            appContext.getSystemService(Vibrator::class.java)
        }
    }

    override val sdkInt: Int = Build.VERSION.SDK_INT

    override fun isGranted(permission: String): Boolean =
        ContextCompat.checkSelfPermission(appContext, permission) == PackageManager.PERMISSION_GRANTED

    override fun startService(
        countingDown: Boolean,
        status: RecordingStatus?,
    ) = ExerciseService.start(appContext, countingDown, status)

    override fun updateStatus(status: RecordingStatus) = ExerciseService.updateStatus(appContext, status)

    override fun stopService() = ExerciseService.stop(appContext)

    override fun vibrateTick() = vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK))

    override fun vibrateStart() =
        vibrate(VibrationEffect.createOneShot(START_VIBRATION_MILLIS, VibrationEffect.DEFAULT_AMPLITUDE))

    override fun vibrateAutoPause() = vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_DOUBLE_CLICK))

    override fun vibrateSplit() = vibrate(VibrationEffect.createWaveform(SPLIT_VIBRATION_TIMINGS, NO_REPEAT))

    override fun notifyWorkoutEndedEarly() = WorkoutNotices(appContext).postEndedEarly()

    override fun clearWorkoutInterrupted() = WorkoutNotices(appContext).cancelInterrupted()

    override fun nowMillis(): Long = System.currentTimeMillis()

    override fun imperialUnits(): Boolean = appContext.imperialUnits()

    private fun vibrate(effect: VibrationEffect) {
        runCatching { vibrator?.vibrate(effect) }
    }

    private companion object {
        const val START_VIBRATION_MILLIS = 400L

        /** Three short pulses, unlike the start's long one and auto-pause's double click. */
        val SPLIT_VIBRATION_TIMINGS = longArrayOf(0, 150, 100, 150, 100, 150)
        const val NO_REPEAT = -1
    }
}
