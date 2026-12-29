package com.endurain.endurain.wear

import com.endurain.endurain.watchlink.WatchAccount
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchHeartRateReading
import com.endurain.endurain.watchlink.WatchProtocol
import com.endurain.endurain.watchlink.WatchRecordedPoint
import com.endurain.endurain.watchlink.WatchRecording
import com.endurain.endurain.watchlink.WatchRecordingStore
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.json.JSONObject
import org.junit.Test
import java.io.File
import java.io.IOException
import java.nio.file.Files

private const val BASE_TIME = 1_800_000_000_000L
private const val END_TIMEOUT = 20_000L

@OptIn(ExperimentalCoroutinesApi::class)
class WorkoutRecorderTest {
    private lateinit var directory: File
    private lateinit var store: WatchRecordingStore
    private val gateway = FakeGateway()
    private val handoffs = mutableListOf<String>()
    private val sent = mutableListOf<ByteArray>()
    private val lastWorkouts = mutableListOf<WorkoutSummary>()
    private val setting = FakeCountdownSetting()
    private val phoneSettings = FakeWatchSettingsStore()

    @Before
    fun setUp() {
        directory = File(Files.createTempDirectory("recorder").toFile(), "recording")
        store = WatchRecordingStore(directory)
    }

    @After
    fun tearDown() {
        directory.parentFile?.deleteRecursively()
    }

    private fun TestScope.recorder(
        scope: CoroutineScope,
        platform: FakePlatform = FakePlatform { BASE_TIME + testScheduler.currentTime },
        sink: HandoffSink = HandoffSink { _, sessionId -> handoffs += sessionId },
    ) = WorkoutRecorder(
        gateway = gateway,
        store = store,
        handoffs = sink,
        lastWorkout = LastWorkoutSink { lastWorkouts += it },
        platform = platform,
        countdownSetting = setting,
        phoneSettings = phoneSettings,
        scope = scope,
        restoreBackoffMillis = listOf(1_000, 2_000, 4_000),
        ioDispatcher = StandardTestDispatcher(testScheduler),
        endTimeoutMillis = END_TIMEOUT,
    )

    private fun saveRecording(distance: Double? = null, withPoint: Boolean = true): WatchRecording {
        val saved =
            WatchRecording(
                sessionId = "saved",
                activityType = WatchActivityType.RUN,
                startedAtMillis = BASE_TIME - 600_000,
                lastDistanceMeters = distance,
            )
        store.begin(saved)
        if (withPoint) {
            store.append(
                listOf(WatchRecordedPoint(BASE_TIME - 300_000, 38.7, -9.1, segmentIndex = 0)),
            )
        }
        return saved
    }

