package com.endurain.endurain.wear

import androidx.health.services.client.data.ExerciseEndReason
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchRecordingStore
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File
import java.io.IOException
import java.nio.file.Files

/** What the watch does when a workout ends although the user did not end it. */
@OptIn(ExperimentalCoroutinesApi::class)
class WorkoutEndedEarlyTest {
    private lateinit var directory: File
    private lateinit var store: WatchRecordingStore
    private lateinit var platform: FakePlatform
    private val gateway = FakeGateway()
    private val handoffs = mutableListOf<String>()
    private val setting = FakeCountdownSetting()
    private var queueFailure: IOException? = null

    @Before
    fun setUp() {
        directory = File(Files.createTempDirectory("ended-early").toFile(), "recording")
        store = WatchRecordingStore(directory)
    }

    @After
    fun tearDown() {
        directory.parentFile?.deleteRecursively()
    }

    private fun TestScope.started(countdown: Int = 0): WorkoutRecorder {
        setting.seconds = countdown
        platform = FakePlatform { 1_800_000_000_000L + testScheduler.currentTime }
        val recorder =
            WorkoutRecorder(
                gateway = gateway,
                store = store,
                handoffs =
                    HandoffSink { _, sessionId ->
                        queueFailure?.let { throw it }
                        handoffs += sessionId
                    },
                lastWorkout = LastWorkoutSink {},
                platform = platform,
                countdownSetting = setting,
                phoneSettings = FakeWatchSettingsStore(),
                scope = this,
                ioDispatcher = StandardTestDispatcher(testScheduler),
            )
        recorder.start(WatchActivityType.RUN)
        runCurrent()
        return recorder
    }

    private fun ended(reason: GatewayEndReason) = ExerciseSnapshot(GatewayExerciseState.ENDED, reason)

    private fun assertEndsWith(
        reason: GatewayEndReason,
        message: Int,
    ) = runTest {
        val recorder = started()

        gateway.registered!!.onUpdate(ended(reason))
        advanceUntilIdle()

        assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
        assertEquals(message, recorder.state.value.errorMessage)
        assertEquals(1, handoffs.size)
        assertEquals(1, platform.endedEarlyNotices)
        assertEquals(1, platform.serviceStops)
    }

    @Test
    fun aWorkoutAnotherAppEndedSaysSoAndNotifies() =
        assertEndsWith(GatewayEndReason.OTHER_APP, R.string.workout_ended_by_other_app)

    @Test
    fun aWorkoutThatLostAPermissionSaysSoAndNotifies() =
        assertEndsWith(GatewayEndReason.PERMISSION_LOST, R.string.workout_ended_permission_lost)

    @Test
    fun aWorkoutPausedForTooLongSaysSoAndNotifies() =
        assertEndsWith(GatewayEndReason.PAUSED_TOO_LONG, R.string.workout_ended_paused_too_long)

    @Test
    fun aWorkoutThatEndedForAnUnknownReasonStillSaysSoAndNotifies() =
        assertEndsWith(GatewayEndReason.OTHER, R.string.workout_stopped)

