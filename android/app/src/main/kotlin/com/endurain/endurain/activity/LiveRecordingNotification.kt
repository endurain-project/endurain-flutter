package com.endurain.endurain.activity

import android.os.Handler
import android.os.SystemClock
import android.util.Log

/**
 * Keeps the recording notification showing the distance and pace or speed.
 *
 * While Flutter runs it sends them, formatted, with [show]. Once its engine is
 * gone, for example because the app was swiped away, [onFlutterGone] counts
 * the stored points and every later one goes on from there, until Flutter is
 * back and sends its own again. Used only on [handler]'s thread, the recorder
 * thread.
 */
internal class LiveRecordingNotification(
    private val store: ActiveActivityStore,
    private val notifications: RecorderNotifications,
    private val foreground: ForegroundServiceCompat,
    private val handler: Handler,
) {
    /** What Flutter last sent. */
    private var metrics: RecordingNotificationMetrics? = null

    /** Counts the recording while Flutter is gone; null while it runs. */
    private var meter: RecordingTrackMeter? = null

    /** When the last point was stored, unless the recording was paused since. */
    private var lastPointAtMillis: Long? = null

    private val speedTimeout = Runnable { refresh(store.loadSession()) }

    /** Forgets the recording, so nothing is shown for it any more. */
    fun reset() {
        metrics = null
        lastPointAtMillis = null
        stopCounting()
    }

    /** Shows [metrics] from Flutter while their recording is the stored one. */
    fun show(metrics: RecordingNotificationMetrics) {
        val session = store.loadSession()
        if (session?.localSessionId != metrics.localSessionId) {
            return
        }
        this.metrics = metrics
        stopCounting()
        refresh(session)
    }

    /** Takes over from Flutter, whose engine is gone. */
    fun onFlutterGone() {
        val sent = metrics ?: return
        try {
            meter = countStoredPoints(sent.format)
        } catch (error: Exception) {
            // Better no value than one that never changes again.
            Log.w(TAG, "Could not count the recorded points", error)
            metrics = sent.copy(
                distanceValue = RecordingMetricsFormat.PLACEHOLDER,
                speedValue = RecordingMetricsFormat.PLACEHOLDER,
            )
        }
        refresh(store.loadSession())
    }

    /** Counts [point], which was just stored. */
    fun onPointStored(point: RecordedActivityPointData) {
        lastPointAtMillis = SystemClock.elapsedRealtime()
        val meter = meter ?: return
        meter.add(point)
        refresh(store.loadSession())
    }

    /**
     * Redraws the notification for [session] once Flutter sent its metrics; only in the
     * foreground, so a notification removed by a stop never comes back.
     */
    fun refresh(session: ActiveActivitySessionData?) {
        if (session?.status != ActiveActivitySessionData.STATUS_RECORDING) {
            lastPointAtMillis = null
        }
        val metrics = metrics ?: return
        if (session == null || !session.isActive || session.localSessionId != metrics.localSessionId ||
            !foreground.inForeground
        ) {
            return
        }
        notifications.showLive(meter?.let { counted(metrics, it) } ?: metrics, session)
    }

    /** [metrics] with the values of [meter]; the speed only while points arrive, as on the recording screen. */
    private fun counted(
        metrics: RecordingNotificationMetrics,
        meter: RecordingTrackMeter,
    ): RecordingNotificationMetrics {
        handler.removeCallbacks(speedTimeout)
        val speedMillisLeft = lastPointAtMillis?.let { it + SPEED_TIMEOUT_MILLIS - SystemClock.elapsedRealtime() } ?: 0
        if (speedMillisLeft > 0) {
            handler.postDelayed(speedTimeout, speedMillisLeft)
        }
        return metrics.copy(
            distanceValue = metrics.format.distance(meter.distanceMeters),
            speedValue = metrics.format.paceOrSpeed(meter.speedMetersPerSecond.takeIf { speedMillisLeft > 0 }),
        )
    }

    private fun countStoredPoints(format: RecordingMetricsFormat): RecordingTrackMeter {
        val meter = RecordingTrackMeter(format.maxSpeedMetersPerSecond)
        var offset = 0
        do {
            val page = store.readPoints(offset, PAGE_SIZE)
            page.forEach(meter::add)
            offset += page.size
        } while (page.size == PAGE_SIZE)
        return meter
    }

    private fun stopCounting() {
        meter = null
        handler.removeCallbacks(speedTimeout)
    }

    private companion object {
        const val TAG = "RecordingNotification"

        /** Points read at a time, so a long recording is never held in memory. */
        const val PAGE_SIZE = 500

        /** How long a speed shows without a new point, as in the Dart `ActivityRecordingState`. */
        const val SPEED_TIMEOUT_MILLIS = 10_000L
    }
}
