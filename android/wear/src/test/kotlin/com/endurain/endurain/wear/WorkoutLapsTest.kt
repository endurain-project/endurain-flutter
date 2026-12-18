package com.endurain.endurain.wear

import com.endurain.endurain.activity.LapMarkData
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchRecording
import com.endurain.endurain.watchlink.WatchRecordingStore
import com.endurain.endurain.watchlink.WatchSplitAlert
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

/** The Lap press: when the recorder takes it, what it saves and shows, and where its moving seconds come from. */
@OptIn(ExperimentalCoroutinesApi::class)
class WorkoutLapsTest {
    private lateinit var directory: File
    private lateinit var store: WatchRecordingStore
    private val gateway = FakeGateway()
    private val phoneSettings = FakeWatchSettingsStore()

    @Before
    fun setUp() {
        directory = File(Files.createTempDirectory("laps").toFile(), "recording")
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

    private fun active(distance: Double? = null) = ExerciseSnapshot(GatewayExerciseState.ACTIVE, distanceTotalMeters = distance)

    private fun TestScope.platform() = FakePlatform { BASE_TIME + testScheduler.currentTime }

    @Test
    fun aPressWhileRunningMarksSavesVibratesAndShowsTheLapCard() =
        runTest {
            val platform = platform()
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(125_000)
            gateway.registered!!.onUpdate(active(410.5))

            recorder.lap()

            val mark = LapMarkData(isoAt(125_000), 125, 410.5)
            assertEquals(listOf(mark), recorder.state.value.recording!!.laps)
            assertEquals(WorkoutCard.Lap(WatchLap(1, 125, 410.5)), recorder.state.value.card)
            assertEquals(1, platform.splitVibrations)
            runCurrent()
            assertEquals(listOf(mark), store.load()!!.recording.laps)

            advanceTimeBy(WorkoutRecorder.CARD_MILLIS + 1)
            assertNull(recorder.state.value.card)
        }

    @Test
    fun theSecondLapCardShowsTheLapAloneNotTheTotal() =
        runTest {
            val recorder = recorder(this, platform())
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(125_000)
            gateway.registered!!.onUpdate(active(400.0))
            recorder.lap()
            advanceTimeBy(100_000)
            gateway.registered!!.onUpdate(active(1000.0))
            recorder.lap()

            assertEquals(WorkoutCard.Lap(WatchLap(2, 100, 600.0)), recorder.state.value.card)
        }

    @Test
    fun theLapsFollowTheSharedVectors() {
        for (case in SharedFixtures.load("lap_mark_vectors.json").objects("lapCases")) {
            val name = case.getString("name")
            val marks =
                case.objects("marks").map {
                    LapMarkData(it.getString("at"), it.getInt("elapsedSeconds"), it.optionalDouble("distanceMeters"))
                }
            val end = case.optJSONObject("end")?.let { LapEnd(it.getInt("elapsedSeconds"), it.optionalDouble("distanceMeters")) }
            val expected =
                case.objects("expect").map {
                    WatchLap(it.getInt("number"), it.getInt("seconds"), it.optionalDouble("meters"))
                }

            assertEquals(name, expected, watchLaps(marks, end))
        }
    }

    @Test
    fun aDoublePressIsIgnored() =
        runTest {
            val platform = platform()
            val recorder = recorder(this, platform)
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(125_000)
            recorder.lap()

            advanceTimeBy(500)
            recorder.lap()

            assertEquals(1, recorder.state.value.recording!!.laps.size)
            assertEquals(1, platform.splitVibrations)
        }

    @Test
    fun aPressWhilePausedOrBeforeTheWorkoutRunsIsIgnored() =
        runTest {
            val platform = platform()
            val recorder = recorder(this, platform)
            recorder.lap()
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(125_000)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))
            advanceTimeBy(10_000)

            recorder.lap()

