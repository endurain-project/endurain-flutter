package com.endurain.endurain.activity

import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.IBinder
import android.util.Log
import androidx.annotation.VisibleForTesting
import androidx.core.content.ContextCompat

/**
 * Foreground service that keeps the app recording in the background and hands
 * every command to the [ActivityRecorder] it runs.
 *
 * Threading: every command and every location fix runs on the dedicated
 * [RecorderWorker] thread (started in [onCreate], quit in [onDestroy]), which
 * therefore owns the recorder's state and keeps fixes and commands strictly
 * ordered. The main thread only enters through [onStartCommand] / the static
 * API (both just post to the worker) and receives Flutter callbacks via
 * [ActivityRecorderCoordinator], which hops back to it.
 */
class ActivityRecorderService : Service() {
    private lateinit var worker: RecorderWorker
    private lateinit var recorder: ActivityRecorder

    override fun onCreate() {
        super.onCreate()
        worker = RecorderWorker.create()
        recorder = ActivityRecorder(this, worker)
        activeInstance = this
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        worker.run { dispatch(intent) }
        return START_STICKY
    }

    private fun dispatch(intent: Intent?) {
        when (intent?.action) {
            ACTION_START -> recorder.start(intent.getStringExtra(EXTRA_TITLE), intent.getStringExtra(EXTRA_TEXT))
            ACTION_WARM_UP -> recorder.beginWarmUp(intent)
            ACTION_RESUME -> recorder.resume()
            ACTION_PAUSE -> recorder.pause()
            ACTION_STOP -> recorder.stop()
            ACTION_RECONNECT -> recorder.restart(rebaseTime = false)
            else -> recorder.restart()
        }
    }

    /** Swiping the app away ends a countdown's warm-up; a recording keeps running. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        worker.run { recorder.endWarmUp() }
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        if (activeInstance === this) {
            activeInstance = null
        }
        // Torn down on the worker, after any command already queued, then the
        // thread ends; the release of the wake lock and listeners must not
        // race a fix in flight.
        worker.run { recorder.tearDown() }
        worker.quitWhenIdle()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        private const val TAG = "ActivityRecorderService"

        @Volatile
        private var activeInstance: ActivityRecorderService? = null

        const val ACTION_START = "com.endurain.endurain.activity.action.START"
        const val ACTION_PAUSE = "com.endurain.endurain.activity.action.PAUSE"
        const val ACTION_RESUME = "com.endurain.endurain.activity.action.RESUME"
        const val ACTION_STOP = "com.endurain.endurain.activity.action.STOP"
        const val ACTION_WARM_UP = "com.endurain.endurain.activity.action.WARM_UP"
        @VisibleForTesting
        internal const val ACTION_RECONNECT = "com.endurain.endurain.activity.action.RECONNECT"

        const val EXTRA_TITLE = "title"
        const val EXTRA_TEXT = "text"

        /** Full length of the start countdown, in seconds (a `Long` extra). */
        const val EXTRA_COUNTDOWN_SECONDS = "countdownSeconds"

        private fun baseIntent(context: Context, action: String): Intent {
            return Intent(context, ActivityRecorderService::class.java).setAction(action)
        }

        /** Pauses collection in the running service, if any (see `recover`). */
        internal fun pauseActiveInstance() {
            activeInstance?.let { service -> service.worker.run { service.recorder.pause() } }
        }

        /** Whether the running service is already collecting [sessionId]. */
        internal fun isCollecting(sessionId: String): Boolean =
            activeInstance?.recorder?.collectingSessionId == sessionId

        /**
         * Asks the service to reattach to the stored session. May throw a
         * [RuntimeException] when Android refuses the foreground start.
         */
        internal fun reconnect(context: Context) {
            ContextCompat.startForegroundService(context, baseIntent(context, ACTION_RECONNECT))
        }

        fun start(context: Context, title: String?, text: String?) {
            val warm = activeInstance
            if (warm != null && warm.recorder.isWarmingUp) {
                // The countdown's service is already in the foreground with
                // location access: start recording in it, even if the app is
                // in the background by now. Posted so the channel reports the
                // start before the first point, as with a normal start.
                warm.worker.handler.post { warm.recorder.start(title, text) }
                return
            }
            val intent = baseIntent(context, ACTION_START)
            title?.let { intent.putExtra(EXTRA_TITLE, it) }
            text?.let { intent.putExtra(EXTRA_TEXT, it) }
            ContextCompat.startForegroundService(context, intent)
        }

        /**
         * Starts the start-countdown warm-up; see [StartWarmUp].
         * [countdownSeconds] sizes its safety timeout; null when unknown.
         */
        fun beginWarmUp(context: Context, countdownSeconds: Long? = null) {
            val intent = baseIntent(context, ACTION_WARM_UP)
            countdownSeconds?.let { intent.putExtra(EXTRA_COUNTDOWN_SECONDS, it) }
            ContextCompat.startForegroundService(context, intent)
        }

        /**
         * Speaks lap [lap], which a Lap press closed at [elapsedSeconds], in
         * the running recording, if any (see [RecorderAnnouncementDriver.onLap]).
         */
        internal fun announceLap(lap: Int, elapsedSeconds: Int) {
            activeInstance?.let { service -> service.worker.run { service.recorder.announceLap(lap, elapsedSeconds) } }
        }

        /**
         * Applies the stored auto-pause setting in the running recording, if
         * any (see [ActivityRecorder.autoPauseChanged]).
         */
        internal fun autoPauseChanged(resumed: Boolean) {
            activeInstance?.let { service -> service.worker.run { service.recorder.autoPauseChanged(resumed) } }
        }

        /** Shows [metrics] in the notification of the running recording, if any. */
        internal fun showMetrics(metrics: RecordingNotificationMetrics) {
            activeInstance?.let { service -> service.worker.run { service.recorder.showMetrics(metrics) } }
        }

        /** The engine that sent the metrics is gone, so the running recording's notification goes on alone. */
        internal fun onFlutterGone() {
            activeInstance?.let { service -> service.worker.run { service.recorder.onFlutterGone() } }
        }

        /** Ends the warm-up, unless a recording started from it. */
        fun endWarmUp() {
            activeInstance?.let { service -> service.worker.run { service.recorder.endWarmUp() } }
        }

        /**
         * Pauses collection. Always delivered, even before the service's
         * onCreate ran: a pause sent right after [start] must not be dropped.
         */
        fun pause(context: Context) {
            sendToRunningService(context, ACTION_PAUSE)
        }

        fun resume(context: Context) {
            ContextCompat.startForegroundService(
                context,
                baseIntent(context, ACTION_RESUME),
            )
        }

        /** Stops the service; delivered like [pause]. */
        fun stop(context: Context) {
            sendToRunningService(context, ACTION_STOP)
        }

        // No activeInstance check: it is set in onCreate, so a pause or stop
        // sent right after start() would be lost. Starting the service just to
        // stop it is harmless, and from the background it is refused below.
        private fun sendToRunningService(context: Context, action: String) {
            try {
                context.startService(baseIntent(context, action))
            } catch (error: IllegalStateException) {
                // Includes ForegroundServiceStartNotAllowedException: the app is
                // in the background and the service is no longer startable.
                Log.w(TAG, "Could not deliver $action to the recorder service", error)
            }
        }
    }
}
