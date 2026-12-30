package com.endurain.endurain.health

import com.endurain.endurain.activity.SharedFixtures
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class HealthConnectAccessTest {
    private val fixture = SharedFixtures.load("health_access.json").getJSONObject("healthConnect")

    private var available = true
    private var granted = setOf<String>()
    private var grantedFails = false
    private var launchFails = false
    private var hasSkinTemperature = true
    private var featuresFail = false
    private val launches = mutableListOf<Set<String>>()

    private val channel = HealthConnectAccessChannel(
        isAvailable = { available },
        grantedPermissions = {
            if (grantedFails) throw IllegalStateException("binder died")
            granted
        },
        launchRequest = {
            if (launchFails) throw SecurityException("Health Connect missing")
            launches.add(it)
        },
        hasSkinTemperature = {
            if (featuresFail) throw IllegalStateException("binder died")
            hasSkinTemperature
        },
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Unconfined),
        ioDispatcher = Dispatchers.Unconfined,
    )

    private fun call(method: String): CapturingResult =
        CapturingResult().also { channel.onMethodCall(MethodCall(method, null), it) }

    private fun JSONObject.values(): Set<String> = keys().asSequence().map { getString(it) }.toSet()

    @Test
    fun channelContractMatchesTheSharedFixture() {
        val contract = fixture.getJSONObject("channel")

        assertEquals(contract.getString("name"), HealthConnectAccess.CHANNEL_NAME)
        assertEquals(contract.getString("methodRequest"), HealthConnectAccess.METHOD_REQUEST_PERMISSIONS)
        assertEquals(contract.getString("methodStatus"), HealthConnectAccess.METHOD_PERMISSION_STATUS)
        assertEquals(contract.getString("methodDailyRequest"), HealthConnectAccess.METHOD_REQUEST_DAILY_PERMISSIONS)
        assertEquals(contract.getString("methodDailyStatus"), HealthConnectAccess.METHOD_DAILY_PERMISSION_STATUS)
        assertEquals(contract.getString("keyRequested"), HealthConnectAccess.KEY_REQUESTED)
        assertEquals(contract.getString("keyGranted"), HealthConnectAccess.KEY_GRANTED)
        assertEquals(contract.getString("errorUnavailable"), HealthConnectAccess.ERROR_UNAVAILABLE)
        assertEquals(contract.getString("errorRequestInProgress"), HealthConnectAccess.ERROR_REQUEST_IN_PROGRESS)
    }

    @Test
    fun permissionSetsMatchTheSharedFixture() {
        assertEquals(fixture.getJSONObject("read").values(), HealthConnectAccess.READ.toSet())
        assertEquals(fixture.getJSONObject("write").values(), HealthConnectAccess.WRITE.toSet())
        assertEquals(fixture.getJSONObject("dailyRead").values(), HealthConnectAccess.DAILY_READ.toSet())
    }

    @Test
    fun theDailyRequestIsItsOwnAndReportsItsOwnSet() {
        val result = call("requestDailyPermissions")
        assertEquals(listOf(HealthConnectAccess.DAILY_READ.toSet()), launches)

        granted = setOf("android.permission.health.READ_STEPS")
        channel.onRequestFinished()

        val status = mapOf(
            "requested" to HealthConnectAccess.DAILY_READ,
            "granted" to listOf("android.permission.health.READ_STEPS"),
        )
        assertEquals(status, result.value)
        assertEquals(status, call("dailyPermissionStatus").value)
    }

    @Test
    fun theDailyRequestLeavesOutSkinTemperatureWhereHealthConnectLacksIt() {
        hasSkinTemperature = false
        val skinTemperature = fixture.getJSONObject("dailyRead").getString("skinTemperature")

        call("requestDailyPermissions")

        assertEquals(listOf(HealthConnectAccess.DAILY_READ.toSet() - skinTemperature), launches)
    }

    @Test
    fun theDailyRequestAndStatusFailWhenTheFeaturesCannotBeRead() {
        featuresFail = true
        assertEquals("UNAVAILABLE", call("dailyPermissionStatus").errorCode)
        assertEquals("UNAVAILABLE", call("requestDailyPermissions").errorCode)
        assertTrue(launches.isEmpty())

        featuresFail = false
        call("requestDailyPermissions")
        assertEquals(1, launches.size)
    }

    @Test
    fun theDailyRequestIsRejectedWhileTheWorkoutRequestIsShowing() {
        call("requestPermissions")

        assertEquals("REQUEST_IN_PROGRESS", call("requestDailyPermissions").errorCode)
        assertEquals(1, launches.size)
    }

    @Test
    fun theRequestAsksForEverythingHealthConnectLetsAnAppRequest() {
        // Health Connect ignores an app's request for route reading on every
        // version; the user grants it in Health Connect itself.
        val routes = fixture.getJSONObject("read").getString("workoutRoutes")
        val expected = fixture.getJSONObject("read").values() +
            fixture.getJSONObject("write").values() - routes

        assertEquals(expected, HealthConnectAccess.REQUESTED.toSet())
        assertEquals(HealthConnectAccess.REQUESTED.size, HealthConnectAccess.REQUESTED.toSet().size)
    }

    @Test
    fun statusRepliesTheRequestedAndEveryGrantedPermission() {
        granted = setOf(
            "android.permission.health.READ_EXERCISE",
            "android.permission.health.READ_EXERCISE_ROUTES",
            "android.permission.health.READ_HEALTH_DATA_HISTORY",
        )

        val result = call("permissionStatus")

        assertEquals(
            mapOf(
                "requested" to HealthConnectAccess.REQUESTED,
                "granted" to granted.toList(),
            ),
            result.value,
        )
        assertTrue(launches.isEmpty())
    }

    @Test
    fun statusFailsWhenHealthConnectIsUnavailable() {
        available = false

        assertEquals("UNAVAILABLE", call("permissionStatus").errorCode)
    }

    @Test
    fun statusFailsWhenTheGrantsCannotBeRead() {
        grantedFails = true

        assertEquals("UNAVAILABLE", call("permissionStatus").errorCode)
    }

    @Test
    fun requestLaunchesOnceAndRepliesTheStatusAfterTheUserAnswers() {
        val result = call("requestPermissions")
        assertEquals(listOf(HealthConnectAccess.REQUESTED.toSet()), launches)
        assertFalse(result.answered)

        granted = setOf("android.permission.health.WRITE_EXERCISE")
        channel.onRequestFinished()

        assertEquals(
            mapOf(
                "requested" to HealthConnectAccess.REQUESTED,
                "granted" to listOf("android.permission.health.WRITE_EXERCISE"),
            ),
            result.value,
        )
    }

    @Test
    fun aSecondRequestWhileOneIsShowingIsRejected() {
        val first = call("requestPermissions")

        val second = call("requestPermissions")

        assertEquals("REQUEST_IN_PROGRESS", second.errorCode)
        assertEquals(1, launches.size)

        channel.onRequestFinished()
        assertTrue(first.answered)
        call("requestPermissions")
        assertEquals(2, launches.size)
    }

    @Test
    fun requestFailsWhenHealthConnectIsUnavailable() {
        available = false

        assertEquals("UNAVAILABLE", call("requestPermissions").errorCode)
        assertTrue(launches.isEmpty())
    }

    @Test
    fun requestFailsWhenNoScreenCanAskAndAllowsTheNextOne() {
        launchFails = true
        assertEquals("UNAVAILABLE", call("requestPermissions").errorCode)

        launchFails = false
        call("requestPermissions")
        assertEquals(1, launches.size)
    }

    @Test
    fun aResultWithoutAPendingRequestIsIgnored() {
        channel.onRequestFinished()

        assertTrue(launches.isEmpty())
    }

    @Test
    fun unregisterDropsThePendingRequest() {
        val first = call("requestPermissions")

        channel.unregister()
        channel.onRequestFinished()

        assertFalse(first.answered)
        assertNull(first.value)
    }

    @Test
    fun rejectsUnknownMethods() {
        assertTrue(call("unknown").notImplemented)
    }

    private class CapturingResult : MethodChannel.Result {
        var value: Any? = null
        var errorCode: String? = null
        var notImplemented = false
        val answered get() = value != null || errorCode != null

        override fun success(result: Any?) {
            value = result
        }

        override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
            this.errorCode = errorCode
        }

        override fun notImplemented() {
            notImplemented = true
        }
    }
}
