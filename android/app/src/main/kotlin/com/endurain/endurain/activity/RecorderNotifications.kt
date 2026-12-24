package com.endurain.endurain.activity

import android.Manifest
import android.app.ActivityManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.text.format.DateUtils
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import com.endurain.endurain.MainActivity
import com.endurain.endurain.R

/**
 * Notifications of the recording foreground service: the ongoing recording
 * notification plus the alert posted when a recording was interrupted while
 * the app was not on screen to show it.
 */
internal class RecorderNotifications(private val context: Context) {
    fun defaultTitle(): String = context.getString(R.string.activity_recording_notification_title)

    fun defaultText(): String = context.getString(R.string.activity_recording_notification_text)

    fun startingText(): String =
        context.getString(R.string.activity_recording_notification_starting)

    fun build(title: String, text: String): Notification = builder(title, text).build()

    /**
     * Shows the notification of [session] with its [metrics]: a counter of the
     * recorded time while it records, or the paused label and the time
     * recorded while it is paused.
     */
    fun showLive(metrics: RecordingNotificationMetrics, session: ActiveActivitySessionData) =
        show(buildLive(metrics, session))

    private fun buildLive(metrics: RecordingNotificationMetrics, session: ActiveActivitySessionData): Notification {
        val text = context.getString(
            R.string.activity_recording_notification_metrics,
            metrics.distanceLabel,
            metrics.distanceValue,
            metrics.speedLabel,
            metrics.speedValue,
        )
        val counterStart = SessionTiming.counterStartMillis(session, System.currentTimeMillis())
        if (counterStart != null) {
            return builder(metrics.title, text)
                .setWhen(counterStart)
                .setShowWhen(true)
                .setUsesChronometer(true)
                .build()
        }
        val title = context.getString(
            R.string.activity_recording_notification_paused,
            metrics.title,
            metrics.pausedLabel,
        )
        return builder(title, text)
            .setSubText(DateUtils.formatElapsedTime(session.elapsedDurationSeconds.toLong()))
            .build()
    }

    /**
     * Replaces the shown recording notification. Without the Android 13+
     * notification permission it is not shown, so there is nothing to update.
     */
    private fun show(notification: Notification) {
        if (!hasNotificationPermission()) {
            return
        }
        try {
            NotificationManagerCompat.from(context).notify(NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            // The permission was revoked since the check.
        }
    }

    /** False while only the recording service keeps the app running. */
    private fun isAppOnScreen(): Boolean {
        val process = ActivityManager.RunningAppProcessInfo()
        ActivityManager.getMyMemoryState(process)
        return process.importance <= ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND
    }

    private fun hasNotificationPermission(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED

    private fun builder(title: String, text: String): NotificationCompat.Builder {
        val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
        val contentIntent = launchIntent?.let {
            PendingIntent.getActivity(
                context,
                0,
                it,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
        return NotificationCompat.Builder(context, CHANNEL_ID)
            .setContentTitle(title)
            .setContentText(text)
            .setSmallIcon(R.drawable.ic_stat_recording)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .apply { contentIntent?.let { setContentIntent(it) } }
    }

    fun createChannel() {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (manager.getNotificationChannel(CHANNEL_ID) != null) {
            return
        }
        val channel = NotificationChannel(
            CHANNEL_ID,
            context.getString(R.string.activity_recording_channel_name),
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = context.getString(R.string.activity_recording_channel_description)
            setShowBadge(false)
        }
        manager.createNotificationChannel(channel)
    }

    /**
     * Tells the user a recording stopped, unless the app is on screen and
     * shows the error itself. Tapping it opens the app to resume.
     */
    fun postInterrupted() {
        if (isAppOnScreen() || !hasNotificationPermission()) {
            return
        }
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        try {
            createAlertChannel(manager)
            val openApp = PendingIntent.getActivity(
                context,
                0,
                Intent(context, MainActivity::class.java)
                    .setAction(Intent.ACTION_MAIN)
                    .addCategory(Intent.CATEGORY_LAUNCHER)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val notification = NotificationCompat.Builder(context, ALERT_CHANNEL_ID)
                .setContentTitle(context.getString(R.string.activity_recording_interrupted_title))
                .setContentText(context.getString(R.string.activity_recording_interrupted_text))
                .setSmallIcon(R.drawable.ic_stat_recording)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_STATUS)
                .setAutoCancel(true)
                .setContentIntent(openApp)
                .build()
            manager.notify(INTERRUPTED_NOTIFICATION_ID, notification)
        } catch (_: RuntimeException) {
            // Best effort: the failed session is persisted either way.
        }
    }

    fun cancelInterrupted() {
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        try {
            manager.cancel(INTERRUPTED_NOTIFICATION_ID)
        } catch (_: RuntimeException) {
            // Best effort.
        }
    }

    private fun createAlertChannel(manager: NotificationManager) {
        if (manager.getNotificationChannel(ALERT_CHANNEL_ID) != null) {
            return
        }
        val channel = NotificationChannel(
            ALERT_CHANNEL_ID,
            context.getString(R.string.activity_recording_alert_channel_name),
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = context.getString(R.string.activity_recording_alert_channel_description)
        }
        manager.createNotificationChannel(channel)
    }

    companion object {
        private const val CHANNEL_ID = "activity_recording"
        const val NOTIFICATION_ID = 4711
        private const val ALERT_CHANNEL_ID = "activity_recording_alerts"
        const val INTERRUPTED_NOTIFICATION_ID = 4712
    }
}
