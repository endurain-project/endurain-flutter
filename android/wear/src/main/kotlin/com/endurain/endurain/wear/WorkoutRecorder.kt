package com.endurain.endurain.wear

import android.content.Context
import android.util.Log
import androidx.annotation.StringRes
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchRecordingStore
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.io.File

/**
 * Records one outdoor workout through an [ExerciseGateway] (Health Services)
 * and hands it to the phone.
 *
 * Health Services owns the exercise (GPS, heart rate, distance) and keeps it
 * running even if this process dies; [ExerciseService] keeps the process in
 * the foreground meanwhile. GPS fixes are written to a durable
 * [WatchRecordingStore] as they arrive (off the main thread, through a
 * [RecordingWriter]), so a crash costs at most a few
 * seconds of track. On finish the session is turned into a handoff envelope
 * and queued in the [HandoffSink] (the [PhoneLink] outbox).
 */
class WorkoutRecorder(
    private val gateway: ExerciseGateway,
    private val store: WatchRecordingStore,
    handoffs: HandoffSink,
    lastWorkout: LastWorkoutSink,
    private val platform: WorkoutPlatform,
    private val countdownSetting: CountdownSetting,
    phoneSettings: WatchSettingsStore,
    private val scope: CoroutineScope,
    restoreBackoffMillis: List<Long> = RESTORE_BACKOFF_MILLIS,
    ioDispatcher: CoroutineDispatcher = Dispatchers.IO,
    endTimeoutMillis: Long = END_TIMEOUT_MILLIS,
    countdownTickMillis: Long = CountdownController.TICK_MILLIS,
) {
    constructor(
        context: Context,
        phoneLink: PhoneLink,
        lastWorkout: LastWorkoutSink,
        phoneSettings: WatchSettingsStore,
    ) : this(
        gateway = HealthServicesExerciseGateway(context),
        store = WatchRecordingStore(File(context.applicationContext.noBackupFilesDir, "watch_recording")),
        handoffs = phoneLink,
        lastWorkout = lastWorkout,
        platform = AndroidWorkoutPlatform(context),
        countdownSetting = StartCountdownSettings(context),
        phoneSettings = phoneSettings,
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate),
    )

    private val session = WorkoutSession(platform, RecordingWriter(store, scope, ioDispatcher))
    private val mutableState get() = session.state
    val state: StateFlow<WorkoutUiState> = session.state.asStateFlow()

    private val mutableCountdownSeconds = MutableStateFlow(countdownSetting.seconds)

    /** Seconds counted down before a workout starts, saved on the watch. */
    val countdownSeconds: StateFlow<Int> = mutableCountdownSeconds.asStateFlow()

    private val subscription =
        ExerciseSubscription(
            gateway,
            scope,
            object : ExerciseListener {
                override fun onUpdate(snapshot: ExerciseSnapshot) {
                    handle(snapshot)
                }

                override fun onAvailabilityChanged(
                    metric: WorkoutMetric,
                    status: SensorStatus,
                ) {
                    when (metric) {
                        WorkoutMetric.LOCATION -> mutableState.update { it.copy(locationStatus = status) }
                        WorkoutMetric.HEART_RATE -> mutableState.update { it.copy(heartRateStatus = status) }
                        WorkoutMetric.DISTANCE, WorkoutMetric.SPEED, WorkoutMetric.CALORIES -> Unit
                    }
                }

                override fun onRegistrationFailed(error: Throwable) {
                    Log.w(TAG, "Could not receive exercise updates", error)
                    // Without its updates no fix, pause or end reaches the
                    // recorder, so it would show a workout that records nothing.
                    stopEarly(R.string.workout_stopped)
                }
            },
        )

    private val finisher =
        WorkoutFinisher(
            session = session,
            gateway = gateway,
            handoff = WorkoutHandoff(store, handoffs, lastWorkout),
            platform = platform,
            subscription = subscription,
            scope = scope,
            endTimeoutMillis = endTimeoutMillis,
        )

    private val starter =
        WorkoutStarter(
            session = session,
            finisher = finisher,
            gateway = gateway,
            platform = platform,
            subscription = subscription,
            countdownSeconds = countdownSeconds,
            phoneSettings = phoneSettings,
            scope = scope,
            countdownTickMillis = countdownTickMillis,
        )

    private val restorer =
        WorkoutRestorer(
            session = session,
            store = store,
            gateway = gateway,
            finisher = finisher,
            subscription = subscription,
            scope = scope,
            backoffMillis = restoreBackoffMillis,
        )

    fun start(type: WatchActivityType) {
        if (mutableState.value.phase != WorkoutPhase.Idle) return
        // A saved recording whose restore failed is still on disk; a new
        // workout would overwrite it. Dismissing the error retries the restore.
        if (restorer.failed) return
        starter.start(type)
    }

    /** Starts the workout that [start] held back until the user agreed to end the other app's. */
    fun confirmTakeover() = starter.confirmTakeover()

    /** Backs out of starting while another app's workout runs. */
    fun cancelTakeover() = starter.cancelTakeover()

    /** Whether a workout is saved on disk (recording, or waiting to be finished). */
    fun hasSavedRecording(): Boolean = store.hasRecording()

    /** Cycles the countdown through [StartCountdown.OPTIONS]. */
    fun cycleCountdown() {
        val next = StartCountdown.next(countdownSeconds.value)
        countdownSetting.seconds = next
        mutableCountdownSeconds.value = next
    }

    /** Starts the workout now instead of waiting for the countdown. */
    fun skipCountdown() = starter.skipCountdown()

    /** Stops the countdown without recording anything. */
    fun cancelCountdown() = starter.cancelCountdown()

    /** Set from the user's resume until the exercise runs again, so that resume does not vibrate as an automatic one. */
    private var resumeRequested = false

    fun pause() {
        scope.launchLogged("pause the exercise") { gateway.pause() }
    }

    fun resume() {
        resumeRequested = true
        scope.launchLogged("resume the exercise") { gateway.resume() }
    }

    fun end() = finisher.end()

    fun dismissSummary() {
        if (mutableState.value.phase is WorkoutPhase.Finished) {
            mutableState.update { WorkoutUiState() }
        }
    }

    fun dismissError() {
        mutableState.update { it.copy(errorMessage = null) }
        restorer.retry()
    }

    /**
     * Called at launch: re-attaches to an exercise Health Services kept
     * running while the process was dead, or finishes and sends a recording
     * whose exercise is gone. See [WorkoutRestorer].
     */
    fun restoreUnfinishedRecording() = restorer.restore()

    /**
     * Called when the app comes on screen: starts the foreground service of a
     * running workout again. Android can refuse that start while the app is in
     * the background, as after the process died, and allows it now.
     */
    fun onAppShown() {
        if (state.value.phase is WorkoutPhase.Active) session.updateServiceStatus()
    }

    // MARK: - Exercise updates

    /**
     * Stops the countdown or the workout, which cannot go on, and tells the
     * user [why]. The Apple Watch app stops its workout the same way when its
     * session fails.
     */
    private fun stopEarly(
        @StringRes why: Int,
    ) {
        when (mutableState.value.phase) {
            is WorkoutPhase.CountingDown -> {
                starter.cancelCountdown()
                session.fail(why)
            }
            // The start is still running: stop the countdown or workout it begins.
            WorkoutPhase.Starting ->
                scope.launch {
                    mutableState.first { it.phase != WorkoutPhase.Starting }
                    stopEarly(why)
                }
            is WorkoutPhase.Active, WorkoutPhase.Ending -> finisher.endUnreported(why)
            WorkoutPhase.Idle, WorkoutPhase.ConfirmingTakeover, is WorkoutPhase.Finished -> Unit
        }
    }

    /** Applies a Health Services update; runs on the main thread, writes go through the session's writer. */
    private fun handle(snapshot: ExerciseSnapshot) {
        val phase = mutableState.value.phase
        if (snapshot.state == GatewayExerciseState.ENDED && phase !is WorkoutPhase.Active && phase != WorkoutPhase.Ending) {
            // The exercise ended before the workout runs. This app's own
            // request can only be about an earlier countdown.
            if (snapshot.endReason != GatewayEndReason.USER) stopEarly(message(snapshot.endReason))
            return
        }
        val current = session.recording ?: return

        var flushNeeded = false
        for (sample in snapshot.heartRates) {
            if (session.track.noteHeartRate(sample.bpm, sample.atMillis, current)) flushNeeded = true
        }
        snapshot.heartRates.lastOrNull()?.let { newest ->
            mutableState.update { it.copy(heartRateBpm = newest.bpm) }
        }
        snapshot.distanceTotalMeters?.let { total ->
            mutableState.update { it.copy(distanceMeters = total) }
            session.keepDistance(total)
        }
        snapshot.speed?.let { speed ->
            mutableState.update { it.copy(speed = speed) }
        }
        snapshot.caloriesTotal?.let { calories ->
            mutableState.update { it.copy(caloriesKilocalories = calories) }
        }
        snapshot.activeDurationMillis?.let { session.noteActiveDuration(it, snapshot.activeDurationAtMillis) }

        if (session.track.add(snapshot.locations, current)) flushNeeded = true

        val now = platform.nowMillis()
        if (!current.isPaused && snapshot.state == GatewayExerciseState.ACTIVE) {
            session.trackSplits(now)?.let { showCard(WorkoutCard.Split(it)) }
        }
        if (flushNeeded) session.flushPoints()

        val pausing = snapshot.state == GatewayExerciseState.PAUSED || snapshot.state == GatewayExerciseState.AUTO_PAUSED
        // A pause or resume reported while the workout ends still counts for
        // its clock, but the workout stays ending: the user asked for the end.
        when {
            snapshot.state == GatewayExerciseState.ENDED ->
                scope.launch {
                    // Ending means the user asked for it; otherwise something else ended it.
                    if (phase == WorkoutPhase.Ending) finisher.finish() else finisher.finishEndedEarly(message(snapshot.endReason))
                }
            pausing && !current.isPaused -> {
                val automatically = snapshot.state == GatewayExerciseState.AUTO_PAUSED
                resumeRequested = false
                session.flushPoints()
                session.setRecording(current.paused(now, automatically))
                if (phase == WorkoutPhase.Ending) return
                mutableState.update { it.copy(phase = WorkoutPhase.Active(paused = true)) }
                session.updateServiceStatus()
                if (automatically) platform.vibrateAutoPause()
            }
            snapshot.state == GatewayExerciseState.ACTIVE && current.isPaused -> {
                val automatically = current.pausedAutomatically && !resumeRequested
                resumeRequested = false
                session.setRecording(current.resumed(now))
                if (phase == WorkoutPhase.Ending) return
                mutableState.update { it.copy(phase = WorkoutPhase.Active(paused = false)) }
                session.updateServiceStatus()
                if (automatically) platform.vibrateStart()
            }
            // A pause or resume above already showed the new metrics.
            else -> session.updateServiceMetrics()
        }
    }

    /** What to tell the user about an exercise that ended for [reason], which they did not ask for. */
    @StringRes
    private fun message(reason: GatewayEndReason?): Int =
        when (reason) {
            GatewayEndReason.OTHER_APP -> R.string.workout_ended_by_other_app
            GatewayEndReason.PERMISSION_LOST -> R.string.workout_ended_permission_lost
            GatewayEndReason.PAUSED_TOO_LONG -> R.string.workout_ended_paused_too_long
            GatewayEndReason.USER, GatewayEndReason.OTHER, null -> R.string.workout_stopped
        }

    /**
     * Marks a lap at this moment, when the workout runs. Vibrates and shows
     * the lap's card; a press the lap rule ignores does nothing.
     */
    fun lap() {
        if (mutableState.value.phase != WorkoutPhase.Active(paused = false)) return
        if (session.recording?.isPaused != false) return
        val laps = session.markLap(platform.nowMillis()) ?: return
        showCard(WorkoutCard.Lap(watchLaps(laps).last()))
    }

    private var cardTimer: Job? = null

    /**
     * Vibrates and shows [card], a split just closed or a lap just marked,
     * for [CARD_MILLIS]. One card shows at a time: a new one replaces the
     * shown one, and the timer clears only the card it started for.
     */
    private fun showCard(card: WorkoutCard) {
        platform.vibrateSplit()
        mutableState.update { it.copy(card = card) }
        cardTimer?.cancel()
        cardTimer =
            scope.launch {
                delay(CARD_MILLIS)
                mutableState.update { if (it.card == card) it.copy(card = null) else it }
            }
    }

    companion object {
        /** How long the active screen shows a split's or lap's card before its metrics again. */
        const val CARD_MILLIS = 5_000L

        /** How long to wait for Health Services to report the end before finishing anyway. */
        const val END_TIMEOUT_MILLIS = 20_000L

        /** Waits between attempts to ask Health Services who owns the exercise at launch. */
        val RESTORE_BACKOFF_MILLIS = listOf(1_000L, 2_000L, 4_000L, 8_000L)
    }
}
