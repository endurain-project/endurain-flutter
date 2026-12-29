package com.endurain.endurain.health

import android.app.Application
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Runnable
import kotlinx.coroutines.SupervisorJob
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import kotlin.coroutines.CoroutineContext

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class HealthConnectAppNameChannelTest {
    private val packageManager: PackageManager =
        RuntimeEnvironment.getApplication().packageManager

    @Test
    fun returnsTheNameOfTheApp() {
        install("com.sec.android.app.shealth", "Samsung Health")

        assertEquals("Samsung Health", nameOf("com.sec.android.app.shealth").value)
    }

    /** Android answers the same for an app it hides from this one. */
    @Test
    fun returnsNothingForAnAppThatIsNotThere() {
        val result = nameOf("com.example.missing")

        assertTrue(result.answered)
        assertNull(result.value)
    }

    @Test
    fun returnsNothingForAnAppWithoutAName() {
        install("com.example.unnamed", null)

        val result = nameOf("com.example.unnamed")

        assertTrue(result.answered)
        assertNull(result.value)
    }

    @Test
    fun readsTheNameOffTheMainThread() {
        install("com.sec.android.app.shealth", "Samsung Health")
        val io = HeldDispatcher()
        val result = nameOf("com.sec.android.app.shealth", io)
        assertFalse(result.answered)

        io.runHeld()

        assertEquals("Samsung Health", result.value)
    }

    @Test
    fun rejectsUnknownMethods() {
        val result = CapturingResult()
        channel(Dispatchers.Unconfined).onMethodCall(MethodCall("unknown", "com.example"), result)

        assertTrue(result.notImplemented)
    }

    private fun install(name: String, label: String?) {
        shadowOf(packageManager).installPackage(
            PackageInfo().apply {
                packageName = name
                applicationInfo = ApplicationInfo().apply {
                    packageName = name
                    nonLocalizedLabel = label
                }
            },
        )
    }

    private fun nameOf(packageName: String, io: CoroutineDispatcher = Dispatchers.Unconfined) =
        CapturingResult().also {
            channel(io).onMethodCall(MethodCall("getAppName", packageName), it)
        }

    private fun channel(io: CoroutineDispatcher) = HealthConnectAppNameChannel(
        packageManager = packageManager,
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Unconfined),
        ioDispatcher = io,
    )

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
        var answered = false
        var notImplemented = false

        override fun success(result: Any?) {
            value = result
            answered = true
        }

        override fun error(code: String, message: String?, details: Any?) = Unit

        override fun notImplemented() {
            notImplemented = true
        }
    }
}
