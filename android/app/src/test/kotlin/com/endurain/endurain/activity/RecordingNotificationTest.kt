package com.endurain.endurain.activity

import android.Manifest
import android.app.Application
import android.app.Notification
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.location.Location
import android.location.LocationManager
import android.os.Looper
import android.os.SystemClock
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.android.controller.ServiceController
import org.robolectric.annotation.Config
import java.time.Duration
import java.util.Date

/**
 * The recording notification shows what the iPhone Live Activity shows: the
 * distance and pace or speed Flutter formats (`updateLiveActivity`), and the
 * elapsed time and paused state of the stored session.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class RecordingNotificationTest {
    private lateinit var application: Application
    private lateinit var store: ActiveActivityStore
    private lateinit var locations: LocationManager
    private lateinit var notificationManager: NotificationManager
    private val controllers = mutableListOf<ServiceController<ActivityRecorderService>>()
    private val startedAtMillis = (System.currentTimeMillis() / 1000L - 60L) * 1000L

    @Before
    fun setUp() {
        application = RuntimeEnvironment.getApplication()
        shadowOf(application).grantPermissions(
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION,
            Manifest.permission.POST_NOTIFICATIONS,
        )
        locations = application.getSystemService(Context.LOCATION_SERVICE) as LocationManager
        shadowOf(locations).setProviderEnabled(LocationManager.GPS_PROVIDER, true)
        notificationManager = application.getSystemService(NotificationManager::class.java)
        store = ActiveActivityStore.of(application)
        store.clear()
        RecorderWorker.looperOverride = Looper.getMainLooper()
    }

    @After
    fun tearDown() {
        controllers.forEach { it.destroy() }
        controllers.clear()
        RecorderWorker.looperOverride = null
        store.clear()
    }

    private fun session(
        status: String = ActiveActivitySessionData.STATUS_RECORDING,
        elapsedSeconds: Int = 0,
        autoPauseEnabled: Boolean = false,
    ) = ActiveActivitySessionData(
        localSessionId = SESSION_ID,
        activityType = "run",
        status = status,
        startedAt = IsoTime.format(Date(startedAtMillis)),
        pausedAt = if (status == ActiveActivitySessionData.STATUS_PAUSED) {
            IsoTime.format(Date(startedAtMillis + elapsedSeconds * 1000L))
        } else {
            null
        },
        elapsedDurationSeconds = elapsedSeconds,
        autoPauseEnabled = autoPauseEnabled,
        autoPauseDelaySeconds = 1,
    )

    private fun metrics(localSessionId: String = SESSION_ID) = RecordingNotificationMetrics(
        localSessionId = localSessionId,
        title = "Run",
        distanceLabel = "Distance",
        distanceValue = "1.20 km",
        speedLabel = "Pace",
        speedValue = "5:30 /km",
        pausedLabel = "Paused",
    )

    private fun send(controller: ServiceController<ActivityRecorderService>, action: String) {
        controller.get().onStartCommand(
            Intent(application, ActivityRecorderService::class.java).setAction(action),
            0,
            1,
        )
        shadowOf(Looper.getMainLooper()).idle()
    }

    private fun recordingService(): ServiceController<ActivityRecorderService> {
        val controller = Robolectric.buildService(ActivityRecorderService::class.java).create()
        controllers.add(controller)
        send(controller, ActivityRecorderService.ACTION_START)
        return controller
    }

    private fun showMetrics(metrics: RecordingNotificationMetrics = metrics()) {
        ActivityRecorderService.showMetrics(metrics)
        shadowOf(Looper.getMainLooper()).idle()
    }

    private fun shown(): Notification? =
        shadowOf(notificationManager).getNotification(RecorderNotifications.NOTIFICATION_ID)

    private val Notification.title get() = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()
    private val Notification.text get() = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()
    private val Notification.subText get() = extras.getCharSequence(Notification.EXTRA_SUB_TEXT)?.toString()
    private val Notification.showsCounter get() = extras.getBoolean(Notification.EXTRA_SHOW_CHRONOMETER)

    @Test
    fun aRecordingShowsItsMetricsAndAnElapsedTimeCounter() {
        store.saveSession(session(elapsedSeconds = 30))
        recordingService()

        showMetrics()

        val notification = shown()!!
        assertEquals("Run", notification.title)
        assertEquals("Distance 1.20 km · Pace 5:30 /km", notification.text)
        assertTrue(notification.showsCounter)
        // The counter reads the recorded time: 30 s before this segment began.
        assertEquals(startedAtMillis - 30_000L, notification.`when`)
    }

    @Test
    fun aPausedRecordingShowsThePauseAndTheTimeRecorded() {
        store.saveSession(session(elapsedSeconds = 30))
        val controller = recordingService()
        showMetrics()

        store.saveSession(session(ActiveActivitySessionData.STATUS_PAUSED, elapsedSeconds = 754))
        send(controller, ActivityRecorderService.ACTION_PAUSE)

        val notification = shown()!!
        assertEquals("Run · Paused", notification.title)
        assertEquals("Distance 1.20 km · Pace 5:30 /km", notification.text)
        assertEquals("12:34", notification.subText)
        assertFalse(notification.showsCounter)
    }

    @Test
    fun resumingBringsTheCounterBack() {
        store.saveSession(session(ActiveActivitySessionData.STATUS_PAUSED, elapsedSeconds = 754))
        val controller = recordingService()
        showMetrics()
        val resumedAtMillis = startedAtMillis + 2_000_000L
        store.saveSession(
            session(elapsedSeconds = 754).copy(resumedAt = IsoTime.format(Date(resumedAtMillis))),
        )

        send(controller, ActivityRecorderService.ACTION_RESUME)

        val notification = shown()!!
        assertEquals("Run", notification.title)
        assertTrue(notification.showsCounter)
        assertEquals(resumedAtMillis - 754_000L, notification.`when`)
    }

    @Test
    fun anAutomaticPauseShowsThePause() {
        store.saveSession(session(autoPauseEnabled = true))
        recordingService()
        showMetrics()

        val startMillis = System.currentTimeMillis()
        for (second in 0..6) {
            fix(startMillis + second * 1_000L)
        }

        assertTrue(store.loadSession()!!.pausedAutomatically)
        assertEquals("Run · Paused", shown()!!.title)
    }

    @Test
    fun metricsOfAnotherRecordingAreIgnored() {
        store.saveSession(session())
        recordingService()

        showMetrics(metrics("another_session"))

        assertEquals(DEFAULT_TEXT, shown()?.text)
    }

    @Test
    fun metricsAfterTheRecordingStoppedPostNothing() {
        store.saveSession(session())
        val controller = recordingService()
        send(controller, ActivityRecorderService.ACTION_STOP)
        notificationManager.cancelAll()

        showMetrics()

        assertNull(shown())
    }

    @Test
    fun theMetricsAreReadFromTheChannelArguments() {
        val arguments = mapOf(
            "version" to ActivityRecorderChannel.PAYLOAD_VERSION,
            "localSessionId" to SESSION_ID,
            "title" to "Run",
            "distanceLabel" to "Distance",
            "distanceValue" to "1.20 km",
            "speedLabel" to "Pace",
            "speedValue" to "5:30 /km",
            "pausedLabel" to "Paused",
        )

        assertEquals(metrics(), RecordingNotificationMetrics.fromArguments(arguments))
        assertNull(RecordingNotificationMetrics.fromArguments(arguments - "speedValue"))
        assertNull(RecordingNotificationMetrics.fromArguments(null))
    }

    private fun fix(timeMillis: Long) {
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofSeconds(1))
        shadowOf(locations).simulateLocation(Location(LocationManager.GPS_PROVIDER).apply {
            latitude = 41.1
            longitude = -8.0
            time = timeMillis
            accuracy = 5f
            elapsedRealtimeNanos = SystemClock.elapsedRealtimeNanos()
        })
        shadowOf(Looper.getMainLooper()).idle()
    }

    private companion object {
        const val SESSION_ID = "existing_session"
        const val DEFAULT_TEXT = "Recording activity"
    }
}
