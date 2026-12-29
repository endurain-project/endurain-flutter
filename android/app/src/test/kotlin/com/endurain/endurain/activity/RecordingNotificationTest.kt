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
import org.json.JSONObject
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
 * elapsed time and paused state of the stored session. Without Flutter the
 * recorder goes on with the distance and pace or speed itself.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class RecordingNotificationTest {
    private lateinit var application: Application
    private lateinit var store: ActiveActivityStore
    private lateinit var locations: LocationManager
    private lateinit var notificationManager: NotificationManager
    private val controllers = mutableListOf<ServiceController<ActivityRecorderService>>()
    private var northMeters = 0.0
    private var fixTimeMillis = System.currentTimeMillis()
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
        format = RecordingMetricsFormat(
            maxSpeedMetersPerSecond = 12.0,
            showsPace = true,
            useImperialUnits = false,
            decimalSeparator = ".",
            groupingSeparator = ",",
            shortDistanceTemplate = "{value} m",
            longDistanceTemplate = "{value} km",
            speedTemplate = "{value} /km",
        ),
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
            fix(startMillis + second * 1_000L, speed = 0f)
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

    /** What swiping the app away does: its engine ends and unregisters the channel. */
    private fun endFlutter() {
        ActivityRecorderChannel(application).unregister()
        shadowOf(Looper.getMainLooper()).idle()
    }

    /** Records one fix a second, each [metersPerSecond] further north than the one before. */
    private fun move(seconds: Int, metersPerSecond: Double = 3.0) {
        repeat(seconds) {
            northMeters += metersPerSecond
            fixTimeMillis += 1_000L
            fix(fixTimeMillis, latitude = 41.1 + northMeters / METERS_PER_DEGREE, speed = metersPerSecond.toFloat())
        }
    }

    private fun startRecordingWithFlutter(autoPauseEnabled: Boolean = false): ServiceController<ActivityRecorderService> {
        store.saveSession(session(autoPauseEnabled = autoPauseEnabled))
        return recordingService().also { showMetrics() }
    }

    @Test
    fun theDistanceAndPaceGoOnWithoutFlutter() {
        startRecordingWithFlutter()
        move(seconds = 21)
        assertEquals("Distance 1.20 km · Pace 5:30 /km", shown()?.text)

        endFlutter()
        // Everything recorded before counts too: 20 steps of 3 m.
        assertEquals("Distance 60 m · Pace 5:33 /km", shown()?.text)
        move(seconds = 10, metersPerSecond = 4.0)

        assertEquals("Distance 100 m · Pace 4:10 /km", shown()?.text)
        assertTrue(shown()!!.showsCounter)
    }

    @Test
    fun thePaceClearsTenSecondsAfterTheLastPointWithoutFlutter() {
        startRecordingWithFlutter()
        move(seconds = 21)
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofSeconds(6))
        endFlutter()

        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofSeconds(3))
        assertEquals("Distance 60 m · Pace 5:33 /km", shown()?.text)
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofSeconds(1))

        assertEquals("Distance 60 m · Pace -", shown()?.text)
    }

    @Test
    fun aPauseWithoutFlutterClearsThePace() {
        startRecordingWithFlutter(autoPauseEnabled = true)
        move(seconds = 21)
        endFlutter()

        move(seconds = 6, metersPerSecond = 0.0)

        assertTrue(store.loadSession()!!.pausedAutomatically)
        assertEquals("Run · Paused", shown()?.title)
        assertEquals("Distance 60 m · Pace -", shown()?.text)
    }

    @Test
    fun pointsThatCannotBeReadLeaveNoFrozenValuesWithoutFlutter() {
        startRecordingWithFlutter()
        move(seconds = 5)
        // A directory where the points log belongs cannot be read. The store
        // is bound to the first test's files dir, so ask it for the file.
        val pointsFile = ActiveActivityStore::class.java.getDeclaredField("pointsFile")
            .apply { isAccessible = true }.get(store) as java.io.File
        assertTrue(pointsFile.delete() && pointsFile.mkdirs())

        endFlutter()

        assertEquals("Distance - · Pace -", shown()?.text)
    }

    @Test
    fun flutterTakesTheNotificationBack() {
        startRecordingWithFlutter()
        move(seconds = 21)
        endFlutter()

        showMetrics()
        move(seconds = 5)
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofSeconds(30))

        assertEquals("Distance 1.20 km · Pace 5:30 /km", shown()?.text)
    }

    @Test
    fun aRecordingThatEndedWithoutFlutterPostsNothingMore() {
        val controller = startRecordingWithFlutter()
        move(seconds = 21)
        endFlutter()

        send(controller, ActivityRecorderService.ACTION_STOP)
        notificationManager.cancelAll()
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofSeconds(30))

        assertNull(shown())
    }

    @Test
    fun theMetricsAreReadFromTheChannelArguments() {
        val update = SharedFixtures.load("recorder_channel_contract.json").getJSONObject("liveActivityUpdate")
        val arguments = update.toMap()
        val format = arguments.getValue("metricsFormat") as Map<*, *>

        assertEquals(
            metrics("session_1").copy(distanceValue = "5.20 km", speedValue = "5:12 min/km").let {
                it.copy(format = it.format.copy(speedTemplate = "{value} min/km"))
            },
            RecordingNotificationMetrics.fromArguments(arguments),
        )
        for (key in arguments.keys - "version" - "staleLabel") {
            assertNull(key, RecordingNotificationMetrics.fromArguments(arguments - key))
        }
        for (key in format.keys) {
            assertNull(
                "$key",
                RecordingNotificationMetrics.fromArguments(arguments + ("metricsFormat" to format - key)),
            )
        }
        assertNull(RecordingNotificationMetrics.fromArguments(null))
    }

    private fun JSONObject.toMap(): Map<String, Any> =
        keys().asSequence().associateWith { key -> get(key).let { if (it is JSONObject) it.toMap() else it } }

    private fun fix(timeMillis: Long, latitude: Double = 41.1, speed: Float? = null) {
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofSeconds(1))
        shadowOf(locations).simulateLocation(Location(LocationManager.GPS_PROVIDER).apply {
            this.latitude = latitude
            speed?.let { this.speed = it }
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

        /** One degree of latitude at 41.1 north. */
        const val METERS_PER_DEGREE = 111_052.0
    }
}
