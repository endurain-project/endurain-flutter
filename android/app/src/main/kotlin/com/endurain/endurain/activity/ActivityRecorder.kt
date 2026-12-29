package com.endurain.endurain.activity

import android.app.Service
import android.content.Context
import android.content.Intent
import android.location.Location
import android.location.LocationManager
import android.util.Log

/**
 * Records the stored session inside [ActivityRecorderService]: it owns the
 * parts that collect, store, announce and show a recording, and decides what
 * each command and each failure means for them and for the service
 * (`CoreLocationActivityRecorder` on iOS).
 *
 * Each fix is persisted to the durable [ActiveActivityStore] before being
 * broadcast to Flutter, so points survive process death and are replayed via
 * `drain` on reattach.
 *
 * Used only on the [RecorderWorker] thread, which owns all non-`@Volatile`
 * state below and keeps fixes and commands strictly ordered. Only
 * [isWarmingUp] and [collectingSessionId] may be read from any thread.
 */
internal class ActivityRecorder(
    private val service: Service,
    private val worker: RecorderWorker,
) {
    private val store = ActiveActivityStore.of(service.applicationContext)
    private val collector = RecorderLocationCollector(
        service,
        service.getSystemService(Context.LOCATION_SERVICE) as? LocationManager,
        worker.looper,
    )
    private val notifications = RecorderNotifications(service)
    private val announcements = RecorderAnnouncementDriver(service, store, worker.handler)
    private val wakeLock = RecordingWakeLock(service, worker.handler)
    private val foreground = ForegroundServiceCompat(service, notifications, store)
    private val liveNotification =
        LiveRecordingNotification(store, notifications, foreground, worker.handler)
    private val sensors = RecorderSensors(service.applicationContext, store, worker)
    private val fixProcessor = LocationFixProcessor()
    private val fixPipeline = RecordingFixPipeline(
        store, fixProcessor, sensors, announcements, wakeLock,
        onPersistenceFailure = ::failPersistence,
        onSessionChanged = liveNotification::refresh,
        onPointStored = liveNotification::onPointStored,
    )
    private val collection = RecorderCollection(
        store, collector, fixProcessor, fixPipeline, wakeLock, announcements,
    )
    private val warmUp = StartWarmUp(
        service, worker, collector, foreground, notifications,
        hasLocationPermission = { locationAccessFailure() == null },
        recordingOwnsService = {
            collection.isCollecting || store.loadSession()?.isActive == true
        },
    )

    private var activeNotificationTitle: String? = null
    private var activeNotificationText: String? = null

    /** Whether the service only keeps the app alive for a start countdown. */
    val isWarmingUp: Boolean
        get() = warmUp.isActive

    /** The session being collected, or `null`. */
    val collectingSessionId: String?
        get() = collection.collectingSessionId

    init {
        notifications.createChannel()
    }

    /** Starts recording the stored session, also inside a countdown's warm-up. */
    fun start(requestedTitle: String?, requestedText: String?) {
        warmUp.handOver()
        announcements.reset()
        val title = requestedTitle ?: notifications.defaultTitle()
        val text = requestedText ?: notifications.defaultText()
        activeNotificationTitle = title
        activeNotificationText = text
        liveNotification.reset()
        fixProcessor.resumedFromPause = false
        locationAccessFailure()?.let {
            failForLocationAccess(it)
            foreground.stopBeforeForegroundWork()
            return
        }
        if (!foreground.startOrFail(title, text)) {
            return
        }
        if (!beginCollection()) {
            stopAfterCollectionFailure()
            return
        }
        startSensorCapture()
    }

    /** Collects again after a pause; the notification comes back when the service is new. */
    fun resume() {
        val session = store.loadSession()
        fixProcessor.resumedFromPause = session != null
        locationAccessFailure()?.let {
            failForLocationAccess(it)
            foreground.stopBeforeForegroundWork()
            return
        }
        if (!foreground.startOrFail(
            activeNotificationTitle ?: notifications.defaultTitle(),
            activeNotificationText ?: notifications.defaultText(),
        )) {
            return
        }
        liveNotification.refresh(session)
        if (session != null && session.status == ActiveActivitySessionData.STATUS_RECORDING) {
            if (!beginCollection()) {
                stopAfterCollectionFailure()
                return
            }
            startSensorCapture()
        }
    }

    /** Ends collection for a pause. */
    fun pause() {
        AudioAnnouncer.stop()
        announcements.flush()
        stopCollection()
        // Keep the foreground notification so recording can resume cheaply.
        liveNotification.refresh(store.loadSession())
    }

    /** Ends the recording and the service. */
    fun stop() {
        AudioAnnouncer.stop()
        stopCollection()
        stopSensorCapture()
        fixProcessor.resumedFromPause = false
        liveNotification.reset()
        notifications.cancelInterrupted()
        foreground.stop()
        service.stopSelf()
    }

    /**
     * Restores collection after process death when movement is still needed.
     *
     * [rebaseTime] is true for the system's sticky restart (no intent), which
     * runs in the background with no Flutter engine to report a failure to;
     * false for [ActivityRecorderService.ACTION_RECONNECT], which
     * [SessionRecovery.recover] sent with `startForegroundService` after
     * already rebasing the session.
     */
    fun restart(rebaseTime: Boolean = true) {
        val stickyRestart = rebaseTime
        val session = store.loadSession()
        if (session == null || !session.isActive) {
            if (stickyRestart) service.stopSelf() else foreground.stopBeforeForegroundWork()
            return
        }
        if (collection.collectingSessionId == session.localSessionId &&
            session.status == ActiveActivitySessionData.STATUS_RECORDING
        ) {
            return
        }
        // Rebase first: every failure below persists the session as failed,
        // and must not count the time the process was dead as active time.
        if (rebaseTime && session.status == ActiveActivitySessionData.STATUS_RECORDING) {
            SessionRecovery.rebaseAfterInterruption(store, session)
        }
        locationAccessFailure()?.let {
            failForLocationAccess(it)
            if (stickyRestart) {
                notifications.postInterrupted()
                service.stopSelf()
            } else {
                foreground.stopBeforeForegroundWork()
            }
            return
        }
        // Android 14+ refuses a location foreground service started from the
        // background without background location, so a sticky restart can
        // fail here; the notification lets the user reopen and resume.
        if (!foreground.startOrFail(
            activeNotificationTitle ?: notifications.defaultTitle(),
            activeNotificationText ?: notifications.defaultText(),
            notifyInterrupted = stickyRestart,
        )) {
            return
        }
        // Read again: the rebase above moved the segment start.
        liveNotification.refresh(store.loadSession())
        if (session.requiresLocationMonitoring) {
            fixProcessor.resumedFromPause =
                session.status == ActiveActivitySessionData.STATUS_RECORDING &&
                store.lastPoint() != null
            if (!beginCollection()) {
                if (stickyRestart) {
                    notifications.postInterrupted()
                }
                stopAfterCollectionFailure()
                return
            }
            startSensorCapture()
        }
    }

    /** Starts keeping the app alive for a start countdown (see [StartWarmUp.begin]). */
    fun beginWarmUp(intent: Intent) = warmUp.begin(intent)

    /** Ends the warm-up, unless a recording started from it. */
    fun endWarmUp() = warmUp.finish()

    /** Speaks lap [lap], closed at [elapsedSeconds] (see [RecorderAnnouncementDriver.onLap]). */
    fun announceLap(lap: Int, elapsedSeconds: Int) = announcements.onLap(lap, elapsedSeconds)

    /**
     * Collects with the stored session's auto-pause setting after the user
     * changed it; [resumed] when turning it off ended an automatic pause.
     * Nothing to do while collection is stopped: the next one reads it.
     */
    fun autoPauseChanged(resumed: Boolean) {
        if (!collection.isCollecting) {
            return
        }
        if (resumed) {
            fixProcessor.resumedFromPause = true
            liveNotification.refresh(store.loadSession())
        }
        // Again from the start: auto-pause needs every fix, and a recording
        // without it asks for fewer.
        if (!beginCollection()) {
            stopAfterCollectionFailure()
        }
    }

    /** Shows [metrics] in the recording's notification. */
    fun showMetrics(metrics: RecordingNotificationMetrics) = liveNotification.show(metrics)

    /** The engine that sent the metrics is gone, so the notification goes on alone. */
    fun onFlutterGone() = liveNotification.onFlutterGone()

    /** Releases everything as the service is destroyed; the stored session stays as it is. */
    fun tearDown() {
        AudioAnnouncer.stop()
        if (store.loadSession()?.isActive == true) {
            announcements.flush()
        }
        stopCollection()
        liveNotification.reset()
        warmUp.handOver()
        stopSensorCapture()
        wakeLock.release()
    }

    /**
     * Subscribes to location updates for the active session. Returns false
     * when collection could not start; the failure is then already persisted
     * and emitted, and the caller stops the service.
     */
    private fun beginCollection(): Boolean =
        collection.begin(onFix = ::onLocationFix, onProviderToggled = ::handleProviderAvailabilityChanged)

    /** Stops the service after [beginCollection] failed (and reported why). */
    private fun stopAfterCollectionFailure() {
        stopCollection()
        stopSensorCapture()
        foreground.stop()
        service.stopSelf()
    }

    private fun persistFailure() = SessionRecovery.persistFailure(store)

    /** Persists and reports why location access does not allow recording. */
    private fun failForLocationAccess(reason: String) {
        persistFailure()
        ActivityRecorderCoordinator.emitFailed(reason)
    }

    private fun stopCollection() = collection.stop()

    /**
     * Called when a location provider is enabled or disabled mid-recording.
     *
     * Re-checks permissions and the available providers. Because collection now
     * subscribes to a single preferred provider (GPS, with network as
     * fallback), a provider toggle may require switching providers, so the
     * listener is re-registered via [beginCollection]. If no usable provider
     * remains, the session is persisted as failed, the service is stopped and
     * the user is told.
     */
    private fun handleProviderAvailabilityChanged() {
        val failure = collector.unavailability()
        if (failure != null) {
            collection.fail(failure)
            stopCollection()
            service.stopSelf()
            notifications.postInterrupted()
            return
        }
        // Re-subscribe so a GPS<->network provider switch takes effect.
        if (!beginCollection()) {
            stopAfterCollectionFailure()
            notifications.postInterrupted()
        }
    }

    private fun startSensorCapture() {
        sensors.start(store.loadSession())
    }

    private fun stopSensorCapture() {
        sensors.stop()
    }

    private fun onLocationFix(location: Location) {
        try {
            fixPipeline.onFix(LocationFix.from(location))
        } catch (error: Exception) {
            // A store that cannot be read or written ends the recording
            // cleanly, as a failed point append does.
            Log.w(TAG, "Could not process a location fix", error)
            failPersistence()
        }
    }

    /** Ends the recording after the store refused a write; Dart and the user are told. */
    private fun failPersistence() {
        persistFailure()
        ActivityRecorderCoordinator.emitFailed(
            ActivityRecorderCoordinator.REASON_PERSISTENCE_FAILED,
        )
        stopCollection()
        foreground.stop()
        service.stopSelf()
        notifications.postInterrupted()
    }

    private fun locationAccessFailure(): String? = RecorderLocationAccess.failure(service)

    private companion object {
        const val TAG = "ActivityRecorder"
    }
}
