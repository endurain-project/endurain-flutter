package com.endurain.endurain.wear

import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchRecording
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * test/fixtures/watch_note_vectors.json: the Apple Watch (Swift) reads the
 * same cases, so both watches show the same note for the same state.
 */
class WatchNoteVectorsTest {
    private val vectors = SharedFixtures.load("watch_note_vectors.json")

    private val notes =
        mapOf(
            "saving" to R.string.saving,
            "autoPaused" to R.string.auto_paused,
            "locationOff" to R.string.distance_not_recorded,
            "gpsAcquiring" to R.string.gps_acquiring,
            "gpsLost" to R.string.gps_lost,
            "heartRateMissing" to R.string.hr_not_recorded,
            "heartRateUnavailable" to R.string.hr_unavailable,
        )

    private fun state(
        vector: JSONObject,
        activityType: WatchActivityType = WatchActivityType.RUN,
    ): WorkoutUiState {
        val running = vector.getBoolean("running")
        val recording =
            WatchRecording("s", activityType, START).let {
                if (running) it else it.paused(START + 1_000, vector.optBoolean("pausedAutomatically"))
            }
        val missing = mutableSetOf<WorkoutMetric>()
        if (vector.optBoolean("locationDenied")) missing += setOf(WorkoutMetric.DISTANCE, WorkoutMetric.SPEED)
        if (vector.optString("heartRate") == "missing") missing += WorkoutMetric.HEART_RATE
        return WorkoutUiState(
            phase = if (vector.optBoolean("ending")) WorkoutPhase.Ending else WorkoutPhase.Active(paused = !running),
            activityType = activityType,
            recording = recording,
            speed = vector.optionalDouble("metersPerSecond")?.let { SpeedSample(it, START) },
            missingMetrics = missing,
            locationStatus =
                when (vector.optString("gps")) {
                    "acquiring" -> SensorStatus.ACQUIRING
                    "lost" -> SensorStatus.UNAVAILABLE
                    else -> SensorStatus.AVAILABLE
                },
            heartRateStatus =
                if (vector.optString("heartRate") == "unavailable") SensorStatus.UNAVAILABLE else SensorStatus.AVAILABLE,
        )
    }

    @Test
    fun theMostPressingNoteWinsAsOnTheAppleWatch() {
        val cases = vectors.objects("notes")
        assertTrue(cases.isNotEmpty())
        for (vector in cases) {
            val expected = vector.optionalString("expected")?.let { notes.getValue(it) }
            val state = state(vector)
            assertEquals(vector.getString("name"), expected, workoutNote(state, ending = state.phase == WorkoutPhase.Ending))
        }
    }

    @Test
    fun aWorkoutThatIsNotRunningShowsNoPaceOrSpeed() {
        for (vector in vectors.objects("paceWhilePaused")) {
            val type = WatchActivityType.fromApiValue(vector.getString("activityType"))!!
            assertEquals(vector.getString("name"), vector.optionalDouble("shownMetersPerSecond"), shownSpeed(state(vector, type), START))
        }
    }

    @Test
    fun aSpeedTimesOutAsOnTheAppleWatch() {
        val cases = vectors.objects("speedFreshness")
        assertTrue(cases.isNotEmpty())
        val state = WorkoutUiState(phase = WorkoutPhase.Active(paused = false), speed = SpeedSample(3.0, START))
        for (vector in cases) {
            val shown = shownSpeed(state, START + vector.getLong("ageMillis"))
            assertEquals(vector.getString("name"), vector.getBoolean("shown"), shown != null)
        }
    }

    @Test
    fun theCountdownNoteMatchesTheAppleWatch() {
        val cases = vectors.objects("countdownNotes")
        assertTrue(cases.isNotEmpty())
        for (vector in cases) {
            val state =
                WorkoutUiState(
                    phase = WorkoutPhase.CountingDown(endsAtMillis = START),
                    activityType = WatchActivityType.RUN,
                    missingMetrics =
                        if (vector.getBoolean("locationDenied")) setOf(WorkoutMetric.DISTANCE, WorkoutMetric.SPEED) else emptySet(),
                    locationStatus =
                        when (vector.getString("gps")) {
                            "acquiring" -> SensorStatus.ACQUIRING
                            "lost" -> SensorStatus.UNAVAILABLE
                            else -> SensorStatus.AVAILABLE
                        },
                )
            val expected = vector.optionalString("expected")?.let { notes.getValue(it) }
            assertEquals(vector.getString("name"), expected, countdownNote(state))
        }
    }

    private companion object {
        const val START = 1_800_000_000_000L
    }
}
