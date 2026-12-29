package com.endurain.endurain.activity

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.RejectedExecutionException

/**
 * Hosts the method/event channels that bridge the Dart
 * `NativeActivityRecorderChannel` to the native foreground recorder.
 *
 * Channel names, method names, and payload keys mirror
 * `NativeActivityRecorderChannelContract`. The methods that act on the stored
 * recording are [RecorderSessionCommands] and the speech methods
 * [RecorderSpeechCommands]; point batches and collection failures are emitted
 * by the service via [ActivityRecorderCoordinator].
 *
 * Threading: handlers that touch the store (every save ends in `fd.sync()`)
 * run in call order on a single I/O thread and reply on the main thread, so
 * disk latency never blocks the UI. Any failure they raise is replied as
 * `store_read_failed` rather than thrown. Handlers that only start speech or
 * ask for a permission stay on the main thread.
 */
class ActivityRecorderChannel(
    context: Context,
    private val notificationPermission: NotificationPermissionRequester? = null,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val appContext = context.applicationContext
    private val store = ActiveActivityStore.of(appContext)
    private val session = RecorderSessionCommands(appContext, store)
    private val speech = RecorderSpeechCommands(appContext)

    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var eventSink: EventChannel.EventSink? = null

    /** Whether this engine's Dart started a start-countdown warm-up it has not ended. */
    @Volatile
    private var warmUpBegun = false

    /** Store work runs off the main thread, in call order. */
    private val ioExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    fun register(messenger: BinaryMessenger) {
        methodChannel = MethodChannel(messenger, METHOD_CHANNEL).also {
            it.setMethodCallHandler(this)
        }
        eventChannel = EventChannel(messenger, EVENT_CHANNEL).also {
            it.setStreamHandler(this)
        }
    }

    fun unregister() {
        methodChannel?.setMethodCallHandler(null)
        eventChannel?.setStreamHandler(null)
        eventSink?.let(ActivityRecorderCoordinator::detach)
        eventSink = null
        methodChannel = null
        eventChannel = null
        // Dart can no longer end the countdown's warm-up, so end it here; it
        // is a no-op once a recording started from it.
        if (warmUpBegun) {
            warmUpBegun = false
            ActivityRecorderService.endWarmUp()
        }
        ActivityRecorderService.onFlutterGone()
        ioExecutor.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            METHOD_START -> offMain(result) { session.start(call, it) }
            METHOD_PAUSE -> offMain(result, session::pause)
            METHOD_RESUME -> offMain(result, session::resume)
            METHOD_STOP -> offMain(result, session::stop)
            METHOD_DISCARD -> offMain(result, session::discard)
            METHOD_DRAIN -> offMain(result) { session.drain(call, it) }
            METHOD_RECOVER -> offMain(result, session::recover)
            METHOD_MARK_LAP -> offMain(result) { session.markLap(call, it) }
            METHOD_UPDATE_AUTO_PAUSE -> offMain(result) { session.updateAutoPause(call, it) }
            METHOD_SPEAK_PREVIEW -> speech.speakPreview(call, result)
            METHOD_SPEAK_CUE -> speech.speakCue(call, result)
            METHOD_BEGIN_START_WARM_UP -> offMain(result) { handleBeginStartWarmUp(call, it) }
            METHOD_REQUEST_NOTIFICATION_PERMISSION -> handleRequestNotificationPermission(result)
            METHOD_UPDATE_LIVE_ACTIVITY -> handleUpdateLiveActivity(call, result)
            METHOD_END_START_WARM_UP -> {
                warmUpBegun = false
                ActivityRecorderService.endWarmUp()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /**
     * Runs [task] on the I/O thread with a reply that hops to the main thread.
     * An exception it leaves behind (a store that cannot be read or written)
     * becomes a typed `store_read_failed` reply; a reply already sent wins.
     */
    private fun offMain(result: MethodChannel.Result, task: (MethodChannel.Result) -> Unit) {
        val reply = MainThreadResult(result, mainHandler)
        try {
            ioExecutor.execute {
                try {
                    task(reply)
                } catch (_: Exception) {
                    reply.error(ERROR_STORE, "Unable to access the recording store", null)
                }
            }
        } catch (_: RejectedExecutionException) {
            // The channel was unregistered; its engine is going away.
            result.error(ERROR_STORE, "Recorder channel unregistered", null)
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        eventSink = events
        ActivityRecorderCoordinator.attach(events)
    }

    override fun onCancel(arguments: Any?) {
        eventSink?.let(ActivityRecorderCoordinator::detach)
        eventSink = null
    }

    /**
     * Starts the foreground service that keeps the app from being frozen
     * during the start countdown. Best effort: if Android refuses, the
     * countdown still runs while the app stays in the foreground.
     *
     * The optional `countdownSeconds` argument sizes the warm-up's safety
     * timeout; it is ignored when absent or not an integer.
     */
    private fun handleBeginStartWarmUp(call: MethodCall, result: MethodChannel.Result) {
        if (store.hasRecoverableData()) {
            result.success(null)
            return
        }
        if (RecorderLocationAccess.failure(appContext) != null) {
            // No `failed` event: no recording exists for Dart to fail.
            result.error(ERROR_SERVICE, "Precise location permission is not granted", null)
            return
        }
        try {
            ActivityRecorderService.beginWarmUp(appContext, countdownSecondsArgument(call))
            warmUpBegun = true
        } catch (_: RuntimeException) {
            // Started from the background or refused by the system.
        }
        result.success(null)
    }

    private fun countdownSecondsArgument(call: MethodCall): Long? {
        return when (val value = (call.arguments as? Map<*, *>)?.get(ARG_COUNTDOWN_SECONDS)) {
            is Int -> value.toLong()
            is Long -> value
            else -> null
        }
    }

    /**
     * Asks for the Android 13+ notification permission, which keeps the
     * recorder's foreground notification visible. Dart calls it right before
     * a recording or its start countdown begins, while the app is in front.
     * Replies whether the permission is granted afterwards; a "no" never
     * blocks recording, which runs without a visible notification.
     */
    private fun handleRequestNotificationPermission(result: MethodChannel.Result) {
        val requester = notificationPermission
        if (requester == null) {
            result.success(false)
            return
        }
        requester.request { granted -> result.success(granted) }
    }

    /** Shows Flutter's Live Activity content in the recording notification; the store is untouched. */
    private fun handleUpdateLiveActivity(call: MethodCall, result: MethodChannel.Result) {
        val metrics = RecordingNotificationMetrics.fromArguments(call.arguments as? Map<*, *>)
        if (!isSupportedVersion(call) || metrics == null) {
            result.error(ERROR_ARGS, "Invalid notification metrics", null)
            return
        }
        ActivityRecorderService.showMetrics(metrics)
        result.success(null)
    }

    companion object {
        const val PAYLOAD_VERSION = 12

        const val METHOD_CHANNEL = "endurain/activity_recorder/methods"
        const val EVENT_CHANNEL = "endurain/activity_recorder/events"

        const val METHOD_START = "start"
        const val METHOD_PAUSE = "pause"
        const val METHOD_RESUME = "resume"
        const val METHOD_STOP = "stop"
        const val METHOD_DISCARD = "discard"
        const val METHOD_DRAIN = "drain"
        const val METHOD_RECOVER = "recover"
        const val METHOD_SPEAK_PREVIEW = "speakAnnouncementPreview"
        const val METHOD_SPEAK_CUE = "speakCue"
        const val METHOD_BEGIN_START_WARM_UP = "beginStartWarmUp"
        const val METHOD_END_START_WARM_UP = "endStartWarmUp"
        const val METHOD_REQUEST_NOTIFICATION_PERMISSION = "requestNotificationPermission"
        const val METHOD_UPDATE_LIVE_ACTIVITY = "updateLiveActivity"
        const val METHOD_MARK_LAP = "markLap"
        const val METHOD_UPDATE_AUTO_PAUSE = "updateAutoPause"

        private const val ARG_COUNTDOWN_SECONDS = "countdownSeconds"

        internal const val ERROR_ARGS = "invalid_arguments"
        internal const val ERROR_STATE = "invalid_state"
        internal const val ERROR_SERVICE = "service_start_failed"
        internal const val ERROR_STORE = "store_read_failed"
        internal const val ERROR_STORE_WRITE = "store_write_failed"
        internal const val ERROR_VERSION = "unsupported_version"

        /** Whether [call] carries this payload version, or none. */
        internal fun isSupportedVersion(call: MethodCall): Boolean {
            val version = call.argument<Int>("version") ?: return true
            return version == PAYLOAD_VERSION
        }
    }
}
