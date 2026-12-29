package com.endurain.endurain.wear

import android.util.Log
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchRecording
import com.endurain.endurain.watchlink.WatchSplitInterval
import com.endurain.endurain.watchlink.WatchSplitTracker
import com.endurain.endurain.watchlink.WatchSplitUnit
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.util.UUID

/**
 * Starts a workout: queues a finished one still waiting for that, checks
 * what the watch can record, asks before taking over another app's workout,
 * runs the optional countdown and begins the exercise.
 */
internal class WorkoutStarter(
    private val session: WorkoutSession,
    private val finisher: WorkoutFinisher,
    private val gateway: ExerciseGateway,
    private val platform: WorkoutPlatform,
    private val subscription: ExerciseSubscription,
    private val countdownSeconds: StateFlow<Int>,
    private val phoneSettings: WatchSettingsStore,
    private val scope: CoroutineScope,
    countdownTickMillis: Long,
) {
    private val countdown =
        CountdownController(
            scope = scope,
            nowMillis = platform::nowMillis,
            onCue = platform::vibrateTick,
            onFinished = ::finishCountdown,
            tickMillis = countdownTickMillis,
        )

    /** A start waiting for the takeover confirmation or the countdown. */
    private data class PlannedStart(
        val type: WatchActivityType,
        val metrics: Set<WorkoutMetric>,
        val autoPauseSupported: Boolean,
        /** The splits Health Services can report as they close. */
        val splitMilestones: Set<WatchSplitUnit>,
    )

    private var pendingStart: PlannedStart? = null

    /** Whether the start flow prepared or started an exercise that [failStart] must end. */
    private var exerciseNeedsEnding = false

    fun start(type: WatchActivityType) {
        session.state.update { it.copy(phase = WorkoutPhase.Starting, errorMessage = null) }
        exerciseNeedsEnding = false
        scope.launch {
            try {
                if (!finisher.queueKeptWorkout()) {
                    session.fail(R.string.queue_failed)
                    return@launch
                }
                val support = gateway.support(type)
                if (support == null) {
                    session.fail(R.string.exercise_unsupported)
                    return@launch
                }
                // Only location is required to start, so leave out what the
                // user declined: Health Services rejects the whole exercise
                // when a requested data type lacks its permission. The warm-up
                // types derive from these, so they are filtered too.
                val metrics =
                    ExercisePermissions.permitted(platform.sdkInt, platform::isGranted)
                        .filter { it in support.metrics }
                        .toSet()
                session.noteMissingPermissions(support.metrics)
                // A distance split needs the distance itself.
                val splitMilestones =
                    support.splitMilestones
                        .filter { it != WatchSplitUnit.DISTANCE || WorkoutMetric.DISTANCE in metrics }
                        .toSet()
                val plan = PlannedStart(type, metrics, support.autoPause, splitMilestones)

                if (gateway.otherAppHasExerciseOrFalse()) {
                    // Starting would end that workout: ask first.
                    pendingStart = plan
                    session.state.update { it.copy(phase = WorkoutPhase.ConfirmingTakeover, activityType = type) }
                    return@launch
                }
                proceedStart(plan)
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                failStart(error)
            }
        }
    }

    /** Starts the workout that [start] held back until the user agreed to end the other app's. */
    fun confirmTakeover() {
        if (session.state.value.phase != WorkoutPhase.ConfirmingTakeover) return
        val plan = pendingStart ?: return
        pendingStart = null
        session.state.update { it.copy(phase = WorkoutPhase.Starting) }
        scope.launch {
            try {
                proceedStart(plan)
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                failStart(error)
            }
        }
    }

    /** Backs out of starting while another app's workout runs. */
    fun cancelTakeover() {
        if (session.state.value.phase != WorkoutPhase.ConfirmingTakeover) return
        pendingStart = null
        session.state.update { WorkoutUiState() }
    }

    private suspend fun proceedStart(plan: PlannedStart) {
        val seconds = countdownSeconds.value
        if (seconds > 0) {
            beginCountdown(plan, seconds)
        } else {
            beginExercise(plan)
        }
    }

    // MARK: - Countdown

    /** Starts the workout now instead of waiting for the countdown. */
    fun skipCountdown() {
        if (session.state.value.phase !is WorkoutPhase.CountingDown) return
        countdown.cancel()
        scope.launch { finishCountdown() }
    }

    /** Stops the countdown without recording anything. */
    fun cancelCountdown() {
        if (session.state.value.phase !is WorkoutPhase.CountingDown) return
        countdown.cancel()
        pendingStart = null
        session.state.update { WorkoutUiState() }
        platform.stopService()
        // Ends the prepared exercise so the sensors stop warming up.
        subscription.unregister()
        scope.launchLogged("end the prepared exercise") { gateway.end() }
    }

    private suspend fun beginCountdown(
        plan: PlannedStart,
        seconds: Int,
    ) {
        // Registered first so the warm-up's GPS availability reaches the screen.
        subscription.register()
        try {
            gateway.prepare(plan.type, plan.metrics)
            exerciseNeedsEnding = true
        } catch (error: CancellationException) {
            throw error
        } catch (error: Exception) {
            // Only the warm-up is lost: the countdown and the workout still run.
            Log.w(TAG, "Could not prepare the exercise", error)
        }
        // Keeps the app alive while the wrist is down during the countdown.
        platform.startService(countingDown = true)
        pendingStart = plan
        val endsAt = platform.nowMillis() + seconds * 1000L
        session.state.update {
            it.copy(phase = WorkoutPhase.CountingDown(endsAt), activityType = plan.type)
        }
        countdown.start(endsAt)
    }

    private suspend fun finishCountdown() {
        if (session.state.value.phase !is WorkoutPhase.CountingDown) return
        val plan = pendingStart ?: return
        pendingStart = null
        session.state.update { it.copy(phase = WorkoutPhase.Starting) }
        try {
            beginExercise(plan)
            platform.vibrateStart()
        } catch (error: CancellationException) {
            throw error
        } catch (error: Exception) {
            failStart(error)
        }
    }

    // MARK: - Starting

    private suspend fun beginExercise(plan: PlannedStart) {
        // The phone's choice is read now, so one that arrived during the
        // countdown applies; until the phone shares one, auto-pause stays off.
        val wantsAutoPause = phoneSettings.autoPauseEnabled() == true
        val autoPause = wantsAutoPause && plan.autoPauseSupported
        // The split stays the one resolved here for the whole workout, in
        // the units the watch shows, and so does the account: one the phone
        // signs in or switches to mid-workout does not take it over.
        val splitInterval =
            WatchSplitInterval.resolve(phoneSettings.splitIntervals(), plan.type, platform.imperialUnits())
        val newRecording =
            WatchRecording(
                UUID.randomUUID().toString(),
                plan.type,
                platform.nowMillis(),
                autoPauseEnabled = autoPause,
                autoPauseUnavailable = wantsAutoPause && !plan.autoPauseSupported,
                splits = WatchSplitTracker(splitInterval),
                account = phoneSettings.account(),
            )
        session.writer.begin(newRecording)
        session.attach(newRecording, emptyList(), emptyList())
        subscription.register()
        gateway.start(plan.type, plan.metrics, autoPause)
        exerciseNeedsEnding = true
        // After a countdown the service is already in the foreground; this
        // only switches its notification to "recording". Android can refuse
        // the call when the countdown ended with the app in the background,
        // which must not fail a workout Health Services is already recording.
        session.updateServiceStatus()
        exerciseNeedsEnding = false
        session.state.update { it.copy(phase = WorkoutPhase.Active(paused = false)) }
        if (splitInterval.unit in plan.splitMilestones) {
            // Added once the workout runs, not with its start, which Health
            // Services would refuse as a whole. Without the milestone a split
            // alerts with the next update.
            scope.launchLogged("follow the splits") { gateway.addSplitMilestone(splitInterval) }
        }
    }

    private fun failStart(error: Exception) {
        Log.w(TAG, "Could not start a workout", error)
        platform.stopService()
        session.writer.postClear()
        session.detach()
        subscription.unregister()
        if (exerciseNeedsEnding) {
            // Nothing records it any more: end the prepared or started
            // exercise so Health Services does not keep the sensors on.
            exerciseNeedsEnding = false
            scope.launchLogged("end the exercise") { gateway.end() }
        }
        session.fail(R.string.start_failed)
    }
}
