package com.endurain.endurain.health

import android.content.Context
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.ExerciseSessionRecord
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.time.ZoneId
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/**
 * Saves the phone's recordings, and those of the Wear OS app, to Health
 * Connect for Dart. Asking for access is left to the `health` plugin; this
 * only writes, in one insert, so a recording is saved whole or not at all.
 */
class HealthWorkoutSaveChannel(private val context: Context) : MethodChannel.MethodCallHandler {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var channel: MethodChannel? = null

    fun register(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
    }

    fun unregister() {
        channel?.setMethodCallHandler(null)
        channel = null
        scope.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != METHOD_SAVE) {
            result.notImplemented()
            return
        }
        val payload = HealthWorkoutSavePayload.fromArguments(call.arguments)
        if (payload == null) {
            result.error(ERROR_INVALID_ARGUMENT, "Malformed workout payload", null)
            return
        }
        if (HealthConnectClient.getSdkStatus(context) != HealthConnectClient.SDK_AVAILABLE) {
            result.error(ERROR_NOT_SUPPORTED, null, null)
            return
        }
        scope.launch {
            try {
                withContext(Dispatchers.IO) { save(payload) }
                result.success(null)
            } catch (error: SecurityException) {
                result.error(ERROR_PERMISSION_DENIED, error.message, null)
            } catch (error: Exception) {
                result.error(ERROR_HEALTH, error.message, null)
            }
        }
    }

    private suspend fun save(payload: HealthWorkoutSavePayload) {
        val client = HealthConnectClient.getOrCreate(context)
        val granted = client.permissionController.getGrantedPermissions()
        if (WRITE_EXERCISE !in granted) {
            throw SecurityException("Writing exercise sessions is not allowed")
        }
        client.insertRecords(payload.records(ZoneId.systemDefault(), granted))
    }

    companion object {
        const val CHANNEL_NAME = "endurain/health_workout_save"
        const val METHOD_SAVE = "saveWorkout"

        /** The codes `HealthKitErrorCode` uses on iOS, which Dart maps. */
        const val ERROR_PERMISSION_DENIED = "PERMISSION_DENIED"
        const val ERROR_NOT_SUPPORTED = "NOT_SUPPORTED"
        const val ERROR_HEALTH = "HEALTH_ERROR"
        const val ERROR_INVALID_ARGUMENT = "INVALID_ARGUMENT"

        private val WRITE_EXERCISE = HealthPermission.getWritePermission(ExerciseSessionRecord::class)
    }
}