            assertTrue(recorder.state.value.recording!!.laps.isEmpty())
            assertNull(recorder.state.value.card)
            assertEquals(0, platform.splitVibrations)
        }

    @Test
    fun aLapReplacesAShownSplitCardAndTheOldTimerLeavesItBe() =
        runTest {
            phoneSettings.splitIntervals = """{"run":{"unit":"distance","distanceMeters":400.0,"timeSeconds":300}}"""
            val recorder = recorder(this, platform())
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(100_000)
            gateway.registered!!.onUpdate(active(300.0))
            advanceTimeBy(40_000)
            gateway.registered!!.onUpdate(active(500.0))
            assertTrue(recorder.state.value.card is WorkoutCard.Split)

            advanceTimeBy(3_000)
            recorder.lap()
            assertTrue(recorder.state.value.card is WorkoutCard.Lap)

            // The split card's own 5 s end falls inside the lap card's.
            advanceTimeBy(3_000)
            assertTrue(recorder.state.value.card is WorkoutCard.Lap)
            advanceTimeBy(2_100)
            assertNull(recorder.state.value.card)
        }

    @Test
    fun aSplitReplacesAShownLapCard() =
        runTest {
            phoneSettings.splitIntervals = """{"run":{"unit":"distance","distanceMeters":400.0,"timeSeconds":300}}"""
            val recorder = recorder(this, platform())
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(100_000)
            gateway.registered!!.onUpdate(active(300.0))
            recorder.lap()
            assertTrue(recorder.state.value.card is WorkoutCard.Lap)

            advanceTimeBy(2_000)
            gateway.registered!!.onUpdate(active(500.0))

            assertTrue((recorder.state.value.card as WorkoutCard.Split).alert is WatchSplitAlert.Distance)
        }

    @Test
    fun aRestoredWorkoutKeepsItsLaps() =
        runTest {
            val earlier = LapMarkData(isoAt(-240_000), 60, 150.0)
            store.begin(
                WatchRecording("saved", WatchActivityType.RUN, BASE_TIME - 300_000, laps = listOf(earlier)),
            )
            gateway.ownership += Result.success(true)
            val recorder = recorder(this, platform())

            recorder.restoreUnfinishedRecording()
            runCurrent()
            assertEquals(listOf(earlier), recorder.state.value.recording!!.laps)

            recorder.lap()

            val laps = recorder.state.value.recording!!.laps
            assertEquals(listOf(60, 300), laps.map { it.elapsedSeconds })
            assertEquals(2, (recorder.state.value.card as WorkoutCard.Lap).lap.number)
        }

    @Test
    fun movingSecondsProjectTheLatestCheckpointToThePress() =
        runTest {
            val recorder = recorder(this, platform())
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(120_000)
            // Health Services counted 100.4 s of moving time 10 s ago.
            gateway.registered!!.onUpdate(
                ExerciseSnapshot(
                    GatewayExerciseState.ACTIVE,
                    activeDurationMillis = 100_400,
                    activeDurationAtMillis = BASE_TIME + 110_000,
                ),
            )
            advanceTimeBy(5_000)

            recorder.lap()

            // 100.4 s + the 15 s since the checkpoint, the fraction dropped.
            assertEquals(115, recorder.state.value.recording!!.laps.single().elapsedSeconds)
        }

    @Test
    fun movingSecondsLeaveOutAPauseSinceTheCheckpoint() =
        runTest {
            val recorder = recorder(this, platform())
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(60_000)
            gateway.registered!!.onUpdate(
                ExerciseSnapshot(
                    GatewayExerciseState.ACTIVE,
                    activeDurationMillis = 60_000,
                    activeDurationAtMillis = BASE_TIME + 60_000,
                ),
            )
            advanceTimeBy(10_000)
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.PAUSED))
            advanceTimeBy(60_000)
            // The resume's update brings no newer checkpoint.
            gateway.registered!!.onUpdate(ExerciseSnapshot(GatewayExerciseState.ACTIVE))
            advanceTimeBy(10_000)

            recorder.lap()

            // 60 s at the checkpoint, 10 s before the pause and 10 s after it.
            assertEquals(80, recorder.state.value.recording!!.laps.single().elapsedSeconds)
        }

    @Test
    fun movingSecondsFallBackToTheRecordingClockBeforeTheFirstCheckpoint() =
        runTest {
            val recorder = recorder(this, platform())
            recorder.start(WatchActivityType.RUN)
            runCurrent()
            advanceTimeBy(125_900)

            recorder.lap()

            assertEquals(125, recorder.state.value.recording!!.laps.single().elapsedSeconds)
        }

    private fun isoAt(offsetMillis: Long) = com.endurain.endurain.activity.IsoTime.format(java.util.Date(BASE_TIME + offsetMillis))
}
