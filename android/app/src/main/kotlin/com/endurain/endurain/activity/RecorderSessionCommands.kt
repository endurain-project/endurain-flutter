package com.endurain.endurain.activity

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Date

/**
 * The recorder channel's methods that act on the stored recording: they start,
 * pause, resume, complete and discard it, mark its laps, and read it back for
 * Dart (`RecorderSessionCommands` on iOS).
 *
 * Each one touches the durable [ActiveActivityStore], so the channel calls
 * them on its I/O thread, in the order Dart did, and turns an exception they
 * leave behind into a `store_read_failed` reply. Point batches and collection
 * failures are emitted by the service.
 */
internal class RecorderSessionCommands(
    private val appContext: Context,
    private val store: ActiveActivityStore,
) {
    /** Stores a new recording and starts the service that collects its points. */
    fun start(call: MethodCall, result: MethodChannel.Result) {
        if (!ActivityRecorderChannel.isSupportedVersion(call)) {
            result.error(ActivityRecorderChannel.ERROR_VERSION, "Unsupported payload version", null)
            return
        }
        val localSessionId = call.argument<String>("localSessionId")
        if (localSessionId.isNullOrEmpty()) {
            result.error(ActivityRecorderChannel.ERROR_ARGS, "Missing localSessionId", null)
            return
        }
        if (store.hasRecoverableData()) {
            result.error(ActivityRecorderChannel.ERROR_STATE, "A recoverable session already exists", null)
            return
        }
        // Before anything is persisted: nothing was recorded, so no session
        // may be left behind to block the next start. The service keeps its own
        // check for a permission revoked after this one.
        RecorderLocationAccess.failure(appContext)?.let {
            replyLocationAccessFailure(result, it)
            return
        }
        val activityType = call.argument<String>("activityType") ?: ""
        val startedAt = call.argument<String>("startedAt") ?: IsoTime.nowUtc()
        val connectionOrigin = call.argument<String>("connectionOrigin")
        val connectionProfileId = call.argument<String>("connectionProfileId")
        val heartRateDeviceId =
            BluetoothAddressUtil.normalize(call.argument<String>("hrDeviceId"))
        val powerDeviceId =
            BluetoothAddressUtil.normalize(call.argument<String>("powerDeviceId"))
        val cadenceDeviceId =
            BluetoothAddressUtil.normalize(call.argument<String>("cadenceDeviceId"))
        val title = call.argument<String>("notificationTitle")
        val text = call.argument<String>("notificationText")
        // `Boolean`/`Int` arguments arrive as their boxed Kotlin types from the
        // method channel; default conservatively (disabled) if omitted by an
        // older Dart build.
        val autoPauseEnabled = call.argument<Boolean>("autoPauseEnabled") ?: false
        val autoPauseDelaySeconds = call.argument<Int>("autoPauseDelaySeconds") ?: 5
        @Suppress("UNCHECKED_CAST")
        val audioAnnouncements = call.argument<Map<String, Any?>>("audioAnnouncements")

        val session = ActiveActivitySessionData(
            localSessionId = localSessionId,
            activityType = activityType,
            status = ActiveActivitySessionData.STATUS_RECORDING,
            startedAt = startedAt,
            connectionOrigin = connectionOrigin,
            connectionProfileId = connectionProfileId,
            heartRateDeviceId = heartRateDeviceId,
            powerDeviceId = powerDeviceId,
            cadenceDeviceId = cadenceDeviceId,
            currentSegmentIndex = 0,
            autoPauseEnabled = autoPauseEnabled,
            autoPauseDelaySeconds = autoPauseDelaySeconds,
            pauses = emptyList(),
        )
        try {
            store.saveSession(session)
            AnnouncementStateData.fromStartArguments(audioAnnouncements)?.let {
                store.saveAnnouncementState(it)
            }
        } catch (_: Exception) {
            // Nothing recorded yet: a half-written start must not be left
            // behind to reject every later start as `invalid_state`.
            try {
                store.clear()
            } catch (_: Exception) {
                // Best effort; the store reports its own failure below.
            }
            result.error(ActivityRecorderChannel.ERROR_STORE_WRITE, "Unable to persist the new recording", null)
            return
        }
        try {
            ActivityRecorderService.start(appContext, title, text)
        } catch (_: RuntimeException) {
            // The service never started, so no point was ever collected. Clear
            // the store rather than persisting an empty `failed` session:
            // leaving it behind makes `hasRecoverableData()` true forever, so
            // every later `start` is rejected with `invalid_state` and
            // recording stays broken until the process is restarted.
            store.clear()
            ActivityRecorderCoordinator.emitFailed(
                ActivityRecorderCoordinator.REASON_LOCATION_STREAM_FAILED,
            )
            result.error(ActivityRecorderChannel.ERROR_SERVICE, "Unable to start recorder service", null)
            return
        }
        ActivityRecorderCoordinator.emitSession(
            ActivityRecorderCoordinator.TYPE_STARTED,
            session,
        )
        result.success(null)
    }

    /** Pauses the active session and its collection. */
    fun pause(result: MethodChannel.Result) {
        val nowMillis = System.currentTimeMillis()
        // Atomic against the recorder thread's own session rewrites.
        val updated = store.updateSession { session ->
            session.copy(
                status = ActiveActivitySessionData.STATUS_PAUSED,
                pausedAt = SessionTiming.pauseStart(session, nowMillis),
                elapsedDurationSeconds = SessionTiming.elapsedSeconds(session, nowMillis),
                pausedAutomatically = false,
            )
        }
        if (updated == null) {
            result.error(ActivityRecorderChannel.ERROR_STATE, "No active session", null)
            return
        }
        ActivityRecorderService.pause(appContext)
        ActivityRecorderCoordinator.emitSession(
            ActivityRecorderCoordinator.TYPE_PAUSED,
            updated,
        )
        result.success(null)
    }

    /** Resumes the paused session, which stays paused when the service may not start. */
    fun resume(result: MethodChannel.Result) {
        val session = store.loadSession()
        if (session == null) {
            result.error(ActivityRecorderChannel.ERROR_STATE, "No active session", null)
            return
        }
        // The session stays paused, so it resumes once permission is back.
        RecorderLocationAccess.failure(appContext)?.let {
            replyLocationAccessFailure(result, it)
            return
        }
        val nowMillis = System.currentTimeMillis()
        val updated = store.updateSession { current -> resumedAt(current, nowMillis) }
        if (updated == null) {
            result.error(ActivityRecorderChannel.ERROR_STATE, "No active session", null)
            return
        }
        try {
            ActivityRecorderService.resume(appContext)
        } catch (_: RuntimeException) {
            // Started from the background or refused by the system (for
            // example ForegroundServiceStartNotAllowedException). Put the
            // paused session back so the stored state matches the idle
            // service and the user can retry; no `failed` event, since the
            // recording itself is intact.
            store.saveSession(session)
            result.error(ActivityRecorderChannel.ERROR_SERVICE, "Unable to resume recorder service", null)
            return
        }
        ActivityRecorderCoordinator.emitSession(
            ActivityRecorderCoordinator.TYPE_RESUMED,
            updated,
        )
        result.success(null)
    }

    /** The paused [session] recording again from [nowMillis]. */
    private fun resumedAt(session: ActiveActivitySessionData, nowMillis: Long) = session.copy(
        status = ActiveActivitySessionData.STATUS_RECORDING,
        resumedAt = IsoTime.format(Date(nowMillis)),
        pausedAt = null,
        pausedAutomatically = false,
        pauses = SessionTiming.pausesEndedAt(session, nowMillis),
    )

    /**
     * Completes the session, stops the service and replies with the session
     * map, or null without a session. Its points stay until Dart discards them.
     */
    fun stop(result: MethodChannel.Result) {
        val nowMillis = System.currentTimeMillis()
        // Mark the session completed before tearing the service down. The
        // collection guard in the recorder's fix pipeline drops any in-flight
        // fix once the status is no longer recording, so the recorder is
        // quiesced before Dart drains the store for completion.
        val updated = store.updateSession { session ->
            session.copy(
                status = ActiveActivitySessionData.STATUS_COMPLETED,
                endedAt = IsoTime.format(Date(nowMillis)),
                elapsedDurationSeconds = SessionTiming.elapsedSeconds(session, nowMillis),
                pauses = SessionTiming.pausesEndedAt(session, nowMillis),
            )
        }
        ActivityRecorderService.stop(appContext)
        if (updated != null) {
            ActivityRecorderCoordinator.emitSession(
                ActivityRecorderCoordinator.TYPE_STOPPED,
                updated,
            )
        }
        result.success(updated?.toMap())
    }

    /**
     * Marks a lap in the active session ([LapMarks.mark]) and replies with the
     * session map, unchanged when the press is ignored. The mark is written
     * under the store's lock, like a pause, so a fix, auto-pause or pause
     * rewriting the session at the same time cannot drop it. The running
     * service speaks the lap that closed; it is handed over before the reply,
     * so it is queued there by the time Flutter hears of the mark.
     */
    fun markLap(call: MethodCall, result: MethodChannel.Result) {
        if (!ActivityRecorderChannel.isSupportedVersion(call)) {
            result.error(ActivityRecorderChannel.ERROR_VERSION, "Unsupported payload version", null)
            return
        }
        var stored: ActiveActivitySessionData? = null
        val marked = try {
            store.updateSession { session ->
                stored = session
                if (session.isActive) LapMarks.mark(session, System.currentTimeMillis()) else null
            }
        } catch (_: Exception) {
            result.error(ActivityRecorderChannel.ERROR_STORE_WRITE, "Unable to persist the lap", null)
            return
        }
        val session = stored
        if (session == null || !session.isActive) {
            result.error(ActivityRecorderChannel.ERROR_STATE, "No active session", null)
            return
        }
        if (marked == null) {
            result.success(session.toMap())
            return
        }
        ActivityRecorderService.announceLap(marked.laps.size, marked.laps.last().elapsedSeconds)
        result.success(marked.toMap())
    }

    /**
     * Applies the auto-pause setting the user changed during the recording.
     * Turning it off while the recording is auto-paused resumes it: nothing
     * watches for movement any more.
     */
    fun updateAutoPause(call: MethodCall, result: MethodChannel.Result) {
        if (!ActivityRecorderChannel.isSupportedVersion(call)) {
            result.error(ActivityRecorderChannel.ERROR_VERSION, "Unsupported payload version", null)
            return
        }
        val enabled = call.argument<Boolean>("autoPauseEnabled")
        val delaySeconds = call.argument<Int>("autoPauseDelaySeconds")
        if (enabled == null || delaySeconds == null) {
            result.error(ActivityRecorderChannel.ERROR_ARGS, "Invalid auto-pause setting", null)
            return
        }
        val nowMillis = System.currentTimeMillis()
        var resumes = false
        val updated = try {
            // Atomic against the recorder thread's own session rewrites.
            store.updateSession { session ->
                if (!session.isActive) {
                    return@updateSession null
                }
                val changed = session.copy(autoPauseEnabled = enabled, autoPauseDelaySeconds = delaySeconds)
                resumes = !enabled && session.status == ActiveActivitySessionData.STATUS_PAUSED &&
                    session.pausedAutomatically
                if (resumes) resumedAt(changed, nowMillis) else changed
            }
        } catch (_: Exception) {
            result.error(ActivityRecorderChannel.ERROR_STORE_WRITE, "Unable to persist the auto-pause setting", null)
            return
        }
        if (updated == null) {
            result.error(ActivityRecorderChannel.ERROR_STATE, "No active session", null)
            return
        }
        ActivityRecorderService.autoPauseChanged(resumes)
        if (resumes) {
            ActivityRecorderCoordinator.emitSession(ActivityRecorderCoordinator.TYPE_AUTO_RESUMED, updated)
        }
        result.success(null)
    }

    /** Stops the service and deletes the stored recording. */
    fun discard(result: MethodChannel.Result) {
        ActivityRecorderService.stop(appContext)
        store.clear()
        ActivityRecorderCoordinator.emitRecoverableStateChanged(null)
        result.success(null)
    }

    /** Replies with the stored points from an offset on, at most the asked number. */
    fun drain(call: MethodCall, result: MethodChannel.Result) {
        if (!ActivityRecorderChannel.isSupportedVersion(call)) {
            result.error(ActivityRecorderChannel.ERROR_VERSION, "Unsupported payload version", null)
            return
        }
        val sinceOffset = call.argument<Int>("sinceOffset") ?: 0
        val limit = call.argument<Int>("limit")
        if (limit == null || limit <= 0) {
            result.error(ActivityRecorderChannel.ERROR_ARGS, "Missing or invalid limit", null)
            return
        }
        result.success(store.readPoints(sinceOffset, limit).map { it.toMap() })
    }

    /** Brings a stored recording back (see [SessionRecovery.recover]). */
    fun recover(result: MethodChannel.Result) {
        result.success(SessionRecovery.recover(appContext)?.toMap())
    }

    /**
     * Rejects a recorder start for location access that does not allow
     * recording. The event lets Dart report why (`permissionLost`,
     * `precisionRequired`), not a generic stream failure; it is delivered
     * after the reply, so it is the error Dart is left showing.
     */
    private fun replyLocationAccessFailure(result: MethodChannel.Result, reason: String) {
        ActivityRecorderCoordinator.emitFailed(reason)
        result.error(ActivityRecorderChannel.ERROR_SERVICE, "Precise location permission is not granted", null)
    }
}
