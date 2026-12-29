package com.endurain.endurain.wear

import android.util.Log
import androidx.annotation.StringRes
import com.endurain.endurain.watchlink.WatchSavedRecording
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

/**
 * Ends the workout and turns it into a handoff for the phone: the user's
 * end request, the timeout when Health Services never reports it, and the
 * hand-off of a recording whose exercise is gone.
 */
internal class WorkoutFinisher(
    private val session: WorkoutSession,
    private val gateway: ExerciseGateway,
    private val handoff: WorkoutHandoff,
    private val platform: WorkoutPlatform,
    private val subscription: ExerciseSubscription,
    private val scope: CoroutineScope,
    private val endTimeoutMillis: Long,
) {
    /** Finishes with what was recorded when Health Services never reports the end. */
    private var endTimeout: Job? = null

    /**
     * Queues the finished workout that could not be queued, and is still the
     * saved recording; null when there is none.
     */
    private var queueKept: (suspend () -> Boolean)? = null

    /**
     * Queues the finished workout an earlier try could not. False when that
     * fails again: a new workout must not start then, because it would
     * replace the saved recording.
     */
    suspend fun queueKeptWorkout(): Boolean = queueKept?.invoke() ?: true

    fun end() {
        if (session.state.value.phase !is WorkoutPhase.Active) return
        session.state.update { it.copy(phase = WorkoutPhase.Ending) }
        scope.launch {
            try {
                gateway.end()
                // Normally the ENDED update has finished the workout by now. If it
                // never comes (the callback failed to register), do not wait forever.
                if (session.state.value.phase == WorkoutPhase.Ending) scheduleEndTimeout()
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                // The exercise is gone already: finish with what was recorded.
                Log.w(TAG, "Could not end the exercise", error)
                finish()
            }
        }
    }

    /**
     * Ends a workout no update will report the end of (see [WorkoutRecorder]):
     * it is finished at once with what was recorded, and the user is told
     * [why]. A workout that is not running or ending is left alone.
     */
    fun endUnreported(
        @StringRes why: Int,
    ) {
        val phase = session.state.value.phase
        if (phase !is WorkoutPhase.Active && phase != WorkoutPhase.Ending) return
        session.state.update { it.copy(phase = WorkoutPhase.Ending) }
        scope.launch {
            // While ending, [end] has already asked Health Services to end it.
            if (phase is WorkoutPhase.Active) {
                try {
                    gateway.end()
                } catch (error: CancellationException) {
                    throw error
                } catch (error: Exception) {
                    Log.w(TAG, "Could not end the exercise", error)
                }
            }
            // A reported end finished the workout meanwhile, so the updates came.
            if (session.recording == null) return@launch
            if (phase is WorkoutPhase.Active) {
                finishEndedEarly(why)
            } else if (finish()) {
                session.state.update { it.copy(errorMessage = why) }
            }
        }
    }

    /**
     * Finishes a workout the user did not end and tells them [why], also with
     * a notification, since they may not be looking at the watch. One that
     * could not be queued keeps the message of that instead.
     */
    suspend fun finishEndedEarly(
        @StringRes why: Int,
    ) {
        if (!finish()) return
        session.state.update { it.copy(errorMessage = why) }
        platform.notifyWorkoutEndedEarly()
    }

    private fun scheduleEndTimeout() {
        endTimeout?.cancel()
        endTimeout =
            scope.launch {
                delay(endTimeoutMillis)
                // finish() cancels the pending timeout; this job must not cancel itself.
                endTimeout = null
                if (session.state.value.phase == WorkoutPhase.Ending) {
                    Log.w(TAG, "The exercise end was never reported")
                    finish()
                }
            }
    }

    /**
     * Saves the last points and readings, queues the handoff and clears the saved
     * recording, all off the main thread; the screen shows "ending" meanwhile.
     * The recording is detached first, so a second call (or a late update)
     * finds nothing to finish. Returns whether this call queued the workout.
     */
    suspend fun finish(): Boolean {
        val current = session.recording ?: return false
        endTimeout?.cancel()
        endTimeout = null
        val unsaved = session.track.drainUnsaved()
        val unsavedHeartRate = session.track.drainUnsavedHeartRate()
        subscription.unregister()
        platform.stopService()

        val end = platform.nowMillis()
        val elapsed = session.activeDurationMillis ?: current.elapsedMillis(end)
        val recorded = session.track.points()
        val heartRate = session.track.heartRate()
        val distance = session.state.value.distanceMeters
        val calories = session.state.value.caloriesKilocalories
        session.detach()
        session.state.update { it.copy(phase = WorkoutPhase.Ending) }

        val summary =
            WorkoutSummary(
                activityType = current.activityType,
                endedAtMillis = end,
                elapsedMillis = elapsed,
                distanceMeters = distance,
                hasRoute = recorded.isNotEmpty(),
                caloriesKilocalories = calories,
                laps = if (current.laps.isEmpty()) emptyList() else watchLaps(current.laps, LapEnd((elapsed / 1000).toInt(), distance)),
            )
        val queued =
            queue(
                before = {
                    session.writer.appendInOrder(unsaved)
                    session.writer.appendHeartRateInOrder(unsavedHeartRate)
                },
                enqueue = { handoff.enqueue(current, recorded, heartRate, summary) },
            )
        session.state.update {
            WorkoutUiState(
                phase = WorkoutPhase.Finished(summary),
                errorMessage = if (queued) null else R.string.queue_failed,
            )
        }
        return queued
    }

    /**
     * Runs [before] and [enqueue] off the main thread. When the workout could
     * not be queued, [enqueue] alone is kept for [queueKeptWorkout].
     */
    private suspend fun queue(
        before: () -> Unit = {},
        enqueue: () -> Boolean,
    ): Boolean {
        val queued =
            try {
                session.writer.submit {
                    before()
                    enqueue()
                }
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                Log.w(TAG, "Could not queue the workout", error)
                false
            }
        queueKept = if (queued) null else ({ queue(enqueue = enqueue) })
        return queued
    }

    /**
     * Queues a saved recording whose exercise is gone, and tells the user,
     * who did not end it and may not be looking at the watch. False when it
     * could not be queued.
     */
    suspend fun finishInterrupted(saved: WatchSavedRecording): Boolean {
        // A sticky restart may have put the service back in the foreground
        // for a workout that no longer runs: drop its notification.
        platform.stopService()
        val outcome =
            try {
                session.writer.submit { handoff.enqueueInterrupted(saved) }
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                Log.w(TAG, "Could not queue the interrupted workout", error)
                InterruptedHandoff.FAILED
            }
        // The exercise is gone, so the notice to return to it is stale
        // whatever became of the recording. Clearing it after the queue step,
        // on the main thread, means ExerciseService (which posts it only while
        // a recording is saved) cannot post it again for a cleared one.
        platform.clearWorkoutInterrupted()
        when (outcome) {
            InterruptedHandoff.QUEUED -> platform.notifyWorkoutEndedEarly()
            InterruptedHandoff.FAILED -> session.queueFailed()
            InterruptedHandoff.DROPPED -> Unit
        }
        queueKept = if (outcome == InterruptedHandoff.FAILED) ({ finishInterrupted(saved) }) else null
        return outcome != InterruptedHandoff.FAILED
    }
}
