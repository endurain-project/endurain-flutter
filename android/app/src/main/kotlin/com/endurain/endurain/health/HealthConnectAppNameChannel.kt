package com.endurain.endurain.health

import android.content.pm.PackageManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/**
 * Gives Dart the name of an app that wrote to Health Connect, which itself
 * gives only the package name. Mirrors `health_connect_app_name_channel.dart`.
 *
 * Android shows this app only the packages the manifest's `<queries>` match;
 * for any other, as for one no longer installed, the reply is null.
 *
 * Flutter calls the handler on the main thread; the name is in the other app's
 * resources, read on [ioDispatcher].
 */
class HealthConnectAppNameChannel(
    private val packageManager: PackageManager,
    private val scope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main),
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO,
) : MethodChannel.MethodCallHandler {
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
        val packageName = call.arguments as? String
        if (call.method != METHOD_GET_APP_NAME || packageName == null) {
            result.notImplemented()
            return
        }
        scope.launch {
            result.success(withContext(ioDispatcher) { appName(packageName) })
        }
    }

    private fun appName(packageName: String): String? = try {
        packageManager.getApplicationInfo(packageName, 0)
            .loadLabel(packageManager)
            .toString()
            // What Android returns for an app without a label.
            .takeIf { it != packageName }
    } catch (_: PackageManager.NameNotFoundException) {
        null
    }

    private companion object {
        const val CHANNEL_NAME = "endurain/health_connect_app_name"
        const val METHOD_GET_APP_NAME = "getAppName"
    }
}
