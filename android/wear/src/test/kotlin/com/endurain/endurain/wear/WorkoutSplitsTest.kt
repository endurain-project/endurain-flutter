package com.endurain.endurain.wear

import androidx.health.services.client.data.AggregateDataType
import androidx.health.services.client.data.ComparisonType
import androidx.health.services.client.data.DataType
import androidx.health.services.client.data.ExerciseGoalType
import androidx.health.services.client.data.ExerciseTypeCapabilities
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchRecording
import com.endurain.endurain.watchlink.WatchRecordingStore
import com.endurain.endurain.watchlink.WatchSplitAlert
import com.endurain.endurain.watchlink.WatchSplitInterval
import com.endurain.endurain.watchlink.WatchSplitTracker
import com.endurain.endurain.watchlink.WatchSplitUnit
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File
import java.nio.file.Files

private const val BASE_TIME = 1_800_000_000_000L

/** How the recorder feeds the split tracker, alerts a split and keeps the tracker across a restore. */
@OptIn(ExperimentalCoroutinesApi::class)
class WorkoutSplitsTest {
    private lateinit var directory: File
    private lateinit var store: WatchRecordingStore
    private val gateway = FakeGateway()
    private val phoneSettings = FakeWatchSettingsStore()

    @Before
    fun setUp() {
        directory = File(Files.createTempDirectory("splits").toFile(), "recording")
        store = WatchRecordingStore(directory)
    }

    @After
    fun tearDown() {
        directory.parentFile?.deleteRecursively()
    }

    private fun TestScope.recorder(
        scope: CoroutineScope,
        platform: FakePlatform,
    ) = WorkoutRecorder(
        gateway = gateway,
        store = store,
        handoffs = HandoffSink { _, _ -> },
        lastWorkout = LastWorkoutSink { },
        platform = platform,
        countdownSetting = FakeCountdownSetting(),
        phoneSettings = phoneSettings,
        scope = scope,
        restoreBackoffMillis = listOf(1_000),
        ioDispatcher = StandardTestDispatcher(testScheduler),
    )

    private fun active(distance: Double) = ExerciseSnapshot(GatewayExerciseState.ACTIVE, distanceTotalMeters = distance)

    @Test
    fun aSplitOfThePhonesIntervalVibratesShowsItsCardAndIsSaved() =
        runTest {
            phoneSettings.splitIntervals = """{"run":{"unit":"distance","distanceMeters":400.0,"timeSeconds":300}}"""
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            advanceTimeBy(100_000)
            gateway.registered!!.onUpdate(active(300.0))
            assertEquals(0, platform.splitVibrations)
            advanceTimeBy(40_000)
            gateway.registered!!.onUpdate(active(500.0))

            assertEquals(1, platform.splitVibrations)
            assertEquals(WorkoutCard.Split(WatchSplitAlert.Distance(1, 120.0)), recorder.state.value.card)
            runCurrent()
            assertEquals(1, store.load()!!.recording.splits?.splitIndex)

            advanceTimeBy(WorkoutRecorder.CARD_MILLIS + 1)
            assertNull(recorder.state.value.card)
        }

