package com.endurain.endurain

import com.endurain.endurain.activity.SharedFixtures
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import java.security.KeyStoreException
import java.security.cert.Certificate
import java.security.cert.CertificateFactory
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Runnable
import kotlinx.coroutines.SupervisorJob
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import kotlin.coroutines.CoroutineContext

class UserCertificatesChannelTest {
    private val fixture = SharedFixtures.load("private_certificate_authority.json")
    private val installed = fixture.getString("caCertificate")
    private val store = KeyStore.getInstance(KeyStore.getDefaultType()).apply { load(null) }

    /** Android's own certificates are in the same store, under `system:`. */
    @Test
    fun returnsOnlyTheCertificatesTheUserInstalled() {
        store.setCertificateEntry("user:5ed36f99.0", certificate(installed))
        store.setCertificateEntry("system:00673b5b.0", certificate(fixture.getString("serverCertificate")))

        assertEquals(listOf(installed), read().value)
    }

    @Test
    fun returnsNothingWhenTheUserInstalledNone() {
        assertEquals(emptyList<String>(), read().value)
    }

    @Test
    fun readsTheStoreOffTheMainThread() {
        val io = HeldDispatcher()
        val result = read(io)
        assertNull(result.value)

        io.runHeld()

        assertEquals(emptyList<String>(), result.value)
    }

    @Test
    fun reportsAStoreThatCannotBeRead() {
        val result = CapturingResult()
        channel { throw KeyStoreException("Unavailable") }
            .onMethodCall(MethodCall("getUserCertificates", null), result)

        assertEquals("unavailable", result.errorCode)
    }

    @Test
    fun rejectsUnknownMethods() {
        val result = CapturingResult()
        channel { store }.onMethodCall(MethodCall("unknown", null), result)

        assertTrue(result.notImplemented)
    }

    private fun read(io: CoroutineDispatcher = Dispatchers.Unconfined) = CapturingResult().also {
        channel(io) { store }.onMethodCall(MethodCall("getUserCertificates", null), it)
    }

    private fun channel(io: CoroutineDispatcher = Dispatchers.Unconfined, openStore: () -> KeyStore) =
        UserCertificatesChannel(
            openStore = openStore,
            scope = CoroutineScope(SupervisorJob() + Dispatchers.Unconfined),
            ioDispatcher = io,
        )

    private fun certificate(pem: String): Certificate =
        CertificateFactory.getInstance("X.509").generateCertificate(pem.byteInputStream())

    /** Keeps the work it is given until [runHeld]. */
    private class HeldDispatcher : CoroutineDispatcher() {
        private val held = mutableListOf<Runnable>()

        override fun dispatch(context: CoroutineContext, block: Runnable) {
            held.add(block)
        }

        fun runHeld() = held.toList().forEach(Runnable::run)
    }

    private class CapturingResult : MethodChannel.Result {
        var value: Any? = null
        var errorCode: String? = null
        var notImplemented = false

        override fun success(result: Any?) {
            value = result
        }

        override fun error(code: String, message: String?, details: Any?) {
            errorCode = code
        }

        override fun notImplemented() {
            notImplemented = true
        }
    }
}
