package com.endurain.endurain.wear

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import androidx.annotation.StringRes
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat

/**
 * Alerts for a workout that stopped while the user was not looking at the
 * watch, as the phone's recorder posts for an interrupted recording.
 *
 * "Interrupted" is posted when [ExerciseService] cannot return to the
 * foreground for a saved workout: Health Services may still run it, and
 * opening the app returns to it. When the restore finds the exercise gone,
 * it clears that notice. "Ended early" is posted when a workout the user did
 * not end was sent to the phone, by the restore or while it was recording.
 */
internal class WorkoutNotices(context: Context) {
    private val context = context.applicationContext
    private val manager = this.context.getSystemService(NotificationManager::class.java)

    fun postInterrupted() =
        post(INTERRUPTED_ID, R.string.workout_interrupted_title, R.string.workout_interrupted_text)

    fun postEndedEarly() = post(ENDED_EARLY_ID, R.string.workout_ended_early_title, R.string.workout_ended_early_text)

    /** The workout runs in the foreground again, or no longer runs. */
    fun cancelInterrupted() = manager.cancel(INTERRUPTED_ID)

    private fun post(
        id: Int,
        @StringRes title: Int,
        @StringRes text: Int,
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        try {
            if (manager.getNotificationChannel(ALERT_CHANNEL_ID) == null) {
                manager.createNotificationChannel(
                    NotificationChannel(
                        ALERT_CHANNEL_ID,
                        context.getString(R.string.workout_alert_channel),
                        NotificationManager.IMPORTANCE_HIGH,
                    ),
                )
            }
            val notification =
                NotificationCompat.Builder(context, ALERT_CHANNEL_ID)
                    .setSmallIcon(R.drawable.ic_workout)
                    .setContentTitle(context.getString(title))
                    .setContentText(context.getString(text))
                    .setPriority(NotificationCompat.PRIORITY_HIGH)
                    .setCategory(NotificationCompat.CATEGORY_STATUS)
                    .setAutoCancel(true)
                    .setContentIntent(MainActivity.openAppIntent(context))
                    .build()
            manager.notify(id, notification)
        } catch (error: RuntimeException) {
            // Best effort: the workout itself is kept or sent either way.
            Log.w(TAG, "Could not post a workout alert", error)
        }
    }

    companion object {
        const val ALERT_CHANNEL_ID = "workout_alerts"

        // The ongoing workout notification is 1 (ExerciseService).
        private const val INTERRUPTED_ID = 2
        private const val ENDED_EARLY_ID = 3
    }
}