    @Test
    fun aPausedWorkoutAlertsNoSplitAndItsPauseIsNotPartOfTheSplit() =
        runTest {
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(100_000)
            gateway.registered!!.onUpdate(active(200.0))
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))

            advanceTimeBy(400_000)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED, distanceTotalMeters = 1500.0))
            gateway.registered!!.onUpdate(active(1500.0))
            assertEquals(0, platform.splitVibrations)
            assertNull(recorder.state.value.card)

            advanceTimeBy(50_000)
            gateway.registered!!.onUpdate(active(1500.0))

            assertEquals(1, platform.splitVibrations)
            val alert = (recorder.state.value.card as WorkoutCard.Split).alert as WatchSplitAlert.Distance
            assertEquals(1, alert.splitIndex)
            // 1 km falls 800 of the 1300 m between 100 s and 150 s of moving time.
            assertEquals(100.0 + 50.0 * 800.0 / 1300.0, alert.splitSeconds, 1e-6)
        }

    @Test
    fun aRestoredWorkoutKeepsItsSplitsAndInterval() =
        runTest {
            val saved =
                WatchRecording(
                    sessionId = "saved",
                    activityType = WatchActivityType.RUN,
                    startedAtMillis = BASE_TIME - 760_000,
                    lastDistanceMeters = 2500.0,
                    splits =
                        WatchSplitTracker(
                            WatchSplitInterval(WatchSplitUnit.DISTANCE, 1000.0, 300),
                            splitIndex = 2,
                            boundaryDistanceMeters = 2000.0,
                            boundarySeconds = 600.0,
                            lastDistanceMeters = 2500.0,
                            lastSeconds = 750.0,
                        ),
                )
            store.begin(saved)
            // Settings that arrived since then do not change the workout's interval.
            phoneSettings.splitIntervals = """{"run":{"unit":"distance","distanceMeters":400.0}}"""
            gateway.ownership += Result.success(true)
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.restoreUnfinishedRecording()
            runCurrent()

            gateway.registered!!.onUpdate(active(2600.0))
            assertEquals(0, platform.splitVibrations)

            advanceTimeBy(140_000)
            gateway.registered!!.onUpdate(active(3100.0))

            assertEquals(1, platform.splitVibrations)
            val alert = (recorder.state.value.card as WorkoutCard.Split).alert as WatchSplitAlert.Distance
            assertEquals(3, alert.splitIndex)
            assertTrue(alert.splitSeconds > 0)
        }

    @Test
    fun aRecordingSavedWithoutSplitsAlertsNone() =
        runTest {
            store.begin(WatchRecording("saved", WatchActivityType.RUN, BASE_TIME - 600_000))
            gateway.ownership += Result.success(true)
            val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
            val recorder = recorder(this, platform)
            recorder.restoreUnfinishedRecording()
            runCurrent()

            gateway.registered!!.onUpdate(active(3000.0))

            assertEquals(0, platform.splitVibrations)
            assertNull(recorder.state.value.card)
        }

    private val everyFourHundredMetres = """{"run":{"unit":"distance","distanceMeters":400.0,"timeSeconds":300}}"""
    private val everyFiveMinutes = """{"run":{"unit":"time","distanceMeters":1000.0,"timeSeconds":300}}"""

    private fun TestScope.startRun(splits: String): FakePlatform {
        phoneSettings.splitIntervals = splits
        val platform = FakePlatform { BASE_TIME + testScheduler.currentTime }
        recorder(this, platform).also { it.start(WatchActivityType.RUN) }
        runCurrent()
        return platform
    }

    @Test
    fun healthServicesReportsEachSplitOfTheWorkout() =
        runTest {
            startRun(everyFourHundredMetres)
            assertEquals(listOf(WatchSplitInterval(WatchSplitUnit.DISTANCE, 400.0, 300)), gateway.addedMilestones)

            gateway.addedMilestones.clear()
            startRun(everyFiveMinutes)
            assertEquals(listOf(WatchSplitInterval(WatchSplitUnit.TIME, 1000.0, 300)), gateway.addedMilestones)
        }

    @Test
    fun aWatchWithoutMilestonesStillAlertsFromTheUpdates() =
        runTest {
            gateway.splitMilestones = setOf(WatchSplitUnit.TIME)

            val platform = startRun(everyFourHundredMetres)
            gateway.registered!!.onUpdate(active(500.0))

            assertEquals(emptyList<WatchSplitInterval>(), gateway.addedMilestones)
            assertEquals(1, platform.splitVibrations)
        }

    @Test
    fun aDistanceSplitNeedsTheDistanceTheWorkoutRecords() =
        runTest {
            gateway.supported = setOf(WorkoutMetric.LOCATION, WorkoutMetric.HEART_RATE)

            startRun(everyFourHundredMetres)
            assertEquals(emptyList<WatchSplitInterval>(), gateway.addedMilestones)

            startRun(everyFiveMinutes)
            assertEquals(1, gateway.addedMilestones.size)
        }

    @Test
    fun aWorkoutGoesOnWhenHealthServicesRefusesTheMilestone() =
        runTest {
            gateway.milestoneFailure = IllegalArgumentException("not supported")

            val platform = startRun(everyFourHundredMetres)
            gateway.registered!!.onUpdate(active(500.0))

            assertEquals(1, gateway.started)
            assertEquals(0, gateway.ended)
            assertEquals(1, platform.splitVibrations)
        }

    /** Health Services keeps the milestone of an exercise that outlived the app. */
    @Test
    fun aRestoredWorkoutAddsNoSecondMilestone() =
        runTest {
            val splits = WatchSplitTracker(WatchSplitInterval(WatchSplitUnit.DISTANCE, 1000.0, 300))
            store.begin(WatchRecording("saved", WatchActivityType.RUN, BASE_TIME - 60_000, splits = splits))
            gateway.ownership += Result.success(true)

            recorder(this, FakePlatform { BASE_TIME + testScheduler.currentTime }).restoreUnfinishedRecording()
            runCurrent()

            assertEquals(emptyList<WatchSplitInterval>(), gateway.addedMilestones)
        }

    /**
     * Health Services reports a time split when its own clock reaches it. The
     * recording's clock can be behind then, as it resumes only when the
     * update that says so arrives; the next update may be minutes away.
     */
    @Test
    fun aTimeSplitClosesOnTheClockThatReportsIt() =
        runTest {
            val platform = startRun(everyFiveMinutes)
            advanceTimeBy(299_800)

            gateway.registered!!.onUpdate(
                ExerciseSnapshot(
                    GatewayExerciseState.ACTIVE,
                    distanceTotalMeters = 900.0,
                    activeDurationMillis = 200_000,
                    activeDurationAtMillis = BASE_TIME + 199_750,
                ),
            )

            assertEquals(1, platform.splitVibrations)
        }

    @Test
    fun aSplitIsAMilestoneAtEachMultipleOfItsInterval() {
        val distance = HealthServicesExerciseGateway.splitMilestone(WatchSplitInterval(WatchSplitUnit.DISTANCE, 1609.344, 300))
        assertEquals(ExerciseGoalType.MILESTONE, distance.exerciseGoalType)
        assertEquals(DataType.DISTANCE_TOTAL, distance.dataTypeCondition.dataType)
        assertEquals(1609.344, distance.dataTypeCondition.threshold)
        assertEquals(1609.344, distance.period)

        val time = HealthServicesExerciseGateway.splitMilestone(WatchSplitInterval(WatchSplitUnit.TIME, 1000.0, 600))
        assertEquals(DataType.ACTIVE_EXERCISE_DURATION_TOTAL, time.dataTypeCondition.dataType)
        assertEquals(600L, time.dataTypeCondition.threshold)
        assertEquals(600L, time.period)
        assertEquals(ComparisonType.GREATER_THAN_OR_EQUAL, time.dataTypeCondition.comparisonType)
    }

    @Test
    fun theWatchSaysWhichSplitsItCanReport() {
        fun units(vararg milestones: Pair<AggregateDataType<*, *>, Set<ComparisonType>>) =
            HealthServicesExerciseGateway.splitMilestones(
                ExerciseTypeCapabilities(emptySet(), emptyMap(), mapOf(*milestones), supportsAutoPauseAndResume = false),
            )
        val reached = setOf(ComparisonType.GREATER_THAN_OR_EQUAL)

        assertEquals(emptySet<WatchSplitUnit>(), units())
        assertEquals(setOf(WatchSplitUnit.DISTANCE), units(DataType.DISTANCE_TOTAL to reached))
        assertEquals(
            setOf(WatchSplitUnit.TIME),
            units(
                DataType.ACTIVE_EXERCISE_DURATION_TOTAL to reached,
                DataType.DISTANCE_TOTAL to setOf(ComparisonType.LESS_THAN),
            ),
        )
    }
}
