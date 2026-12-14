package com.endurain.endurain.wear

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.SystemClock
import android.util.Log
import androidx.annotation.StringRes
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import androidx.wear.ongoing.OngoingActivity
import androidx.wear.ongoing.Status

/**
 * Foreground service that keeps the process alive while a workout records (or
 * counts down to its start), and shows it as an ongoing activity on the watch
 * face.
 */
class ExerciseService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent == null && !(application as EndurainWearApplication).recorder.hasSavedRecording()) {
            // Restarted after the process died, with no workout on disk: it was
            // a countdown, which only lived in memory. Nothing is recording, so
            // show nothing instead of "Recording a workout".
            stopSelf()
            return START_NOT_STICKY
        }
        val countingDown = intent?.getBooleanExtra(EXTRA_COUNTING_DOWN, false) == true
        val status = intent?.recordingStatus()
        val title = getString(titleRes(countingDown, paused = status?.paused == true))
        val openApp = MainActivity.openAppIntent(this)
        val notification =
            NotificationCompat.Builder(this, CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_workout)
                .setContentTitle(title)
                .setCategory(NotificationCompat.CATEGORY_WORKOUT)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setOngoing(true)
                .setContentIntent(openApp)
        OngoingActivity.Builder(applicationContext, NOTIFICATION_ID, notification)
            .setStaticIcon(R.drawable.ic_workout)
            .setTouchIntent(openApp)
            .setStatus(ongoingStatus(this, title, status))
            .build()
            .apply(applicationContext)

        val notices = WorkoutNotices(this)
        try {
            ServiceCompat.startForeground(this, NOTIFICATION_ID, notification.build(), foregroundTypes())
            notices.cancelInterrupted()
        } catch (error: Exception) {
            // Starting from the background (for example a restart after the
            // process died, or with location revoked) can be refused. Health
            // Services may still run the workout, and opening the app returns
            // to it; if it ended, the restore replaces this notice.
            Log.w(TAG, "Could not start the workout foreground service", error)
            if ((application as EndurainWearApplication).recorder.hasSavedRecording()) notices.postInterrupted()
            stopSelf()
        }
        return START_STICKY
    }

    private fun Intent.recordingStatus(): RecordingStatus? {
        if (!hasExtra(EXTRA_ACTIVE_MILLIS)) return null
        return RecordingStatus(
            activeMillis = getLongExtra(EXTRA_ACTIVE_MILLIS, 0),
            paused = getBooleanExtra(EXTRA_PAUSED, false),
            distanceMeters = if (hasExtra(EXTRA_DISTANCE)) getDoubleExtra(EXTRA_DISTANCE, 0.0) else null,
            heartRateBpm = if (hasExtra(EXTRA_HEART_RATE)) getIntExtra(EXTRA_HEART_RATE, 0) else null,
        )
    }

    private fun foregroundTypes(): Int {
        var types = 0
        if (granted(Manifest.permission.ACCESS_FINE_LOCATION)) {
            types = types or ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION
        }
        val heartRatePermission = ExercisePermissions.heartRate(Build.VERSION.SDK_INT)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE &&
            (granted(heartRatePermission) || granted(Manifest.permission.ACTIVITY_RECOGNITION))
        ) {
            types = types or ServiceInfo.FOREGROUND_SERVICE_TYPE_HEALTH
        }
        return types
    }

    private fun granted(permission: String): Boolean =
        ContextCompat.checkSelfPermission(this, permission) == PackageManager.PERMISSION_GRANTED

    companion object {
        private const val CHANNEL_ID = "workout"
        private const val NOTIFICATION_ID = 1
        private const val EXTRA_COUNTING_DOWN = "countingDown"
        private const val EXTRA_ACTIVE_MILLIS = "activeMillis"
        private const val EXTRA_PAUSED = "paused"
        private const val EXTRA_DISTANCE = "distanceMeters"
        private const val EXTRA_HEART_RATE = "heartRateBpm"

        /** Creates the notification channel; once per process, from the Application. */
        fun createNotificationChannel(context: Context) {
            context.getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    context.getString(R.string.notification_channel),
                    NotificationManager.IMPORTANCE_LOW,
                ),
            )
        }

        fun start(
            context: Context,
            countingDown: Boolean = false,
            status: RecordingStatus? = null,
        ) {
            val intent =
                Intent(context, ExerciseService::class.java)
                    .putExtra(EXTRA_COUNTING_DOWN, countingDown)
            if (status != null) {
                intent.putExtra(EXTRA_ACTIVE_MILLIS, status.activeMillis).putExtra(EXTRA_PAUSED, status.paused)
                status.distanceMeters?.let { intent.putExtra(EXTRA_DISTANCE, it) }
                status.heartRateBpm?.let { intent.putExtra(EXTRA_HEART_RATE, it) }
            }
            ContextCompat.startForegroundService(context, intent)
        }

        /**
         * Shows [status] in the ongoing activity the running service posted,
         * by re-posting its notification. Does nothing when none is shown, or
         * when notifications are not allowed and the re-post would be dropped.
         */
        fun updateStatus(
            context: Context,
            status: RecordingStatus,
        ) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) !=
                PackageManager.PERMISSION_GRANTED
            ) {
                return
            }
            val activity = OngoingActivity.recoverOngoingActivity(context) ?: return
            val title = context.getString(titleRes(countingDown = false, paused = status.paused))
            activity.update(context, ongoingStatus(context, title, status))
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, ExerciseService::class.java))
        }

        @StringRes
        private fun titleRes(
            countingDown: Boolean,
            paused: Boolean,
        ): Int =
            when {
                countingDown -> R.string.notification_starting
                paused -> R.string.notification_paused
                else -> R.string.notification_recording
            }

        /**
         * The ongoing activity's text: [title], then for a recording a
         * stopwatch of its active time and the metrics known so far.
         */
        private fun ongoingStatus(
            context: Context,
            title: String,
            status: RecordingStatus?,
        ): Status {
            val builder = Status.Builder().addPart("state", Status.TextPart(title))
            if (status == null) return builder.addTemplate("#state#").build()
            val now = SystemClock.elapsedRealtime()
            val stopwatch =
                if (status.paused) {
                    // (timeZero, pausedAt): frozen at the active time. The third
                    // constructor argument is a target duration, which a workout
                    // stopwatch does not have.
                    Status.StopwatchPart(now - status.activeMillis, now)
                } else {
                    Status.StopwatchPart(now - status.activeMillis)
                }
            builder.addPart("time", stopwatch)
            val parts = mutableListOf("#time#")
            status.distanceMeters?.let {
                builder.addPart("distance", Status.TextPart(context.resources.distanceText(it, context.imperialUnits())))
                parts += "#distance#"
            }
            status.heartRateBpm?.let {
                builder.addPart("heartRate", Status.TextPart(context.resources.heartRateText(it)))
                parts += "#heartRate#"
            }
            return builder
                .addTemplate("#state# " + parts.joinToString(context.getString(R.string.metric_separator)))
                .build()
        }
    }
}