    @Test
    fun aPausedWorkoutThatEndsIsAnnouncedToo() =
        runTest {
            val recorder = started()
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))
            runCurrent()

            gateway.registered!!.onUpdate(ended(GatewayEndReason.PAUSED_TOO_LONG))
            advanceUntilIdle()

            assertEquals(R.string.workout_ended_paused_too_long, recorder.state.value.errorMessage)
            assertEquals(1, platform.endedEarlyNotices)
        }

    @Test
    fun aWorkoutTheUserEndedIsNotAnnounced() =
        runTest {
            val recorder = started()

            recorder.end()
            advanceUntilIdle()

            assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
            assertNull(recorder.state.value.errorMessage)
            assertEquals(0, platform.endedEarlyNotices)
        }

    @Test
    fun aWorkoutAnotherAppEndsWhileTheUserEndsItIsNotAnnounced() =
        runTest {
            gateway.endReportsEnded = false
            val recorder = started()
            recorder.end()
            runCurrent()

            gateway.registered!!.onUpdate(ended(GatewayEndReason.OTHER_APP))
            advanceUntilIdle()

            assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
            assertNull(recorder.state.value.errorMessage)
            assertEquals(0, platform.endedEarlyNotices)
        }

    /** A pause or resume Health Services reports after the user ended the workout. */
    private fun assertStaysEnding(late: List<GatewayExerciseState>) =
        runTest {
            gateway.endReportsEnded = false
            val recorder = started()
            recorder.end()
            runCurrent()
            val services = platform.services
            val vibrations = platform.startVibrations

            late.forEach { gateway.registered!!.onUpdate(ExerciseSnapshot(it)) }
            runCurrent()

            assertEquals(WorkoutPhase.Ending, recorder.state.value.phase)
            assertEquals(services, platform.services)
            assertEquals(0, platform.autoPauseVibrations)
            assertEquals(vibrations, platform.startVibrations)

            // The end is never reported: the timeout still finishes the workout.
            advanceUntilIdle()

            assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
            assertNull(recorder.state.value.errorMessage)
            assertEquals(1, handoffs.size)
            assertEquals(0, platform.endedEarlyNotices)
        }

    @Test
    fun aPauseReportedWhileEndingDoesNotReopenTheWorkout() = assertStaysEnding(listOf(GatewayExerciseState.AUTO_PAUSED))

    @Test
    fun aResumeReportedWhileEndingDoesNotReopenTheWorkout() =
        assertStaysEnding(listOf(GatewayExerciseState.AUTO_PAUSED, GatewayExerciseState.ACTIVE))

    @Test
    fun aWorkoutThatCannotBeQueuedIsNotAnnouncedAsSaved() =
        runTest {
            queueFailure = IOException("full")
            val recorder = started()

            gateway.registered!!.onUpdate(ended(GatewayEndReason.OTHER_APP))
            advanceUntilIdle()

            assertEquals(R.string.queue_failed, recorder.state.value.errorMessage)
            assertTrue(store.hasRecording())
            assertEquals(0, platform.endedEarlyNotices)
        }

    @Test
    fun aWorkoutThatLostItsUpdatesNotifies() =
        runTest {
            gateway.endReportsEnded = false
            val recorder = started()

            gateway.registered!!.onRegistrationFailed(IllegalStateException("unbound"))
            advanceUntilIdle()

            assertEquals(R.string.workout_stopped, recorder.state.value.errorMessage)
            assertEquals(1, platform.endedEarlyNotices)
        }

    @Test
    fun anotherAppsWorkoutDuringTheCountdownCancelsItAndSaysWhy() =
        runTest {
            val recorder = started(countdown = 5)

            gateway.registered!!.onUpdate(ended(GatewayEndReason.OTHER_APP))
            advanceUntilIdle()

            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertEquals(R.string.workout_ended_by_other_app, recorder.state.value.errorMessage)
            // Starting now would end the other app's workout.
            assertEquals(0, gateway.started)
            assertFalse(store.hasRecording())
            assertEquals(0, platform.endedEarlyNotices)
        }

    @Test
    fun anotherAppsWorkoutWhileTheSensorsArePreparedCancelsTheCountdown() =
        runTest {
            gateway.updateOnPrepare = ended(GatewayEndReason.OTHER_APP)
            val recorder = started(countdown = 5)
            advanceUntilIdle()

            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertEquals(R.string.workout_ended_by_other_app, recorder.state.value.errorMessage)
            assertEquals(0, gateway.started)
        }

    @Test
    fun theEndOfAnEarlierCountdownDoesNotCancelANewOne() =
        runTest {
            val recorder = started(countdown = 5)

            gateway.registered!!.onUpdate(ended(GatewayEndReason.USER))
            advanceUntilIdle()

            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertNull(recorder.state.value.errorMessage)
        }

    @Test
    fun aWorkoutThatEndsWhileItStartsIsFinishedAndNotLeftRunning() =
        runTest {
            gateway.updateOnStart = ended(GatewayEndReason.OTHER_APP)
            val recorder = started()
            advanceUntilIdle()

            assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
            assertEquals(R.string.workout_ended_by_other_app, recorder.state.value.errorMessage)
            assertEquals(1, handoffs.size)
        }

    @Test
    fun healthServicesReasonsAreTold() {
        val reasons =
            mapOf(
                ExerciseEndReason.USER_END to GatewayEndReason.USER,
                ExerciseEndReason.AUTO_END_SUPERSEDED to GatewayEndReason.OTHER_APP,
                ExerciseEndReason.AUTO_END_PERMISSION_LOST to GatewayEndReason.PERMISSION_LOST,
                ExerciseEndReason.AUTO_END_PAUSE_EXPIRED to GatewayEndReason.PAUSED_TOO_LONG,
                ExerciseEndReason.AUTO_END_MISSING_LISTENER to GatewayEndReason.OTHER,
                ExerciseEndReason.AUTO_END_PREPARE_EXPIRED to GatewayEndReason.OTHER,
                ExerciseEndReason.UNKNOWN to GatewayEndReason.OTHER,
            )

        assertEquals(reasons, reasons.mapValues { HealthServicesExerciseGateway.endReason(it.key) })
    }
}
