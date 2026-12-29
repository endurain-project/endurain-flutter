package com.endurain.endurain.health

import android.app.Application
import com.endurain.endurain.UserCertificatesChannel
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.FlutterException
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.StandardMethodCodec
import java.nio.ByteBuffer
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

// On SDK 33 Health Connect is an app of its own, which is missing here, so the
// access channel answers at once that it is unavailable.
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33], application = Application::class)
class HealthBackgroundSyncRunnerTest {
    private val messenger = HandlingMessenger()
    private val finished = mutableListOf<Boolean>()

    private fun register() =
        HealthBackgroundSyncRunner.registerHeadlessChannels(
            RuntimeEnvironment.getApplication(),
            messenger,
        ) { finished.add(it) }

    // The import first reads which access it has. Dart gets no answer from a
    // channel nobody registered, and the import then fails.
    @Test
    fun aHeadlessImportCanReadTheHealthAccess() {
        register()

        val reply = messenger.call(HealthConnectAccess.CHANNEL_NAME, HealthConnectAccess.METHOD_PERMISSION_STATUS)

        assertNotNull("No answer on the access channel", reply)
        val error = assertThrows(FlutterException::class.java) {
            StandardMethodCodec.INSTANCE.decodeEnvelope(reply!!)
        }
        assertEquals(HealthConnectAccess.ERROR_UNAVAILABLE, error.code)
    }

    @Test
    fun aHeadlessImportReportsThatItFinished() {
        register()

        messenger.call(
            HealthBackgroundSyncChannel.CHANNEL_NAME,
            HealthBackgroundSyncChannel.METHOD_REPORT_FINISHED,
            mapOf(HealthBackgroundSyncChannel.ARG_SUCCEEDED to true),
        )

        assertEquals(listOf(true), finished)
    }

    // The import uploads to the server, whose certificate authority may be one
    // the user installed.
    @Test
    fun aHeadlessImportCanReadTheInstalledCertificates() {
        register()

        assertTrue(messenger.handles(UserCertificatesChannel.CHANNEL_NAME))
    }

    /** Delivers calls to the registered handlers, as the engine does for Dart. */
    private class HandlingMessenger : BinaryMessenger {
        private val handlers = mutableMapOf<String, BinaryMessenger.BinaryMessageHandler>()

        fun handles(channel: String) = channel in handlers

        /** The encoded answer, or null when no channel answers [method]. */
        fun call(channel: String, method: String, arguments: Any? = null): ByteBuffer? {
            val message = StandardMethodCodec.INSTANCE.encodeMethodCall(MethodCall(method, arguments))
            message.rewind()
            var answer: ByteBuffer? = null
            handlers[channel]?.onMessage(message) { reply ->
                reply?.rewind()
                answer = reply
            }
            return answer
        }

        override fun send(channel: String, message: ByteBuffer?) = Unit

        override fun send(
            channel: String,
            message: ByteBuffer?,
            callback: BinaryMessenger.BinaryReply?,
        ) = Unit

        override fun setMessageHandler(
            channel: String,
            handler: BinaryMessenger.BinaryMessageHandler?,
        ) {
            if (handler == null) handlers.remove(channel) else handlers[channel] = handler
        }
    }
}
