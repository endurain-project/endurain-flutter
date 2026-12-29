package com.endurain.endurain.wear

import android.util.Log
import androidx.annotation.StringRes
import com.endurain.endurain.activity.LapMarkData
import com.endurain.endurain.watchlink.WatchHeartRateReading
import com.endurain.endurain.watchlink.WatchRecordedPoint
import com.endurain.endurain.watchlink.WatchRecording
import com.endurain.endurain.watchlink.WatchSplitAlert
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.update
import kotlin.math.floor

/**
 * The state of the workout being recorded, shared by the recorder's
 * collaborators ([WorkoutStarter], [WorkoutFinisher], [WorkoutRestorer]):
 * the UI state, the timing [recording] and the GPS and heart-rate [track].
 *
 * Everything here is touched from the main thread only; the disk is reached
 * through the [writer], which performs the I/O on its own dispatcher and in
 * the order requested.
 */
internal class WorkoutSession(
    private val platform: WorkoutPlatform,
    val writer: RecordingWriter,
) {
    val state = MutableStateFlow(WorkoutUiState())
    val track = WorkoutTrack()

    var recording: WatchRecording? = null
        private set

    /** The moving time of Health Services' latest active-duration checkpoint; null before the first. */
    var activeDurationMillis: Long? = null
        private set

    /** When that checkpoint was made, in epoch milliseconds. */
    private var activeDurationAtMillis: Long? = null

    /** The distance last handed to the writer, so an unchanged one is not saved again. */
    private var persistedDistance: Double? = null

    /** The metrics as the ongoing activity last showed them, so an unchanged status is not posted again. */
    private var shownMetrics: ShownMetrics? = null

    /** Makes [newRecording], with its already saved points and heart-rate readings, the workout being recorded. */
    fun attach(
        newRecording: WatchRecording,
        savedPoints: List<WatchRecordedPoint>,
        savedHeartRate: List<WatchHeartRateReading>,
    ) {
        recording = newRecording
        track.reset(savedPoints, savedHeartRate)
        resetActiveDuration()
        persistedDistance = newRecording.lastDistanceMeters
        shownMetrics = null
        state.update {
            WorkoutUiState(
                phase = it.phase,
                activityType = newRecording.activityType,
                // The warm-up may already have reported the sensors' availability.
                locationStatus = it.locationStatus,
                heartRateStatus = it.heartRateStatus,
                missingMetrics = it.missingMetrics,
                recording = newRecording,
                // Health Services only sends the total when it changes, so
                // keep the last one known instead of showing 0.
                distanceMeters = newRecording.lastDistanceMeters,
            )
        }
    }

    fun detach() {
        recording = null
        track.reset()
        resetActiveDuration()
        persistedDistance = null
        shownMetrics = null
    }

    /** Keeps Health Services' active-duration checkpoint: [durationMillis] of moving time at [atMillis]. */
    fun noteActiveDuration(
        durationMillis: Long,
        atMillis: Long?,
    ) {
        activeDurationMillis = durationMillis
        activeDurationAtMillis = atMillis
    }

    private fun resetActiveDuration() {
        activeDurationMillis = null
        activeDurationAtMillis = null
    }

    /**
     * The moving milliseconds of the workout at [nowMillis]: the latest
     * checkpoint's duration plus the time the clock ran since it (a pause
     * after the checkpoint does not count), the same source [WorkoutFinisher]
     * takes the total from, so the last lap ends where the total does. Before
     * the first checkpoint it is the recording's own clock.
     */
    private fun movingMillis(
        current: WatchRecording,
        nowMillis: Long,
    ): Long {
        val checkpoint = activeDurationMillis
        val checkpointAt = activeDurationAtMillis
        return if (checkpoint != null && checkpointAt != null) {
            checkpoint + current.activeMillisBetween(checkpointAt, nowMillis)
        } else {
            current.elapsedMillis(nowMillis)
        }
    }

    /** The whole moving seconds of the workout at [nowMillis], the fraction dropped. */
    fun movingSeconds(nowMillis: Long): Int = recording?.let { (movingMillis(it, nowMillis) / 1000).toInt() } ?: 0

    /**
     * Presses Lap at [nowMillis] with the shown distance, saves the recording
     * at once (as a closed split is, so a restore keeps the mark) and returns
     * the recording's marks, or null when the press is ignored.
     */
    fun markLap(nowMillis: Long): List<LapMarkData>? {
        val current = recording ?: return null
        val lapped = current.lapped(nowMillis, movingSeconds(nowMillis), state.value.distanceMeters) ?: return null
        setRecording(lapped)
        return lapped.laps
    }

    /** Replaces the timing state (a pause or resume) and saves it. */
    fun setRecording(updated: WatchRecording) {
        val withDistance = updated.copy(lastDistanceMeters = state.value.distanceMeters)
        recording = withDistance
        persistedDistance = withDistance.lastDistanceMeters
        state.update { it.copy(recording = withDistance) }
        writer.postRecording(withDistance)
    }

    /**
     * Remembers [total] in the recording and saves it each time it passes
     * another multiple of [DISTANCE_SAVE_STEP_METERS], so a workout without
     * points or heart rate still keeps its distance for a recovery.
     */
    fun keepDistance(total: Double) {
        val current = recording ?: return
        val step = DISTANCE_SAVE_STEP_METERS
        val crossedStep = floor(total / step) > floor((current.lastDistanceMeters ?: 0.0) / step)
        val updated = current.copy(lastDistanceMeters = total)
        recording = updated
        if (crossedStep) {
            persistedDistance = total
            writer.postRecording(updated)
        }
    }

    /**
     * Feeds the shown distance and moving time as of [nowMillis] to the
     * recording's split tracker, and returns the alert of a split it closed.
     * A closed split is saved at once, so a restore does not alert it again;
     * the tracker's other changes are saved with the recording's next write.
     */
    fun trackSplits(nowMillis: Long): WatchSplitAlert? {
        val current = recording ?: return null
        val tracker = current.splits ?: return null
        val (next, alert) = tracker.update(state.value.distanceMeters ?: 0.0, movingMillis(current, nowMillis) / 1000.0)
        val updated = current.copy(splits = next)
        recording = updated
        if (alert != null) {
            persistedDistance = updated.lastDistanceMeters
            writer.postRecording(updated)
        }
        return alert
    }

    /**
     * Hands the unsaved points and heart-rate readings to the writer, with
     * the distance when it changed so a crash keeps it as well.
     */
    fun flushPoints() {
        val batch = track.drainUnsaved()
        val readings = track.drainUnsavedHeartRate()
        if (batch.isEmpty() && readings.isEmpty()) return
        val current = recording
        val distance = state.value.distanceMeters
        var updated: WatchRecording? = null
        if (current != null && distance != null && distance != persistedDistance) {
            updated = current.copy(lastDistanceMeters = distance)
            recording = updated
            persistedDistance = distance
        }
        writer.postPoints(batch, readings, updated)
    }

    /** Shows the active time, paused state and metrics in the ongoing activity, restarting the service. */
    fun updateServiceStatus() {
        val status = currentStatus() ?: return
        shownMetrics = ShownMetrics.of(status, platform.imperialUnits())
        try {
            platform.startService(status = status)
        } catch (error: Exception) {
            // Android can refuse this from the background; the workout goes on.
            Log.w(TAG, "Could not update the workout foreground service", error)
        }
    }

    /**
     * Shows new metrics in the ongoing activity. Only a change in what it
     * shows (the rounded distance or the heart rate) re-posts its
     * notification, so a distance creeping by a few metres posts nothing.
     */
    fun updateServiceMetrics() {
        val status = currentStatus() ?: return
        val shown = ShownMetrics.of(status, platform.imperialUnits())
        if (shown == shownMetrics) return
        shownMetrics = shown
        platform.updateStatus(status)
    }

    private fun currentStatus(): RecordingStatus? {
        val current = recording ?: return null
        val value = state.value
        return RecordingStatus(
            activeMillis = current.elapsedMillis(platform.nowMillis()),
            paused = current.isPaused,
            distanceMeters = value.distanceMeters,
            heartRateBpm = value.heartRateBpm,
        )
    }

    /** The metrics of a [RecordingStatus] as the ongoing activity shows them. */
    private data class ShownMetrics(val distance: WorkoutFormat.Distance?, val heartRateBpm: Int?) {
        companion object {
            fun of(
                status: RecordingStatus,
                imperial: Boolean,
            ) = ShownMetrics(status.distanceMeters?.let { WorkoutFormat.distance(it, imperial) }, status.heartRateBpm)
        }
    }

    /** Records which of [metrics] the workout leaves out because their permission is denied. */
    fun noteMissingPermissions(metrics: Set<WorkoutMetric>) {
        val missing = ExercisePermissions.missing(metrics, platform.sdkInt, platform::isGranted)
        state.update { it.copy(missingMetrics = missing) }
    }

    fun queueFailed() {
        state.update { it.copy(errorMessage = R.string.queue_failed) }
    }

    fun fail(@StringRes message: Int) {
        state.update { WorkoutUiState(errorMessage = message) }
    }

    private companion object {
        /** The recording is saved each time the distance passes another multiple of this (as on the Apple Watch). */
        const val DISTANCE_SAVE_STEP_METERS = 100.0
    }
}
