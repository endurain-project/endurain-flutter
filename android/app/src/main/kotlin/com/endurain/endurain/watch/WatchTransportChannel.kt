package com.endurain.endurain.watch

import android.os.Handler
import android.os.Looper
import android.util.Log
import com.endurain.endurain.watchlink.HandoffFileStore
import com.endurain.endurain.watchlink.WatchAccount
import com.endurain.endurain.watchlink.WatchProtocol
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Serves the Dart `WatchTransportChannelContract` from a [WatchLink] and the
 * phone's durable inbox.
 *
 * Methods: `linkStatus`, `pendingHandoffs`, `acknowledgeHandoff`,
 * `discardHandoffs` and `publishSettings`, each with a `version` argument that
 * must match [WatchProtocol.PAYLOAD_VERSION].
 * Events: `linkStatusChanged` and `handoffAvailable`.
 */
class WatchTransportChannel(
    private val link: WatchLink,
    private val inbox: HandoffFileStore,
    private val executor: ExecutorService = Executors.newSingleThreadExecutor(),
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var eventSink: EventChannel.EventSink? = null
    private val handoffListener: () -> Unit = {
        mainHandler.post { send(mapOf("type" to "handoffAvailable")) }
    }

    fun register(messenger: BinaryMessenger) {
        methodChannel = MethodChannel(messenger, METHOD_CHANNEL).also { it.setMethodCallHandler(this) }
        eventChannel = EventChannel(messenger, EVENT_CHANNEL).also { it.setStreamHandler(this) }
        WatchHandoffEvents.listener = handoffListener
    }

    fun unregister() {
        // Only this channel's own listener: a newer engine may have replaced it.
        WatchHandoffEvents.clearListener(handoffListener)
        link.stopObserving()
        methodChannel?.setMethodCallHandler(null)
        eventChannel?.setStreamHandler(null)
        methodChannel = null
        eventChannel = null
        eventSink = null
        executor.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method !in KNOWN_METHODS) {
            result.notImplemented()
            return
        }
        val version = (call.argument<Any>("version") as? Number)?.toInt()
        if (version != WatchProtocol.PAYLOAD_VERSION) {
            result.error(ERROR_UNSUPPORTED_VERSION, "Unsupported watch transport version", null)
            return
        }
        when (call.method) {
            "linkStatus" -> runInBackground(result) { link.linkStatus() }
            "pendingHandoffs" ->
                runInBackground(result) {
                    link.pullPendingHandoffs(inbox)
                    // Dart reads the files itself, one at a time.
                    inbox.entries().map { it.file.path }
                }
            "discardHandoffs" ->
                runInBackground(result) {
                    // Stored or not, readable or not: the user deletes them all.
                    val stored = inbox.clear()
                    link.publishedSessionIds()?.let { published ->
                        (stored + published).distinct().forEach(link::acknowledge)
                    }
                    null
                }
            "publishSettings" -> {
                val enabled = call.argument<Any>(WatchProtocol.KEY_AUTO_PAUSE_ENABLED) as? Boolean
                val delaySeconds = (call.argument<Any>(WatchProtocol.KEY_AUTO_PAUSE_DELAY_SECONDS) as? Number)?.toInt()
                if (enabled == null || delaySeconds == null || delaySeconds < WatchProtocol.MIN_AUTO_PAUSE_DELAY_SECONDS) {
                    result.error(ERROR_INVALID_ARGUMENTS, "Missing or malformed auto-pause settings", null)
                    return
                }
                runInBackground(result) {
                    link.publishSettings(
                        WatchSettings(
                            autoPauseEnabled = enabled,
                            autoPauseDelaySeconds = delaySeconds,
                            measurementSystem =
                                WatchProtocol.knownMeasurementSystem(
                                    call.argument<Any>(WatchProtocol.KEY_MEASUREMENT_SYSTEM),
                                ),
                            splitIntervals = call.argument<Any>(WatchProtocol.KEY_SPLIT_INTERVALS) as? String,
                            favoriteActivityTypes =
                                call.argument<Any>(WatchProtocol.KEY_FAVORITE_ACTIVITY_TYPES) as? String,
                            account =
                                WatchAccount.of(
                                    call.argument<Any>(WatchProtocol.KEY_CONNECTION_ORIGIN),
                                    call.argument<Any>(WatchProtocol.KEY_CONNECTION_PROFILE_ID),
                                ),
                        ),
                    )
                    null
                }
            }
            else -> {
                val sessionId = call.argument<String>("sessionId")
                if (sessionId.isNullOrEmpty()) {
                    result.error(ERROR_INVALID_ARGUMENTS, "Missing sessionId", null)
                    return
                }
                runInBackground(result) {
                    inbox.remove(sessionId)
                    link.acknowledge(sessionId)
                    null
                }
            }
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        eventSink = events
        link.startObserving { status ->
            mainHandler.post { send(mapOf("type" to "linkStatusChanged", "linkStatus" to status)) }
        }
        executor.execute {
            val status = link.linkStatus()
            val hasPending = inbox.entries().isNotEmpty()
            mainHandler.post {
                send(mapOf("type" to "linkStatusChanged", "linkStatus" to status))
                if (hasPending) send(mapOf("type" to "handoffAvailable"))
            }
        }
    }

    override fun onCancel(arguments: Any?) {
        link.stopObserving()
        eventSink = null
    }

    private fun send(event: Map<String, Any?>) {
        eventSink?.success(event)
    }

    private fun runInBackground(result: MethodChannel.Result, work: () -> Any?) {
        executor.execute {
            try {
                val value = work()
                mainHandler.post { result.success(value) }
            } catch (error: Exception) {
                Log.w(TAG, "Watch transport call failed", error)
                mainHandler.post { result.error(ERROR_STORE_READ_FAILED, error.javaClass.simpleName, null) }
            }
        }
    }

    companion object {
        private const val TAG = "EndurainWatch"
        const val METHOD_CHANNEL = "endurain/watch_transport/methods"
        const val EVENT_CHANNEL = "endurain/watch_transport/events"
        const val ERROR_INVALID_ARGUMENTS = "invalid_arguments"
        const val ERROR_UNSUPPORTED_VERSION = "unsupported_version"
        const val ERROR_STORE_READ_FAILED = "store_read_failed"
        private val KNOWN_METHODS =
            setOf("linkStatus", "pendingHandoffs", "acknowledgeHandoff", "discardHandoffs", "publishSettings")
    }
}
