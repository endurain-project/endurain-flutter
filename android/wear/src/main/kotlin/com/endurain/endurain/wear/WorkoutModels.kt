package com.endurain.endurain.wear

import androidx.annotation.StringRes
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchRecording
import com.endurain.endurain.watchlink.WatchSplitAlert
import java.io.IOException

sealed interface WorkoutPhase {
    data object Idle : WorkoutPhase

    data object Starting : WorkoutPhase

    /**
     * Another app is recording a workout, which starting ours ends. Waits for
     * the user to confirm ([WorkoutRecorder.confirmTakeover]) or back out.
     */
    data object ConfirmingTakeover : WorkoutPhase

    /**
     * Counting down to the start. The exercise is prepared (sensors warming
     * up, [ExerciseService] keeping the app alive) but nothing records yet.
     */
    data class CountingDown(val endsAtMillis: Long) : WorkoutPhase

    data class Active(val paused: Boolean) : WorkoutPhase

    data object Ending : WorkoutPhase

    data class Finished(val summary: WorkoutSummary) : WorkoutPhase
}

data class WorkoutSummary(
    val activityType: WatchActivityType,
    val endedAtMillis: Long,
    val elapsedMillis: Long,
    val distanceMeters: Double?,
    val hasRoute: Boolean,
    /** Total kilocalories burned, when Health Services reported them; none for a workout finished after its exercise was lost. */
    val caloriesKilocalories: Double? = null,
    /** Every lap, the last one ending with the workout; none without a Lap press. */
    val laps: List<WatchLap> = emptyList(),
)

data class WorkoutUiState(
    val phase: WorkoutPhase = WorkoutPhase.Idle,
    val activityType: WatchActivityType? = null,
    val recording: WatchRecording? = null,
    val distanceMeters: Double? = null,
    val heartRateBpm: Int? = null,
    /** The last speed reported; the screens show it through [shownSpeed]. */
    val speed: SpeedSample? = null,
    /** Total kilocalories burned since the start, resting and active. */
    val caloriesKilocalories: Double? = null,
    /** Metrics the workout leaves out because their permission is denied. */
    val missingMetrics: Set<WorkoutMetric> = emptySet(),
    val locationStatus: SensorStatus = SensorStatus.UNKNOWN,
    val heartRateStatus: SensorStatus = SensorStatus.UNKNOWN,
    @StringRes val errorMessage: Int? = null,
    /** The split just closed or lap just marked, shown on the active screen for [WorkoutRecorder.CARD_MILLIS]. */
    val card: WorkoutCard? = null,
)

/** A card the active screen shows in place of the metrics for a few seconds. */
sealed interface WorkoutCard {
    /** The split just closed. */
    data class Split(val alert: WatchSplitAlert) : WorkoutCard

    /** The lap just marked. */
    data class Lap(val lap: WatchLap) : WorkoutCard
}

/** Receives the finished workout's handoff envelope. */
fun interface HandoffSink {
    @Throws(IOException::class)
    fun enqueue(
        data: ByteArray,
        sessionId: String,
    )
}

/** Keeps the summary of the last workout queued for the phone, which the tile and complication show. */
fun interface LastWorkoutSink {
    fun save(summary: WorkoutSummary)
}
