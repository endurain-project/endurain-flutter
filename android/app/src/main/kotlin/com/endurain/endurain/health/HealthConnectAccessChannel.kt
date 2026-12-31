package com.endurain.endurain.health

import android.content.Context
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.HealthConnectFeatures
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.coroutines.cancellation.CancellationException
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/**
 * Makes the app's Health Connect access requests for Dart, one for workouts
 * and one for daily health data, and reports which health permissions the app
 * holds (contract in [HealthConnectAccess]).
 *
 * `permissionStatus` and `dailyPermissionStatus` reply `{requested, granted}`:
 * the permissions that request asks for and every health permission granted to
 * the app. `requestPermissions` and `requestDailyPermissions` show Health
 * Connect's permission screen through [launchRequest] and, once the activity
 * hands its answer to [onRequestFinished], reply the same map read afresh, so
 * grants made earlier or elsewhere count too. Only one request shows at a time.
 *
 * Flutter calls the handler, and [onRequestFinished] must be called, on the
 * main thread; reading the grants (an IPC call) runs on [ioDispatcher].
 */
class HealthConnectAccessChannel(
    private val isAvailable: () -> Boolean,
    private val grantedPermissions: suspend () -> Set<String>,
    /** Shows the permission screen; throws when no activity can show it. */
    private val launchRequest: (Set<String>) -> Unit,
    /** Whether this Health Connect has skin temperature records. */
    private val hasSkinTemperature: () -> Boolean,
    private val scope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main),
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO,
) : MethodChannel.MethodCallHandler {
    constructor(context: Context, launchRequest: (Set<String>) -> Unit) : this(
        isAvailable = {
            HealthConnectClient.getSdkStatus(context) == HealthConnectClient.SDK_AVAILABLE
        },
        grantedPermissions = {
            HealthConnectClient.getOrCreate(context).permissionController.getGrantedPermissions()
        },
        launchRequest = launchRequest,
        hasSkinTemperature = {
            HealthConnectClient.getOrCreate(context).features.getFeatureStatus(
                HealthConnectFeatures.FEATURE_SKIN_TEMPERATURE,
            ) == HealthConnectFeatures.FEATURE_STATUS_AVAILABLE
        },
    )

    private var channel: MethodChannel? = null

    /** The request waiting for the permission screen's answer. */
    private var pendingRequest: PendingRequest? = null

    private class PendingRequest(val requested: List<String>, val result: MethodChannel.Result)

    fun register(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, HealthConnectAccess.CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
    }

    /** Detaches from the engine; its Dart can no longer receive a pending answer. */
    fun unregister() {
        channel?.setMethodCallHandler(null)
        channel = null
        pendingRequest = null
        scope.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            HealthConnectAccess.METHOD_PERMISSION_STATUS ->
                replyStatus(result) { HealthConnectAccess.REQUESTED }
            HealthConnectAccess.METHOD_REQUEST_PERMISSIONS ->
                request(result) { HealthConnectAccess.REQUESTED }
            HealthConnectAccess.METHOD_DAILY_PERMISSION_STATUS ->
                replyStatus(result, ::dailyRequested)
            HealthConnectAccess.METHOD_REQUEST_DAILY_PERMISSIONS ->
                request(result, ::dailyRequested)
            else -> result.notImplemented()
        }
    }

    /** Called with the permission screen's answer; replies to the waiting request. */
    fun onRequestFinished() {
        val pending = pendingRequest ?: return
        pendingRequest = null
        replyStatus(pending.result) { pending.requested }
    }

    private fun dailyRequested() = HealthConnectAccess.dailyRequested(hasSkinTemperature())

    /** Reads [requested] only once Health Connect is known to be available. */
    private fun request(result: MethodChannel.Result, requested: () -> List<String>) {
        if (pendingRequest != null) {
            result.error(HealthConnectAccess.ERROR_REQUEST_IN_PROGRESS, null, null)
            return
        }
        if (!isAvailable()) {
            result.unavailable("Health Connect is not available")
            return
        }
        try {
            val permissions = requested()
            pendingRequest = PendingRequest(permissions, result)
            launchRequest(permissions.toSet())
        } catch (error: RuntimeException) {
            // The activity is gone, or Health Connect could not be reached or
            // refused the request intent (missing or not signed as expected).
            pendingRequest = null
            result.unavailable(error.message)
        }
    }

    private fun replyStatus(result: MethodChannel.Result, requested: () -> List<String>) {
        if (!isAvailable()) {
            result.unavailable("Health Connect is not available")
            return
        }
        scope.launch {
            val status = try {
                withContext(ioDispatcher) {
                    mapOf(
                        HealthConnectAccess.KEY_REQUESTED to requested(),
                        HealthConnectAccess.KEY_GRANTED to grantedPermissions().toList(),
                    )
                }
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                // Health Connect could not be reached (e.g. it was updated or
                // stopped mid-call).
                result.unavailable(error.message)
                return@launch
            }
            result.success(status)
        }
    }

    private fun MethodChannel.Result.unavailable(message: String?) =
        error(HealthConnectAccess.ERROR_UNAVAILABLE, message, null)
}
