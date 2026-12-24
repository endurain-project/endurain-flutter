package com.endurain.endurain.wear

import android.util.Log
import com.endurain.endurain.watchlink.WatchHandoffBuilder
import com.endurain.endurain.watchlink.WatchHeartRateReading
import com.endurain.endurain.watchlink.WatchRecordedPoint
import com.endurain.endurain.watchlink.WatchRecording
import com.endurain.endurain.watchlink.WatchRecordingStore
import com.endurain.endurain.watchlink.WatchSavedRecording
import java.io.IOException

/** What became of a recording whose exercise is gone. */
internal enum class InterruptedHandoff {
    QUEUED,

    /** Nothing was recorded: the recording was cleared, not sent. */
    DROPPED,

    /** It could not be queued and stays on disk for the next start or launch. */
    FAILED,
}

/**
 * Turns a recorded workout into a handoff envelope and queues it for the
 * phone, then keeps its summary as the last workout.
 */
internal class WorkoutHandoff(
    private val store: WatchRecordingStore,
    private val handoffs: HandoffSink,
    private val lastWorkout: LastWorkoutSink,
) {
    /**
     * Queues the workout [summary] describes and clears its saved recording;
     * false when it could not be queued.
     */
    fun enqueue(
        recording: WatchRecording,
        points: List<WatchRecordedPoint>,
        heartRate: List<WatchHeartRateReading>,
        summary: WorkoutSummary,
    ): Boolean =
        try {
            val data =
                WatchHandoffBuilder.bytes(
                    recording,
                    points,
                    heartRate,
                    summary.distanceMeters,
                    summary.endedAtMillis,
                    summary.elapsedMillis,
                )
            handoffs.enqueue(data, recording.sessionId)
            store.clear()
            lastWorkout.save(summary)
            true
        } catch (error: IOException) {
            // The recording stays on disk; the next start or launch queues it
            // again (WorkoutFinisher.queueKeptWorkout, WorkoutRestorer).
            Log.w(TAG, "Could not queue the workout", error)
            false
        }

    /** Queues a recording whose exercise is gone. */
    fun enqueueInterrupted(savedRecording: WatchSavedRecording): InterruptedHandoff {
        val (saved, savedPoints, savedHeartRate) = savedRecording
        val end = WatchHandoffBuilder.endOfInterruptedRecording(saved, savedPoints, savedHeartRate)
        val elapsed = saved.elapsedMillis(end)
        if (savedPoints.isEmpty() && savedHeartRate.isEmpty() && elapsed < 1000) {
            store.clear()
            return InterruptedHandoff.DROPPED
        }
        val summary =
            WorkoutSummary(
                activityType = saved.activityType,
                endedAtMillis = end,
                elapsedMillis = elapsed,
                distanceMeters = saved.lastDistanceMeters,
                hasRoute = savedPoints.isNotEmpty(),
            )
        return if (enqueue(saved, savedPoints, savedHeartRate, summary)) InterruptedHandoff.QUEUED else InterruptedHandoff.FAILED
    }
}