    @Test
    fun startBeginsAnActiveRecording() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RIDE)
            runCurrent()

            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertEquals(1, gateway.started)
            assertEquals(1, platform.services)
            assertTrue(store.hasRecording())
        }

    @Test
    fun startFailsWhenTheActivityIsUnsupported() =
        runTest {
            gateway.supported = null
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertEquals(R.string.exercise_unsupported, recorder.state.value.errorMessage)
            assertEquals(0, gateway.started)
        }

    @Test
    fun aFailedStartClearsTheStoreAndShowsAnError() =
        runTest {
            gateway.startFailure = IllegalStateException("boom")
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            assertEquals(R.string.start_failed, recorder.state.value.errorMessage)
            assertEquals(false, store.hasRecording())
            // Nothing was prepared or started, so there is nothing to end.
            assertEquals(0, gateway.ended)
        }

    @Test
    fun pauseAndResumeFollowTheExerciseState() =
        runTest {
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            recorder.pause()
            runCurrent()
            assertEquals(1, gateway.paused)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))
            assertEquals(WorkoutPhase.Active(paused = true), recorder.state.value.phase)
            runCurrent()
            assertTrue(store.load()!!.recording.isPaused)

            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE))
            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            runCurrent()
            assertEquals(1, store.load()!!.recording.segmentIndex)
        }

    @Test
    fun endFinishesAndQueuesTheHandoff() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            gateway.registered!!.onUpdate(
                ExerciseSnapshot(GatewayExerciseState.ACTIVE, distanceTotalMeters = 1234.0, caloriesTotal = 98.6),
            )
            assertEquals(98.6, recorder.state.value.caloriesKilocalories)

            recorder.end()
            runCurrent()

            val phase = recorder.state.value.phase
            assertTrue(phase is WorkoutPhase.Finished)
            assertEquals(1234.0, (phase as WorkoutPhase.Finished).summary.distanceMeters)
            assertEquals(98.6, phase.summary.caloriesKilocalories)
            assertEquals(1, handoffs.size)
            assertEquals(false, store.hasRecording())
            assertEquals(1, platform.serviceStops)
            assertEquals(listOf(phase.summary), lastWorkouts)
            assertEquals(BASE_TIME + testScheduler.currentTime, phase.summary.endedAtMillis)
        }

    @Test
    fun endFinishesWithWhatWasRecordedWhenTheExerciseIsGone() =
        runTest {
            gateway.endFailure = IllegalStateException("gone")
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            recorder.end()
            runCurrent()

            assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
            assertEquals(1, handoffs.size)
        }

    @Test
    fun countdownVibratesThenStarts() =
        runTest {
            setting.seconds = 3
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            assertTrue(recorder.state.value.phase is WorkoutPhase.CountingDown)
            assertEquals(1, gateway.prepared)
            assertEquals(0, gateway.started)

            advanceTimeBy(3_500)
            runCurrent()

            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertEquals(3, platform.ticks)
            assertEquals(1, platform.startVibrations)
        }

    @Test
    fun cancellingTheCountdownEndsThePreparedExercise() =
        runTest {
            setting.seconds = 5
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            recorder.cancelCountdown()
            advanceUntilIdle()

            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertEquals(1, gateway.ended)
            assertEquals(0, gateway.started)
        }

    @Test
    fun restoreReattachesToAnOwnedExerciseAndKeepsTheDistance() =
        runTest {
            saveRecording(distance = 4200.0)
            gateway.ownership += Result.success(true)
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)

            recorder.restoreUnfinishedRecording()
            runCurrent()

            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertEquals(4200.0, recorder.state.value.distanceMeters)
            assertTrue(store.hasRecording())
            assertTrue(handoffs.isEmpty())
            assertEquals(0, platform.endedEarlyNotices)
        }

    @Test
    fun openingTheAppDuringAWorkoutStartsItsServiceAgain() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.onAppShown()
            assertEquals(0, platform.services)

            recorder.start(WatchActivityType.RUN)
            runCurrent()
            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            // Android refused the start made while the app was in the background.
            val before = platform.services

            recorder.onAppShown()

            assertEquals(before + 1, platform.services)
            assertEquals(false, platform.lastStatus!!.paused)

            recorder.end()
            advanceUntilIdle()
            val afterEnd = platform.services
            recorder.onAppShown()
            assertEquals(afterEnd, platform.services)
        }

    @Test
    fun restoreFinishesARecordingWhoseExerciseIsGone() =
        runTest {
            saveRecording()
            gateway.ownership += Result.success(false)
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)

            recorder.restoreUnfinishedRecording()
            runCurrent()

            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertEquals(listOf("saved"), handoffs)
            assertEquals(false, store.hasRecording())
            assertEquals(
                listOf(WorkoutSummary(WatchActivityType.RUN, BASE_TIME - 300_000, 300_000, null, hasRoute = true)),
                lastWorkouts,
            )
            // The user did not end it, and may not be looking at the watch.
            assertEquals(1, platform.endedEarlyNotices)
            assertEquals(1, platform.interruptedNoticesCleared)
        }

    @Test
    fun restoreDropsAnEmptyRecordingWithoutANotice() =
        runTest {
            saveRecording(withPoint = false)
            gateway.ownership += Result.success(false)
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)

            recorder.restoreUnfinishedRecording()
            runCurrent()

            assertTrue(handoffs.isEmpty())
            assertEquals(false, store.hasRecording())
            assertEquals(0, platform.endedEarlyNotices)
            // Nothing is left to return to.
            assertEquals(1, platform.interruptedNoticesCleared)
        }

    @Test
    fun anInterruptedWorkoutThatCannotBeQueuedIsNotAnnouncedAsSaved() =
        runTest {
            saveRecording()
            gateway.ownership += Result.success(false)
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform, sink = HandoffSink { _, _ -> throw IOException("full") })

            recorder.restoreUnfinishedRecording()
            runCurrent()

            assertEquals(R.string.queue_failed, recorder.state.value.errorMessage)
            assertTrue(store.hasRecording())
            assertEquals(0, platform.endedEarlyNotices)
            assertEquals(1, platform.interruptedNoticesCleared)
        }

    @Test
    fun restoreRetriesATemporaryErrorBeforeDecidingOwnership() =
        runTest {
            saveRecording()
            gateway.ownership += Result.failure(IOException("busy"))
            gateway.ownership += Result.failure(IOException("busy"))
            gateway.ownership += Result.success(true)
            val recorder = recorder(this)

            recorder.restoreUnfinishedRecording()
            runCurrent()
            assertEquals(WorkoutPhase.Starting, recorder.state.value.phase)
            advanceUntilIdle()

            assertEquals(3, gateway.ownershipCalls)
            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertTrue(handoffs.isEmpty())
            assertTrue(store.hasRecording())
        }

    @Test
    fun restoreKeepsTheRecordingWhenOwnershipStaysUnknown() =
        runTest {
            saveRecording()
            repeat(4) { gateway.ownership += Result.failure(IOException("down")) }
            val recorder = recorder(this)

            recorder.restoreUnfinishedRecording()
            advanceUntilIdle()

            assertEquals(4, gateway.ownershipCalls)
            assertEquals(R.string.restore_failed, recorder.state.value.errorMessage)
            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertTrue(handoffs.isEmpty())
            assertNotNull(store.load())

            // A new workout must not overwrite the saved one while it is unrestored.
            val savedBefore = store.load()
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertEquals(savedBefore, store.load())

            // Dismissing the message tries again, and a healthy answer re-attaches.
            gateway.ownership += Result.success(true)
            recorder.dismissError()
            advanceUntilIdle()

            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertNull(recorder.state.value.errorMessage)
        }

    @Test
    fun availabilityChangesReachTheState() =
        runTest {
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            gateway.registered!!.onAvailabilityChanged(WorkoutMetric.LOCATION, SensorStatus.ACQUIRING)
            gateway.registered!!.onAvailabilityChanged(WorkoutMetric.HEART_RATE, SensorStatus.UNAVAILABLE)

            assertEquals(SensorStatus.ACQUIRING, recorder.state.value.locationStatus)
            assertEquals(SensorStatus.UNAVAILABLE, recorder.state.value.heartRateStatus)
        }

    @Test
    fun endFinishesAfterATimeoutWhenTheEndIsNeverReported() =
        runTest {
            gateway.endReportsEnded = false
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            recorder.end()
            runCurrent()
            assertEquals(WorkoutPhase.Ending, recorder.state.value.phase)

            advanceTimeBy(END_TIMEOUT - 1)
            runCurrent()
            assertEquals(WorkoutPhase.Ending, recorder.state.value.phase)

            advanceTimeBy(2)
            runCurrent()
            assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
            assertEquals(1, handoffs.size)
        }

    @Test
    fun lostUpdatesDuringTheCountdownCancelItAndSayWhy() =
        runTest {
            setting.seconds = 5
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            gateway.registered!!.onRegistrationFailed(IllegalStateException("unbound"))
            advanceUntilIdle()

            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertEquals(R.string.workout_stopped, recorder.state.value.errorMessage)
            assertEquals(1, gateway.ended)
            assertEquals(0, gateway.started)
        }

    @Test
    fun lostUpdatesWhileStartingFinishTheWorkoutOnceItRuns() =
        runTest {
            gateway.endReportsEnded = false
            gateway.registrationFailureOnStart = IllegalStateException("unbound")
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
            assertEquals(R.string.workout_stopped, recorder.state.value.errorMessage)
            assertEquals(1, gateway.ended)
            assertEquals(1, handoffs.size)
        }

    @Test
    fun lostUpdatesDuringAWorkoutFinishItAtOnceAndSayWhy() =
        runTest {
            gateway.endReportsEnded = false
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            gateway.registered!!.onRegistrationFailed(IllegalStateException("unbound"))
            runCurrent()

            assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
            assertEquals(R.string.workout_stopped, recorder.state.value.errorMessage)
            assertEquals(1, gateway.ended)
            assertEquals(1, handoffs.size)
            assertEquals(1, platform.serviceStops)
            assertFalse(store.hasRecording())
        }

    @Test
    fun lostUpdatesWhileEndingFinishWithoutWaitingForTheTimeout() =
        runTest {
            gateway.endReportsEnded = false
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            recorder.end()
            runCurrent()
            assertEquals(WorkoutPhase.Ending, recorder.state.value.phase)

            gateway.registered!!.onRegistrationFailed(IllegalStateException("unbound"))
            runCurrent()

            assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
            assertEquals(R.string.workout_stopped, recorder.state.value.errorMessage)
            assertEquals(1, gateway.ended)
            assertEquals(1, handoffs.size)
        }

    @Test
    fun theEndTimeoutDoesNotFinishTwiceWhenTheEndArrivesLate() =
        runTest {
            gateway.endReportsEnded = false
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            recorder.end()
            runCurrent()

            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ENDED))
            runCurrent()
            assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
            recorder.dismissSummary()

            advanceUntilIdle()
            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertEquals(1, handoffs.size)
        }

    @Test
    fun startAsksFirstWhenAnotherAppRecords() =
        runTest {
            gateway.otherApp = true
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            assertEquals(WorkoutPhase.ConfirmingTakeover, recorder.state.value.phase)
            assertEquals(0, gateway.started)
            assertEquals(false, store.hasRecording())

            recorder.confirmTakeover()
            runCurrent()
            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertEquals(1, gateway.started)
        }

    @Test
    fun decliningTheTakeoverStartsNothing() =
        runTest {
            gateway.otherApp = true
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            recorder.cancelTakeover()
            runCurrent()

            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertEquals(0, gateway.started)
            assertEquals(0, gateway.prepared)
        }

    @Test
    fun startGoesAheadWhenTheOtherAppCheckFails() =
        runTest {
            gateway.otherAppFailure = IllegalStateException("unknown")
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
        }

    @Test
    fun warmUpAvailabilityReachesTheCountdown() =
        runTest {
            setting.seconds = 5
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            assertEquals(true, gateway.registeredBeforePrepare)

            gateway.registered!!.onAvailabilityChanged(WorkoutMetric.LOCATION, SensorStatus.ACQUIRING)
            assertEquals(SensorStatus.ACQUIRING, recorder.state.value.locationStatus)

            // It survives the switch from the countdown to the recording.
            recorder.skipCountdown()
            runCurrent()
            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertEquals(SensorStatus.ACQUIRING, recorder.state.value.locationStatus)
        }

    @Test
    fun cancellingTheCountdownStopsTheWarmUpUpdates() =
        runTest {
            setting.seconds = 5
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            recorder.cancelCountdown()
            advanceUntilIdle()

            assertNull(gateway.registered)
        }

    @Test
    fun pauseAndResumeUpdateTheOngoingActivity() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            assertEquals(false, platform.lastStatus?.paused)

            advanceTimeBy(5_000)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))
            assertEquals(true, platform.lastStatus?.paused)
            assertEquals(5_000L, platform.lastStatus?.activeMillis)

            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE))
            assertEquals(false, platform.lastStatus?.paused)
        }

    @Test
    fun metricsReachTheOngoingActivityOnlyWhenTheShownValuesChange() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            gateway.registered!!.onUpdate(
                ExerciseSnapshot(GatewayExerciseState.ACTIVE, heartRates = listOf(HeartRateSample(120, BASE_TIME)), distanceTotalMeters = 1000.0),
            )
            assertEquals(1, platform.statusUpdates)
            assertEquals(RecordingStatus(0, false, 1000.0, 120), platform.lastStatus)

            // 1.00 km and 120 bpm are still what is shown.
            gateway.registered!!.onUpdate(
                ExerciseSnapshot(GatewayExerciseState.ACTIVE, heartRates = listOf(HeartRateSample(120, BASE_TIME)), distanceTotalMeters = 1001.0),
            )
            assertEquals(1, platform.statusUpdates)

            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE, heartRates = listOf(HeartRateSample(121, BASE_TIME + 1_000))))
            assertEquals(2, platform.statusUpdates)
            assertEquals(121, platform.lastStatus?.heartRateBpm)
            assertEquals(1001.0, platform.lastStatus?.distanceMeters)
        }

    @Test
    fun pausingKeepsTheMetricsInTheOngoingActivity() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            gateway.registered!!.onUpdate(
                ExerciseSnapshot(GatewayExerciseState.ACTIVE, heartRates = listOf(HeartRateSample(130, BASE_TIME)), distanceTotalMeters = 2500.0),
            )

            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))

            assertEquals(RecordingStatus(0, true, 2500.0, 130), platform.lastStatus)
        }

    @Test
    fun restoreBlocksStartingWhileTheRecordingLoads() =
        runTest {
            saveRecording()
            gateway.ownership += Result.success(true)
            val recorder = recorder(this)

            recorder.restoreUnfinishedRecording()
            // Nothing ran yet: the load is queued on the IO dispatcher.
            assertEquals(WorkoutPhase.Starting, recorder.state.value.phase)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertEquals(0, gateway.started)
            assertEquals("saved", store.load()!!.recording.sessionId)
        }

    @Test
    fun restoreWithNothingSavedStaysIdle() =
        runTest {
            val recorder = recorder(this)
            recorder.restoreUnfinishedRecording()
            runCurrent()
            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
        }

    @Test
    fun restoreClearsARecordingThatCannotBeRead() =
        runTest {
            saveRecording()
            File(directory, "recording.json").writeText("{broken")
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)

            recorder.restoreUnfinishedRecording()
            runCurrent()

            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertEquals(false, store.hasRecording())
            assertEquals(false, recorder.hasSavedRecording())
            assertTrue(handoffs.isEmpty())
            assertEquals(0, gateway.ownershipCalls)

            // Nothing is left to block a new workout.
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
        }

    private fun fixes(vararg seconds: Int) =
        seconds.map {
            GatewayLocation(BASE_TIME + it * 1000L, 38.7, -9.1, Double.NaN, Double.NaN, null, null)
        }

    @Test
    fun pointsAreSavedOffTheCallbackInOrder() =
        runTest {
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            // The test dispatcher is queued: nothing is written until it runs.
            val first = fixes(1, 2, 3, 4, 5, 6, 7, 8, 9, 10)
            val second = fixes(11, 12, 13, 14, 15, 16, 17, 18, 19, 20)
            gateway.registered!!.onUpdate(
                ExerciseSnapshot(GatewayExerciseState.ACTIVE, distanceTotalMeters = 50.0, locations = first),
            )
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE, locations = second))
            assertTrue(store.load()!!.points.isEmpty())

            runCurrent()

            val (saved, points) = store.load()!!
            assertEquals((1..20).map { BASE_TIME + it * 1000L }, points.map { it.timestampMillis })
            assertEquals(50.0, saved.lastDistanceMeters)
        }

    private fun heartRate(
        second: Int,
        bpm: Int,
    ) = ExerciseSnapshot(
        GatewayExerciseState.ACTIVE,
        heartRates = listOf(HeartRateSample(bpm, BASE_TIME + second * 1000L)),
    )

    @Test
    fun heartRateReadingsAreSavedWithoutAnyGpsFix() =
        runTest {
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            for (second in 1..10) gateway.registered!!.onUpdate(heartRate(second, 100 + second))
            assertTrue(store.load()!!.heartRate.isEmpty())

            runCurrent()

            val saved = store.load()!!
            assertEquals((1..10).map { WatchHeartRateReading(BASE_TIME + it * 1000L, 100 + it) }, saved.heartRate)
            assertTrue(saved.points.isEmpty())
        }

    @Test
    fun heartRateReadingsSkipUnusableOnes() =
        runTest {
            val recorder = recorder(this, sink = HandoffSink { data, _ -> sent += data })
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            gateway.registered!!.onUpdate(heartRate(1, 120))
            // The same reading reported again, and one without a signal.
            gateway.registered!!.onUpdate(heartRate(1, 120))
            gateway.registered!!.onUpdate(heartRate(2, 0))
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))
            // A reading while paused is not logged.
            gateway.registered!!.onUpdate(
                ExerciseSnapshot(GatewayExerciseState.PAUSED, heartRates = listOf(HeartRateSample(90, BASE_TIME + 3_000))),
            )
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE))
            gateway.registered!!.onUpdate(heartRate(4, 125))

            recorder.end()
            runCurrent()

            val readings = JSONObject(sent.single().toString(Charsets.UTF_8)).getJSONArray("heartRate")
            assertEquals(
                listOf(120, 125),
                (0 until readings.length()).map { readings.getJSONObject(it).getInt("bpm") },
            )
        }

    @Test
    fun everyHeartRateSampleOfAnUpdateIsLoggedInOrder() =
        runTest {
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            val batch = (1..10).map { HeartRateSample(100 + it, BASE_TIME + it * 1000L) }
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE, heartRates = batch))

            // The newest sample is the one shown.
            assertEquals(110, recorder.state.value.heartRateBpm)
            runCurrent()

            assertEquals((1..10).map { WatchHeartRateReading(BASE_TIME + it * 1000L, 100 + it) }, store.load()!!.heartRate)
        }

    @Test
    fun aSampleNotNewerThanTheLastIsSkipped() =
        runTest {
            val recorder = recorder(this, sink = HandoffSink { data, _ -> sent += data })
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            val batch =
                listOf(
                    HeartRateSample(100, BASE_TIME + 5_000),
                    HeartRateSample(101, BASE_TIME + 5_000),
                    HeartRateSample(102, BASE_TIME + 3_000),
                    HeartRateSample(103, BASE_TIME + 6_000),
                )
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE, heartRates = batch))
            recorder.end()
            runCurrent()

            val readings = JSONObject(sent.single().toString(Charsets.UTF_8)).getJSONArray("heartRate")
            assertEquals(listOf(100, 103), (0 until readings.length()).map { readings.getJSONObject(it).getInt("bpm") })
        }

    @Test
    fun theDistanceIsSavedEachTimeItPassesAnotherHundredMeters() =
        runTest {
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE, distanceTotalMeters = 60.0))
            runCurrent()
            assertNull(store.load()!!.recording.lastDistanceMeters)

            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE, distanceTotalMeters = 101.0))
            runCurrent()
            assertEquals(101.0, store.load()!!.recording.lastDistanceMeters)

            // Within the same hundred metres nothing more is written.
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE, distanceTotalMeters = 150.0))
            runCurrent()
            assertEquals(101.0, store.load()!!.recording.lastDistanceMeters)

            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE, distanceTotalMeters = 230.0))
            runCurrent()
            assertEquals(230.0, store.load()!!.recording.lastDistanceMeters)
        }

    @Test
    fun aReadingCountsByWhenItWasTakenNotWhenItArrived() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform, HandoffSink { data, _ -> sent += data })
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(10_000)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))
            // Taken before the pause, delivered in a batch while paused.
            gateway.registered!!.onUpdate(
                ExerciseSnapshot(GatewayExerciseState.PAUSED, heartRates = listOf(HeartRateSample(110, BASE_TIME + 5_000))),
            )
            advanceTimeBy(10_000)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE))
            // Taken during the pause, delivered after the resume.
            gateway.registered!!.onUpdate(
                ExerciseSnapshot(
                    GatewayExerciseState.ACTIVE,
                    heartRates = listOf(HeartRateSample(90, BASE_TIME + 15_000), HeartRateSample(130, BASE_TIME + 25_000)),
                ),
            )

            recorder.end()
            runCurrent()

            val readings = JSONObject(sent.single().toString(Charsets.UTF_8)).getJSONArray("heartRate")
            assertEquals(
                listOf(110, 130),
                (0 until readings.length()).map { readings.getJSONObject(it).getInt("bpm") },
            )
        }

    // Health Services delivers fixes in batches, so an update can bring fixes
    // from before the pause or end it reports.
    @Test
    fun aFixCountsByWhenItWasTakenNotWhenItArrived() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform, HandoffSink { data, _ -> sent += data })
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(10_000)
            // Taken before the pause, delivered with it and while paused.
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED, locations = fixes(4, 5)))
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED, locations = fixes(6, 12)))
            advanceTimeBy(10_000)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE))
            // Taken before, during and after the pause, delivered after the resume.
            advanceTimeBy(10_000)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE, locations = fixes(7, 15, 25)))
            // Delivered with the end.
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ENDED, locations = fixes(28)))
            runCurrent()

            val points = JSONObject(sent.single().toString(Charsets.UTF_8)).getJSONArray("points")
            assertEquals(
                listOf(4 to 0, 5 to 0, 6 to 0, 7 to 0, 25 to 1, 28 to 1),
                (0 until points.length()).map { points.getJSONObject(it) }.map {
                    ((WatchProtocol.parseTimestamp(it.getString("t"))!! - BASE_TIME) / 1000).toInt() to it.getInt("seg")
                },
            )
        }

    @Test
    fun theWorkoutEnvelopeListsItsPausesAndClosesAnOpenOne() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform, HandoffSink { data, _ -> sent += data })
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(10_000)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))
            advanceTimeBy(5_000)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE))
            advanceTimeBy(5_000)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))
            runCurrent()
            assertEquals(1, store.load()!!.recording.pauses.size)
            advanceTimeBy(5_000)

            recorder.end()
            runCurrent()

            val pauses = JSONObject(sent.single().toString(Charsets.UTF_8)).getJSONArray("pauses")
            assertEquals(2, pauses.length())
            assertEquals(BASE_TIME + 10_000, WatchProtocol.parseTimestamp(pauses.getJSONObject(0).getString("start")))
            assertEquals(BASE_TIME + 15_000, WatchProtocol.parseTimestamp(pauses.getJSONObject(0).getString("end")))
            assertEquals(BASE_TIME + 20_000, WatchProtocol.parseTimestamp(pauses.getJSONObject(1).getString("start")))
            assertEquals(BASE_TIME + 25_000, WatchProtocol.parseTimestamp(pauses.getJSONObject(1).getString("end")))
        }

    @Test
    fun finishHandsOverTheHeartRateAndDistanceOfAGpsFreeWorkout() =
        runTest {
            val recorder = recorder(this, sink = HandoffSink { data, sessionId -> handoffs += sessionId; sent += data })
            recorder.start(WatchActivityType.WALK)
            runCurrent()
            gateway.registered!!.onUpdate(heartRate(1, 98).copy(distanceTotalMeters = 40.0))
            gateway.registered!!.onUpdate(heartRate(2, 101))

            recorder.end()
            runCurrent()

            val envelope = JSONObject(sent.single().toString(Charsets.UTF_8))
            assertEquals(3, envelope.getInt("version"))
            assertEquals(40.0, envelope.getDouble("distanceMeters"), 0.0)
            assertEquals(listOf(98, 101), envelope.getJSONArray("heartRate").let { a -> (0 until a.length()).map { a.getJSONObject(it).getInt("bpm") } })
            assertEquals(0, envelope.getJSONArray("points").length())
            assertEquals(false, store.hasRecording())
        }

    @Test
    fun anInterruptedGpsFreeWorkoutIsHandedOverWithItsRecoveredReadings() =
        runTest {
            val saved = saveRecording(distance = 800.0, withPoint = false)
            store.appendHeartRate(listOf(WatchHeartRateReading(BASE_TIME - 200_000, 110)))
            gateway.ownership += Result.success(false)
            val recorder = recorder(this, sink = HandoffSink { data, sessionId -> handoffs += sessionId; sent += data })

            recorder.restoreUnfinishedRecording()
            runCurrent()

            assertEquals(listOf(saved.sessionId), handoffs)
            val envelope = JSONObject(sent.single().toString(Charsets.UTF_8))
            assertEquals(800.0, envelope.getDouble("distanceMeters"), 0.0)
            assertEquals(1, envelope.getJSONArray("heartRate").length())
            // The recording ends at its last reading, not at its start.
            assertEquals(BASE_TIME - 200_000, lastWorkouts.single().endedAtMillis)
            assertEquals(false, store.hasRecording())
        }

    @Test
    fun finishHandsOverThePointsStillUnsaved() =
        runTest {
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            gateway.registered!!.onUpdate(
                ExerciseSnapshot(GatewayExerciseState.ACTIVE, locations = fixes(1, 2, 3)),
            )

            recorder.end()
            runCurrent()

            val summary = (recorder.state.value.phase as WorkoutPhase.Finished).summary
            assertTrue(summary.hasRoute)
            assertEquals(1, handoffs.size)
            assertEquals(false, store.hasRecording())
        }

    @Test
    fun aFailedHandoffKeepsTheRecordingAndWarns() =
        runTest {
            val recorder =
                recorder(this, sink = HandoffSink { _, _ -> throw IOException("full") })
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            recorder.end()
            runCurrent()

            assertTrue(recorder.state.value.phase is WorkoutPhase.Finished)
            assertEquals(R.string.queue_failed, recorder.state.value.errorMessage)
            assertTrue(store.hasRecording())
            assertTrue(lastWorkouts.isEmpty())
        }

    @Test
    fun aWorkoutThatCouldNotBeQueuedIsQueuedBeforeTheNextOneStarts() =
        runTest {
            var full = true
            val recorder =
                recorder(
                    this,
                    sink = HandoffSink { data, sessionId ->
                        if (full) throw IOException("full")
                        handoffs += sessionId
                        sent += data
                    },
                )
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            val first = store.load()!!.recording.sessionId
            advanceTimeBy(60_000)
            recorder.end()
            runCurrent()
            val summary = (recorder.state.value.phase as WorkoutPhase.Finished).summary
            recorder.dismissError()
            recorder.dismissSummary()
            advanceTimeBy(600_000)

            full = false
            recorder.start(WatchActivityType.RIDE)
            runCurrent()

            assertEquals(listOf(first), handoffs)
            // The workout as it ended, not as the retry found it.
            val session = JSONObject(String(sent.single())).getJSONObject("session")
            assertEquals(WatchProtocol.timestamp(summary.endedAtMillis), session.getString("endedAt"))
            assertEquals(listOf(summary), lastWorkouts)
            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertEquals(WatchActivityType.RIDE, store.load()!!.recording.activityType)
        }

    @Test
    fun aWorkoutThatStillCannotBeQueuedKeepsTheNextOneFromReplacingIt() =
        runTest {
            val recorder = recorder(this, sink = HandoffSink { _, _ -> throw IOException("full") })
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            val first = store.load()!!.recording.sessionId
            recorder.end()
            runCurrent()
            recorder.dismissError()
            recorder.dismissSummary()

            recorder.start(WatchActivityType.RIDE)
            runCurrent()

            assertEquals(WorkoutPhase.Idle, recorder.state.value.phase)
            assertEquals(R.string.queue_failed, recorder.state.value.errorMessage)
            assertEquals(1, gateway.started)
            assertEquals(first, store.load()!!.recording.sessionId)
        }

    @Test
    fun anInterruptedWorkoutThatCouldNotBeQueuedIsQueuedBeforeTheNextOneStarts() =
        runTest {
            saveRecording()
            gateway.ownership += Result.success(false)
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            var full = true
            val recorder =
                recorder(
                    this,
                    platform,
                    HandoffSink { _, sessionId ->
                        if (full) throw IOException("full")
                        handoffs += sessionId
                    },
                )
            recorder.restoreUnfinishedRecording()
            runCurrent()
            recorder.dismissError()

            full = false
            recorder.start(WatchActivityType.RIDE)
            runCurrent()

            assertEquals(listOf("saved"), handoffs)
            assertEquals(1, platform.endedEarlyNotices)
            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertEquals(WatchActivityType.RIDE, store.load()!!.recording.activityType)
        }

    @Test
    fun aNewRecordingTakesNoUnsavedPointsOfAnEarlierOne() =
        runTest {
            val writer = RecordingWriter(store, this, StandardTestDispatcher(testScheduler))
            val point = WatchRecordedPoint(BASE_TIME, 38.7, -9.1, segmentIndex = 0)
            // A folder in place of the points file makes the append fail.
            File(directory, "points.jsonl").mkdirs()
            assertFalse(writer.submit { writer.appendInOrder(listOf(point)) })

            writer.begin(WatchRecording("new", WatchActivityType.RUN, BASE_TIME))
            writer.submit { writer.appendInOrder(listOf(point.copy(timestampMillis = BASE_TIME + 1_000))) }

            assertEquals(listOf(BASE_TIME + 1_000), store.load()!!.points.map { it.timestampMillis })
        }

    @Test
    fun speedReachesTheState() =
        runTest {
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            val speed = SpeedSample(3.5, BASE_TIME)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE, speed = speed))
            // An update without a speed keeps the last one, with its time.
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE, distanceTotalMeters = 10.0))

            assertEquals(speed, recorder.state.value.speed)
        }

    @Test
    fun metricsLeftOutForAMissingPermissionReachTheState() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            platform.denied = setOf(ExercisePermissions.heartRate(platform.sdkInt))
            gateway.supported = setOf(WorkoutMetric.LOCATION, WorkoutMetric.HEART_RATE, WorkoutMetric.DISTANCE)
            val recorder = recorder(this, platform)

            recorder.start(WatchActivityType.RUN)
            runCurrent()

            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertEquals(setOf(WorkoutMetric.HEART_RATE), recorder.state.value.missingMetrics)
            assertEquals(setOf(WorkoutMetric.LOCATION, WorkoutMetric.DISTANCE), gateway.startedMetrics)
        }

    @Test
    fun aRestoredWorkoutStillReportsTheMetricsWithoutPermission() =
        runTest {
            saveRecording()
            gateway.ownership += Result.success(true)
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            platform.denied = setOf("android.permission.ACTIVITY_RECOGNITION")
            val recorder = recorder(this, platform)

            recorder.restoreUnfinishedRecording()
            runCurrent()

            assertEquals(
                setOf(WorkoutMetric.DISTANCE, WorkoutMetric.SPEED, WorkoutMetric.CALORIES),
                recorder.state.value.missingMetrics,
            )
        }

    @Test
    fun autoPauseFollowsThePhoneWhenTheWatchCanAutoPause() =
        runTest {
            phoneSettings.autoPauseEnabled = true
            val recorder = recorder(this)

            recorder.start(WatchActivityType.RUN)
            runCurrent()

            assertEquals(true, gateway.startedAutoPause)
            assertTrue(store.load()!!.recording.autoPauseEnabled)
        }

    @Test
    fun autoPauseStaysOffWhenTheWatchCannotAutoPauseThisActivity() =
        runTest {
            phoneSettings.autoPauseEnabled = true
            gateway.autoPauseSupported = false
            val recorder = recorder(this)

            recorder.start(WatchActivityType.RIDE)
            runCurrent()

            assertEquals(false, gateway.startedAutoPause)
            assertEquals(false, store.load()!!.recording.autoPauseEnabled)
            assertEquals(R.string.auto_pause_unavailable, workoutNote(recorder.state.value, ending = false))
        }

    @Test
    fun anAutoPauseTheUserDidNotTurnOnIsNotReportedAsUnavailable() =
        runTest {
            phoneSettings.autoPauseEnabled = false
            gateway.autoPauseSupported = false
            val recorder = recorder(this)

            recorder.start(WatchActivityType.RIDE)
            runCurrent()

            assertEquals(null, workoutNote(recorder.state.value, ending = false))
        }

    @Test
    fun autoPauseStaysOffUntilThePhoneSharesItsChoice() =
        runTest {
            val recorder = recorder(this)

            recorder.start(WatchActivityType.RUN)
            runCurrent()

            assertEquals(false, gateway.startedAutoPause)
        }

    @Test
    fun autoPauseIsReadWhenTheCountdownEnds() =
        runTest {
            setting.seconds = 3
            val recorder = recorder(this)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            phoneSettings.autoPauseEnabled = true

            recorder.skipCountdown()
            runCurrent()

            assertEquals(true, gateway.startedAutoPause)
        }

    @Test
    fun anAutomaticPauseIsMarkedAndVibrates() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.AUTO_PAUSED))
            // Health Services repeats the state in later updates; only the change vibrates.
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.AUTO_PAUSED, heartRates = listOf(HeartRateSample(120, BASE_TIME))))

            assertEquals(WorkoutPhase.Active(paused = true), recorder.state.value.phase)
            assertEquals(true, recorder.state.value.recording?.pausedAutomatically)
            assertEquals(1, platform.autoPauseVibrations)
            runCurrent()
            assertTrue(store.load()!!.recording.pausedAutomatically)
        }

    @Test
    fun anAutomaticResumeVibrates() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            val startVibrations = platform.startVibrations
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.AUTO_PAUSED))

            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE))

            assertEquals(WorkoutPhase.Active(paused = false), recorder.state.value.phase)
            assertEquals(false, recorder.state.value.recording?.pausedAutomatically)
            assertEquals(startVibrations + 1, platform.startVibrations)
        }

    @Test
    fun theUsersPauseAndResumeDoNotVibrate() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            val startVibrations = platform.startVibrations

            recorder.pause()
            runCurrent()
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))
            assertEquals(false, recorder.state.value.recording?.pausedAutomatically)
            recorder.resume()
            runCurrent()
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE))

            assertEquals(0, platform.autoPauseVibrations)
            assertEquals(startVibrations, platform.startVibrations)
        }

    @Test
    fun resumingAnAutomaticPauseByHandDoesNotVibrate() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            val startVibrations = platform.startVibrations
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.AUTO_PAUSED))

            recorder.resume()
            runCurrent()
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE))

            assertEquals(startVibrations, platform.startVibrations)
        }

    @Test
    fun aRestoredAutomaticPauseStaysAutomatic() =
        runTest {
            val saved =
                WatchRecording("saved", WatchActivityType.RUN, BASE_TIME - 600_000)
                    .paused(BASE_TIME - 60_000, automatically = true)
            store.begin(saved)
            gateway.ownership += Result.success(true)
            val recorder = recorder(this)

            recorder.restoreUnfinishedRecording()
            runCurrent()

            assertEquals(WorkoutPhase.Active(paused = true), recorder.state.value.phase)
            assertEquals(true, recorder.state.value.recording?.pausedAutomatically)
        }

    private fun account(profile: String) = WatchAccount("https://endurain.example.test", "https://endurain.example.test#$profile")

    private fun handedOverSession() = JSONObject(sent.single().toString(Charsets.UTF_8)).getJSONObject("session")

    @Test
    fun aWorkoutKeepsTheAccountItStartedWithWhenThePhoneSwitchesAccounts() =
        runTest {
            phoneSettings.account = account("first")
            val recorder = recorder(this, sink = HandoffSink { data, _ -> sent += data })
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            phoneSettings.save(PhoneSettings(autoPauseEnabled = null, imperialUnits = null, account = account("second")))
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))
            runCurrent()
            assertEquals(account("first"), store.load()!!.recording.account)

            recorder.end()
            runCurrent()

            val session = handedOverSession()
            assertEquals(account("first").connectionOrigin, session.getString(WatchProtocol.KEY_CONNECTION_ORIGIN))
            assertEquals(account("first").connectionProfileId, session.getString(WatchProtocol.KEY_CONNECTION_PROFILE_ID))
        }

    @Test
    fun aWorkoutStartedSignedOutNamesNoAccountEvenAfterASignIn() =
        runTest {
            val recorder = recorder(this, sink = HandoffSink { data, _ -> sent += data })
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            phoneSettings.save(PhoneSettings(autoPauseEnabled = null, imperialUnits = null, account = account("first")))
            recorder.end()
            runCurrent()

            val session = handedOverSession()
            assertFalse(session.has(WatchProtocol.KEY_CONNECTION_ORIGIN))
            assertFalse(session.has(WatchProtocol.KEY_CONNECTION_PROFILE_ID))
        }
}
