package com.endurain.endurain

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import java.security.cert.Certificate
import java.util.Base64
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/**
 * Gives Dart the certificate authorities the user installed in Android's
 * settings, which its own networking does not see. Mirrors
 * `user_certificate_service.dart`. Reading them needs no permission.
 *
 * Every engine that reaches the server registers it. Flutter calls the handler
 * on the main thread; the certificates are files, read on [ioDispatcher].
 */
class UserCertificatesChannel(
    private val openStore: () -> KeyStore = ::openAndroidStore,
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
        if (call.method != METHOD_GET_USER_CERTIFICATES) {
            result.notImplemented()
            return
        }
        scope.launch {
            try {
                result.success(withContext(ioDispatcher) { readUserCertificates() })
            } catch (error: Exception) {
                result.error(ERROR_UNAVAILABLE, error.message, null)
            }
        }
    }

    private fun readUserCertificates(): List<String> {
        val store = openStore()
        return store.aliases().toList()
            .filter { it.startsWith(USER_ALIAS_PREFIX) }
            // Null when the user removes it meanwhile.
            .mapNotNull(store::getCertificate)
            .map(::toPem)
    }

    companion object {
        const val CHANNEL_NAME = "endurain/user_certificates"
        private const val METHOD_GET_USER_CERTIFICATES = "getUserCertificates"
        private const val ERROR_UNAVAILABLE = "unavailable"

        private const val ANDROID_STORE = "AndroidCAStore"

        /** The store names the system's own authorities `system:` instead. */
        private const val USER_ALIAS_PREFIX = "user:"

        private const val PEM_LINE_LENGTH = 64

        private fun openAndroidStore(): KeyStore =
            KeyStore.getInstance(ANDROID_STORE).apply { load(null) }

        private fun toPem(certificate: Certificate): String {
            val body = Base64.getMimeEncoder(PEM_LINE_LENGTH, "\n".toByteArray())
                .encodeToString(certificate.encoded)
            return "-----BEGIN CERTIFICATE-----\n$body\n-----END CERTIFICATE-----\n"
        }
    }
}
