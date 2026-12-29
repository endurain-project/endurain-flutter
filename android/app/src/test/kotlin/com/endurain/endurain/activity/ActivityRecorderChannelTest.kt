package com.endurain.endurain.activity

import android.Manifest
import android.app.Application
import android.content.Context
import android.content.ContextWrapper
import android.content.Intent
import android.location.LocationManager
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.nio.ByteBuffer
import java.util.Date
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class ActivityRecorderChannelTest {
    private lateinit var application: Application
    private lateinit var store: ActiveActivityStore
    private val channels = mutableListOf<ActivityRecorderChannel>()

    @Before
    fun setUp() {
        application = RuntimeEnvironment.getApplication()
        shadowOf(application).grantPermissions(
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        )
        val locations = application.getSystemService(Context.LOCATION_SERVICE) as LocationManager
        shadowOf(locations).setProviderEnabled(LocationManager.GPS_PROVIDER, true)
        store = ActiveActivityStore.of(application)
        store.clear()
        RecorderWorker.looperOverride = Looper.getMainLooper()
    }

    @After
    fun tearDown() {
        channels.forEach { it.unregister() }
        channels.clear()
        ActivityRecorderCoordinator.detachAll()
        store.clear()
        RecorderWorker.looperOverride = null
    }

    private fun channel(): ActivityRecorderChannel =
        ActivityRecorderChannel(application).also {
            it.register(NoopMessenger())
            channels.add(it)
        }

    @Test
    fun anOlderEnginesCancelDoesNotDetachTheNewerEnginesSink() {
        val older = channel()
        val newer = channel()
        val olderEvents = RecordingSink()
        val newerEvents = RecordingSink()
        older.onListen(null, olderEvents)
        newer.onListen(null, newerEvents)

        older.onCancel(null)
        older.unregister()
        ActivityRecorderCoordinator.emitFailed(ActivityRecorderCoordinator.REASON_PERMISSION_LOST)
        shadowOf(Looper.getMainLooper()).idle()

        assertEquals(1, newerEvents.events.size)
        assertTrue(olderEvents.events.isEmpty())

        newer.onCancel(null)
        ActivityRecorderCoordinator.emitFailed(ActivityRecorderCoordinator.REASON_PERMISSION_LOST)
        shadowOf(Looper.getMainLooper()).idle()
        assertEquals(1, newerEvents.events.size)
    }

    @Test
    fun drainSkipsPointsBeforeTheOffsetAndRepliesOnTheMainThread() {
        store.saveSession(pausedSession())
        store.appendPoints(pausedSession().localSessionId, (0 until 3).map { index ->
            RecordedActivityPointData(
                timestamp = IsoTime.format(Date(1_700_000_000_000L + index * 1000L)),
                latitude = 41.0,
                longitude = -8.0,
                segmentIndex = index,
            )
        })
        val result = CapturingResult()

        channel().callAndWait(
            MethodCall(
                "drain",
                mapOf("version" to ActivityRecorderChannel.PAYLOAD_VERSION, "sinceOffset" to 1, "limit" to 1),
            ),
            result,
        )
        repeat(200) {
            if (result.done) return@repeat
            Thread.sleep(10)
            shadowOf(Looper.getMainLooper()).idle()
        }

        assertTrue(result.done)
        assertEquals(Looper.getMainLooper().thread, result.thread)
        @Suppress("UNCHECKED_CAST")
        val points = result.value as List<Map<String, Any?>>
        assertEquals(listOf(1), points.map { it["seg"] })
    }

    @Test
    fun drainRejectsAMissingLimitAndAnOtherPayloadVersion() {
        for (arguments in listOf(
            mapOf("version" to ActivityRecorderChannel.PAYLOAD_VERSION, "sinceOffset" to 0),
            mapOf("version" to ActivityRecorderChannel.PAYLOAD_VERSION - 1, "sinceOffset" to 0, "limit" to 10),
        )) {
            val result = CapturingResult()
            channel().callAndWait(MethodCall("drain", arguments), result)
            repeat(200) {
                if (result.done) return@repeat
                Thread.sleep(10)
                shadowOf(Looper.getMainLooper()).idle()
            }
            assertTrue(result.done)
            assertNotNull(result.errorCode)
        }
    }

    @Test
    fun unregisteringEndsAWarmUpThisEngineBegan() {
        val channel = channel()
        channel.callAndWait(MethodCall("beginStartWarmUp", null), CapturingResult())
        val controller = Robolectric.buildService(ActivityRecorderService::class.java).create()
        controller.get().onStartCommand(shadowOf(application).nextStartedService, 0, 1)
        assertFalse(shadowOf(controller.get()).isStoppedBySelf)

        channel.unregister()

        assertTrue(shadowOf(controller.get()).isStoppedBySelf)
        controller.destroy()
    }

    /**
     * Calls the channel and waits for its reply: store work runs on the
     * channel's I/O thread and replies on the (paused) main looper.
     */
    private fun ActivityRecorderChannel.callAndWait(call: MethodCall, result: CapturingResult) {
        onMethodCall(call, result)
        for (attempt in 0 until 500) {
            shadowOf(Looper.getMainLooper()).idle()
            if (result.done) {
                return
            }
            Thread.sleep(10)
        }
    }

    private fun denyLocation() {
        shadowOf(application).denyPermissions(
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        )
    }

    /** Approximate location only, as when the user turned Precise off. */
    private fun approximateLocationOnly() {
        shadowOf(application).denyPermissions(Manifest.permission.ACCESS_FINE_LOCATION)
    }

    private fun listen(channel: ActivityRecorderChannel): RecordingSink =
        RecordingSink().also { channel.onListen(null, it) }

    private fun failureReasons(events: RecordingSink): List<Any?> {
        shadowOf(Looper.getMainLooper()).idle()
        return events.events
            .map { it as Map<*, *> }
            .filter { it["type"] == "failed" }
            .map { it["reason"] }
    }

    private fun startArguments() = mapOf(
        "version" to ActivityRecorderChannel.PAYLOAD_VERSION,
        "localSessionId" to "new_session",
        "activityType" to "run",
    )

    private fun pausedSession() = ActiveActivitySessionData(
        localSessionId = "paused_session",
        activityType = "run",
        status = ActiveActivitySessionData.STATUS_PAUSED,
        startedAt = IsoTime.format(Date(System.currentTimeMillis() - 60_000)),
        pausedAt = IsoTime.nowUtc(),
    )

    @Test
    fun startWithoutLocationPermissionRepliesWithAnErrorAndStartsNoService() {
        denyLocation()
        val channel = channel()
        val events = listen(channel)
        val result = CapturingResult()

        channel.callAndWait(MethodCall("start", startArguments()), result)

        assertEquals("service_start_failed", result.errorCode)
        assertNull(shadowOf(application).nextStartedService)
        // Nothing may be left behind to reject the next start as invalid_state.
        assertNull(store.loadSession())
        assertFalse(store.hasRecoverableData())
        assertEquals(listOf("permissionLost"), failureReasons(events))
    }

    @Test
    fun startWithApproximateLocationOnlyRepliesWithAnErrorAndStartsNoService() {
        approximateLocationOnly()
        val channel = channel()
        val events = listen(channel)
        val result = CapturingResult()

        channel.callAndWait(MethodCall("start", startArguments()), result)

        assertEquals("service_start_failed", result.errorCode)
        assertNull(shadowOf(application).nextStartedService)
        assertNull(store.loadSession())
        assertFalse(store.hasRecoverableData())
        assertEquals(listOf("precisionRequired"), failureReasons(events))
    }

    @Test
    fun startWithLocationPermissionStartsTheService() {
        val result = CapturingResult()

        channel().callAndWait(MethodCall("start", startArguments()), result)

        assertTrue(result.done)
        assertNull(result.errorCode)
        assertEquals(
            ActivityRecorderService.ACTION_START,
            shadowOf(application).nextStartedService?.action,
        )
    }

    @Test
    fun resumeWithoutLocationPermissionRepliesWithAnErrorAndStartsNoService() {
        val paused = pausedSession()
        store.saveSession(paused)
        denyLocation()
        val channel = channel()
        val events = listen(channel)
        val result = CapturingResult()

        channel.callAndWait(MethodCall("resume", null), result)

        assertEquals("service_start_failed", result.errorCode)
        assertNull(shadowOf(application).nextStartedService)
        // Still paused, so it can resume once permission is granted again.
        assertEquals(paused, store.loadSession())
        assertEquals(listOf("permissionLost"), failureReasons(events))
    }

    @Test
    fun resumeWithApproximateLocationOnlyKeepsTheSessionPausedAndStartsNoService() {
        val paused = pausedSession()
        store.saveSession(paused)
        approximateLocationOnly()
        val channel = channel()
        val events = listen(channel)
        val result = CapturingResult()

        channel.callAndWait(MethodCall("resume", null), result)

        assertEquals("service_start_failed", result.errorCode)
        assertNull(shadowOf(application).nextStartedService)
        assertEquals(paused, store.loadSession())
        assertEquals(listOf("precisionRequired"), failureReasons(events))
    }

    @Test
    fun resumeRefusedByTheSystemKeepsTheSessionPausedAndRepliesWithAnError() {
        val paused = pausedSession()
        store.saveSession(paused)
        val refusing = object : ContextWrapper(application) {
            override fun getApplicationContext(): Context = this

            override fun startForegroundService(service: Intent?) =
                throw IllegalStateException("background start not allowed")
        }
        val channel = ActivityRecorderChannel(refusing).also {
            it.register(NoopMessenger())
            channels.add(it)
        }
        val result = CapturingResult()

        channel.callAndWait(MethodCall("resume", null), result)

        assertEquals("service_start_failed", result.errorCode)
        // The service never started, so the stored session must stay paused.
        assertEquals(paused, store.loadSession())
    }

    @Test
    fun beginWarmUpWithoutLocationPermissionRepliesWithAnErrorAndStartsNoService() {
        denyLocation()
        val channel = channel()
        val events = listen(channel)
        val result = CapturingResult()

        channel.callAndWait(
            MethodCall("beginStartWarmUp", mapOf("countdownSeconds" to 10)),
            result,
        )

        assertEquals("service_start_failed", result.errorCode)
        assertNull(shadowOf(application).nextStartedService)
        // No recording exists, so Dart is not told one failed.
        assertTrue(failureReasons(events).isEmpty())
    }

    @Test
    fun beginWarmUpWithApproximateLocationOnlyRepliesWithAnErrorAndStartsNoService() {
        approximateLocationOnly()
        val result = CapturingResult()

        channel().callAndWait(
            MethodCall("beginStartWarmUp", mapOf("countdownSeconds" to 10)),
            result,
        )

        assertEquals("service_start_failed", result.errorCode)
        assertNull(shadowOf(application).nextStartedService)
    }

    @Test
    fun recoverWithApproximateLocationOnlyPausesTheSessionAndStartsNoService() {
        store.saveSession(pausedSession().copy(
            status = ActiveActivitySessionData.STATUS_RECORDING,
            pausedAt = null,
        ))
        approximateLocationOnly()
        val channel = channel()
        val events = listen(channel)
        val result = CapturingResult()

        channel.callAndWait(MethodCall("recover", null), result)

        assertNull(result.errorCode)
        assertEquals(ActiveActivitySessionData.STATUS_PAUSED, store.loadSession()?.status)
        assertNull(shadowOf(application).nextStartedService)
        assertEquals(listOf("precisionRequired"), failureReasons(events))
    }

    @Test
    fun recoverWithoutLocationPermissionPausesTheSessionAndStartsNoService() {
        store.saveSession(pausedSession().copy(
            status = ActiveActivitySessionData.STATUS_RECORDING,
            pausedAt = null,
        ))
        denyLocation()
        val channel = channel()
        val events = listen(channel)
        val result = CapturingResult()

        channel.callAndWait(MethodCall("recover", null), result)

        assertNull(result.errorCode)
        val recovered = result.value as Map<*, *>
        assertEquals(ActiveActivitySessionData.STATUS_PAUSED, recovered["status"])
        assertEquals(ActiveActivitySessionData.STATUS_PAUSED, store.loadSession()?.status)
        assertNull(shadowOf(application).nextStartedService)
        assertEquals(listOf("permissionLost"), failureReasons(events))
    }

    @Test
    fun beginWarmUpPassesTheCountdownLengthToTheService() {
        channel().callAndWait(
            MethodCall("beginStartWarmUp", mapOf("countdownSeconds" to 30)),
            CapturingResult(),
        )

        val intent = shadowOf(application).nextStartedService!!
        assertEquals(ActivityRecorderService.ACTION_WARM_UP, intent.action)
        assertEquals(
            30L,
            intent.getLongExtra(ActivityRecorderService.EXTRA_COUNTDOWN_SECONDS, -1L),
        )
    }

    @Test
    fun beginWarmUpToleratesAMissingOrNonIntegerCountdownLength() {
        for (arguments in listOf(null, emptyMap<String, Any?>(), mapOf("countdownSeconds" to "30"))) {
            val result = CapturingResult()
            channel().callAndWait(MethodCall("beginStartWarmUp", arguments), result)

            assertTrue(result.done)
            assertNull(result.errorCode)
            val intent = shadowOf(application).nextStartedService!!
            assertEquals(ActivityRecorderService.ACTION_WARM_UP, intent.action)
            assertFalse(intent.hasExtra(ActivityRecorderService.EXTRA_COUNTDOWN_SECONDS))
        }
    }

    @Test
    fun notificationPermissionRequestRepliesWithTheRequestersAnswer() {
        var asked = 0
        val channel = ActivityRecorderChannel(
            application,
            notificationPermission = NotificationPermissionRequester { onResult ->
                asked++
                onResult(true)
            },
        ).also {
            it.register(NoopMessenger())
            channels.add(it)
        }
        val result = CapturingResult()

        channel.callAndWait(MethodCall("requestNotificationPermission", null), result)

        assertEquals(true, result.value)
        assertEquals(1, asked)
        assertEquals(Looper.getMainLooper().thread, result.thread)
    }

    @Test
    fun notificationPermissionRequestWaitsForTheUsersAnswer() {
        var pending: ((Boolean) -> Unit)? = null
        val channel = ActivityRecorderChannel(
            application,
            notificationPermission = NotificationPermissionRequester { pending = it },
        ).also {
            it.register(NoopMessenger())
            channels.add(it)
        }
        val result = CapturingResult()
        channel.onMethodCall(MethodCall("requestNotificationPermission", null), result)
        assertFalse(result.done)

        pending!!(false)

        assertTrue(result.done)
        assertEquals(false, result.value)
    }

    @Test
    fun notificationPermissionRequestWithoutAnActivityRepliesNo() {
        val result = CapturingResult()

        channel().callAndWait(MethodCall("requestNotificationPermission", null), result)

        assertEquals(false, result.value)
        assertNull(result.errorCode)
    }

    @Test
    fun aStoreThatCannotBeWrittenRepliesWithATypedErrorInsteadOfThrowing() {
        // A regular file where the active directory belongs makes every save fail.
        // The store is a process-wide singleton bound to the first test's
        // files dir, so use the directory it really uses.
        store.clear()
        val activeDirField = ActiveActivityStore::class.java.getDeclaredField("activeDir")
        activeDirField.isAccessible = true
        val activeDir = activeDirField.get(store) as java.io.File
        activeDir.parentFile?.mkdirs()
        activeDir.writeText("not a directory")
        val result = CapturingResult()

        channel().callAndWait(MethodCall("start", startArguments()), result)

        assertEquals("store_write_failed", result.errorCode)
        assertNull(shadowOf(application).nextStartedService)
        // The failed start leaves nothing behind to block the next one.
        assertFalse(store.hasRecoverableData())
    }

    @Test
    fun storeWorkRepliesOnTheMainThreadEvenThoughItRunsElsewhere() {
        store.saveSession(pausedSession())
        val result = CapturingResult()

        channel().callAndWait(MethodCall("stop", null), result)

        assertTrue(result.done)
        assertEquals(Looper.getMainLooper().thread, result.thread)
        assertEquals(ActiveActivitySessionData.STATUS_COMPLETED, store.loadSession()?.status)
    }

    @Test
    fun stoppingAFailedSessionKeepsTheElapsedTimeStoredAtTheFailure() {
        store.saveSession(
            ActiveActivitySessionData(
                localSessionId = "failed_session",
                activityType = "run",
                status = ActiveActivitySessionData.STATUS_FAILED,
                startedAt = IsoTime.format(Date(System.currentTimeMillis() - 600_000)),
                pausedAt = IsoTime.nowUtc(),
                elapsedDurationSeconds = 120,
            ),
        )
        val result = CapturingResult()

        channel().callAndWait(MethodCall("stop", null), result)

        assertTrue(result.done)
        val stopped = store.loadSession()!!
        assertEquals(ActiveActivitySessionData.STATUS_COMPLETED, stopped.status)
        assertEquals(120, stopped.elapsedDurationSeconds)
    }

    private fun secondsAgo(seconds: Int): String =
        IsoTime.format(Date(System.currentTimeMillis() - seconds * 1_000L))

    private fun call(method: String): Any? {
        val result = CapturingResult()
        channel().callAndWait(MethodCall(method, null), result)
        assertTrue(method, result.done)
        assertNull(method, result.errorCode)
        return result.value
    }

    @Test
    fun aNewRecordingHasNoPauses() {
        channel().callAndWait(MethodCall("start", startArguments()), CapturingResult())

        assertEquals(emptyList<RecordingPauseData>(), store.loadSession()?.pauses)
    }

    @Test
    fun resumingStoresThePauseThatEnds() {
        val pausedAt = secondsAgo(30)
        store.saveSession(pausedSession().copy(pausedAt = pausedAt, pauses = emptyList()))

        call("resume")

        val resumed = store.loadSession()!!
        assertEquals(listOf(RecordingPauseData(pausedAt, resumed.resumedAt!!)), resumed.pauses)
        assertNull(resumed.pausedAt)
    }

    @Test
    fun stoppingWhilePausedStoresThePauseAndRepliesWithTheSession() {
        val earlier = RecordingPauseData(secondsAgo(50), secondsAgo(40))
        // Paused by auto-pause, then by hand: one pause, from its first start.
        val pausedAt = secondsAgo(30)
        store.saveSession(
            pausedSession().copy(pausedAt = pausedAt, pausedAutomatically = true, pauses = listOf(earlier)),
        )

        call("pause")
        assertEquals(pausedAt, store.loadSession()?.pausedAt)
        val reply = call("stop")

        val stopped = store.loadSession()!!
        assertEquals(listOf(earlier, RecordingPauseData(pausedAt, stopped.endedAt!!)), stopped.pauses)
        assertEquals(stopped.toMap(), reply)
        // A stop that is asked for again has no pause to add.
        call("stop")
        assertEquals(stopped.pauses, store.loadSession()?.pauses)
    }

    @Test
    fun aFailureWhilePausedAndItsRecoveryKeepTheStartOfThePause() {
        val pausedAt = secondsAgo(30)
        store.saveSession(
            pausedSession().copy(pausedAt = pausedAt, pausedAutomatically = true, pauses = emptyList()),
        )

        SessionRecovery.persistFailure(store)
        assertEquals(ActiveActivitySessionData.STATUS_FAILED, store.loadSession()?.status)
        assertEquals(pausedAt, store.loadSession()?.pausedAt)
        val recovered = SessionRecovery.recover(application)

        assertEquals(ActiveActivitySessionData.STATUS_PAUSED, recovered?.status)
        assertEquals(pausedAt, recovered?.pausedAt)
        // Nothing watches for movement any more, so it is not an auto-pause.
        assertEquals(false, recovered?.pausedAutomatically)
        assertEquals(recovered, store.loadSession())
    }

    @Test
    fun anAutomaticPauseThatCannotReconnectBecomesAManualOneFromItsFirstStart() {
        val pausedAt = secondsAgo(30)
        store.saveSession(
            pausedSession().copy(pausedAt = pausedAt, pausedAutomatically = true, pauses = emptyList()),
        )
        denyLocation()

        val recovered = SessionRecovery.recover(application)

        assertEquals(ActiveActivitySessionData.STATUS_PAUSED, recovered?.status)
        assertEquals(pausedAt, recovered?.pausedAt)
        assertEquals(false, recovered?.pausedAutomatically)
        assertEquals(recovered, store.loadSession())
    }

    @Test
    fun pauseWithoutASessionRepliesWithAnInvalidStateError() {
        val result = CapturingResult()

        channel().callAndWait(MethodCall("pause", null), result)

        assertEquals("invalid_state", result.errorCode)
    }

    private fun recordingSession(laps: List<LapMarkData> = emptyList()) = ActiveActivitySessionData(
        localSessionId = "recording_session",
        activityType = "run",
        status = ActiveActivitySessionData.STATUS_RECORDING,
        startedAt = IsoTime.format(Date(System.currentTimeMillis() - 60_000)),
        laps = laps,
    )

    private fun markLap(version: Int = ActivityRecorderChannel.PAYLOAD_VERSION): CapturingResult =
        CapturingResult().also {
            channel().callAndWait(MethodCall("markLap", mapOf("version" to version)), it)
        }

    @Test
    fun markLapStoresTheMarkAndRepliesWithTheSession() {
        store.saveSession(recordingSession())

        val result = markLap()

        val stored = store.loadSession()!!
        assertEquals(1, stored.laps.size)
        assertTrue(stored.laps.single().elapsedSeconds in 59..61)
        assertEquals(stored.toMap(), result.value)
        assertEquals(Looper.getMainLooper().thread, result.thread)
    }

    @Test
    fun anIgnoredLapPressRepliesWithTheUnchangedSession() {
        val session = recordingSession(laps = listOf(LapMarkData(IsoTime.nowUtc(), 60)))
        store.saveSession(session)

        val result = markLap()

        assertNull(result.errorCode)
        assertEquals(session.toMap(), result.value)
        assertEquals(session.laps, store.loadSession()?.laps)
    }

    @Test
    fun markLapWithoutAnActiveSessionRepliesWithAnInvalidStateError() {
        assertEquals("invalid_state", markLap().errorCode)

        store.saveSession(recordingSession().copy(status = ActiveActivitySessionData.STATUS_COMPLETED))

        assertEquals("invalid_state", markLap().errorCode)
        assertTrue(store.loadSession()!!.laps.isEmpty())
    }

    @Test
    fun markLapRejectsAnOtherPayloadVersion() {
        store.saveSession(recordingSession())

        assertEquals("unsupported_version", markLap(ActivityRecorderChannel.PAYLOAD_VERSION - 1).errorCode)
        assertTrue(store.loadSession()!!.laps.isEmpty())
    }

    @Test
    fun anAcceptedLapPressStartsTheNextLapInTheRunningRecordersAnnouncements() {
        store.saveSession(recordingSession())
        store.saveAnnouncementState(
            AnnouncementStateData(
                enabled = true,
                duckOtherAudio = false,
                intervalUnit = AnnouncementStateData.UNIT_DISTANCE,
                distanceIntervalMeters = 1000.0,
                timeIntervalSeconds = 300,
                useImperialUnits = false,
                metric = AnnouncementStateData.METRIC_PACE,
                languageTag = "en-US",
                distanceUnitTemplate = "{value} km",
                metricUnitTemplate = "{value} min/km",
                metricLabel = "Pace",
                messageTemplate = "{distance}",
                lapMessageTemplate = "Lap {lap} {distance}",
                cumulativeDistanceMeters = 1500.0,
            ),
        )
        val controller = Robolectric.buildService(ActivityRecorderService::class.java).create()
        try {
            markLap()
            shadowOf(Looper.getMainLooper()).idle()

            val lapEnd = store.loadSession()!!.laps.single().elapsedSeconds
            val announcement = store.loadAnnouncementState()!!
            assertEquals(1500.0, announcement.lapStartDistanceMeters, 0.0)
            assertEquals(lapEnd, announcement.lapStartElapsedSeconds)
        } finally {
            controller.destroy()
            AudioAnnouncer.shutdown()
        }
    }

    private fun updateAutoPause(
        enabled: Boolean,
        delaySeconds: Int = 20,
        version: Int = ActivityRecorderChannel.PAYLOAD_VERSION,
        channel: ActivityRecorderChannel = channel(),
    ): CapturingResult = CapturingResult().also {
        val arguments = mapOf(
            "version" to version,
            "autoPauseEnabled" to enabled,
            "autoPauseDelaySeconds" to delaySeconds,
        )
        channel.callAndWait(MethodCall("updateAutoPause", arguments), it)
    }

    @Test
    fun updateAutoPauseStoresTheSettingWithTheRunningRecording() {
        val session = recordingSession()
        store.saveSession(session)

        val result = updateAutoPause(enabled = true)

        assertNull(result.errorCode)
        assertEquals(
            session.copy(autoPauseEnabled = true, autoPauseDelaySeconds = 20),
            store.loadSession(),
        )
    }

    @Test
    fun turningAutoPauseOffWhileAutoPausedResumesTheRecording() {
        val paused = pausedSession().copy(
            autoPauseEnabled = true, pausedAutomatically = true, pauses = emptyList(),
        )
        store.saveSession(paused)
        val channel = channel()
        val events = listen(channel)

        updateAutoPause(enabled = false, channel = channel)

        val resumed = store.loadSession()!!
        assertEquals(ActiveActivitySessionData.STATUS_RECORDING, resumed.status)
        assertFalse(resumed.autoPauseEnabled)
        assertFalse(resumed.pausedAutomatically)
        assertEquals(
            listOf(RecordingPauseData(paused.pausedAt!!, resumed.resumedAt!!)), resumed.pauses,
        )
        shadowOf(Looper.getMainLooper()).idle()
        assertEquals(listOf("autoResumed"), events.events.map { (it as Map<*, *>)["type"] })
    }

    @Test
    fun turningAutoPauseOffLeavesAManualPauseAlone() {
        val paused = pausedSession().copy(autoPauseEnabled = true)
        store.saveSession(paused)

        updateAutoPause(enabled = false)

        assertEquals(
            paused.copy(autoPauseEnabled = false, autoPauseDelaySeconds = 20), store.loadSession(),
        )
    }

    @Test
    fun updateAutoPauseRejectsAMissingSessionAndAnOtherPayloadVersion() {
        assertEquals("invalid_state", updateAutoPause(enabled = true).errorCode)

        val session = recordingSession()
        store.saveSession(session)

        val oldVersion = ActivityRecorderChannel.PAYLOAD_VERSION - 1
        assertEquals("unsupported_version", updateAutoPause(true, version = oldVersion).errorCode)
        assertEquals(session, store.loadSession())
    }

    private class RecordingSink : EventChannel.EventSink {
        val events = mutableListOf<Any?>()

        override fun success(event: Any?) {
            events.add(event)
        }

        override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) = Unit

        override fun endOfStream() = Unit
    }

    private class CapturingResult : MethodChannel.Result {
        @Volatile var done = false
        var value: Any? = null
        var errorCode: String? = null
        var thread: Thread? = null

        override fun success(result: Any?) {
            value = result
            thread = Thread.currentThread()
            done = true
        }

        override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
            this.errorCode = errorCode
            thread = Thread.currentThread()
            done = true
        }

        override fun notImplemented() {
            done = true
        }
    }

    private class NoopMessenger : BinaryMessenger {
        override fun send(channel: String, message: ByteBuffer?) {}

        override fun send(channel: String, message: ByteBuffer?, callback: BinaryMessenger.BinaryReply?) {}

        override fun setMessageHandler(channel: String, handler: BinaryMessenger.BinaryMessageHandler?) {}
    }
}
