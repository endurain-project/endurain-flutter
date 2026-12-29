package com.endurain.endurain.wear

import com.endurain.endurain.activity.LapMarkData
import com.endurain.endurain.watchlink.WatchAccount
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchHandoffBuilder
import com.endurain.endurain.watchlink.WatchHeartRateReading
import com.endurain.endurain.watchlink.WatchPause
import com.endurain.endurain.watchlink.WatchProtocol
import com.endurain.endurain.watchlink.WatchRecordedPoint
import com.endurain.endurain.watchlink.WatchRecording
import com.endurain.endurain.watchlink.WatchRecordingStore
import com.endurain.endurain.watchlink.WatchSplitInterval
import com.endurain.endurain.watchlink.WatchSplitTracker
import com.endurain.endurain.watchlink.WatchSplitUnit
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File
import java.nio.file.Files

private const val START = 1_800_000_000_000L

class WatchRecordingTest {
    @Test
    fun elapsedExcludesPauses() {
        var recording = WatchRecording("s", WatchActivityType.RUN, START)
        assertEquals(60_000, recording.elapsedMillis(START + 60_000))

        recording = recording.paused(START + 60_000)
        assertTrue(recording.isPaused)
        assertEquals(60_000, recording.elapsedMillis(START + 600_000))

        recording = recording.resumed(START + 120_000)
        assertEquals(1, recording.segmentIndex)
        assertEquals(90_000, recording.elapsedMillis(START + 150_000))
    }

    @Test
    fun repeatedPauseOrResumeIsIgnored() {
        var recording = WatchRecording("s", WatchActivityType.RIDE, START).resumed(START + 10_000)
        assertEquals(0, recording.segmentIndex)

        recording = recording.paused(START + 30_000).paused(START + 50_000)
        assertEquals(30_000, recording.elapsedMillis(START + 100_000))
    }

    @Test
    fun autoPauseRoundTripsAndOlderRecordingsHaveItOff() {
        val recording = WatchRecording("s", WatchActivityType.RUN, START, autoPauseEnabled = true)
        assertEquals(recording, WatchRecording.fromJson(JSONObject(recording.toJson().toString())))

        val older = JSONObject().put("sessionId", "s").put("activityType", "run").put("startedAt", START)
        assertEquals(false, WatchRecording.fromJson(older)?.autoPauseEnabled)
    }

    // A workout the app returns to after a restart still says so.
    @Test
    fun anUnavailableAutoPauseRoundTripsAndOlderRecordingsLackIt() {
        val recording = WatchRecording("s", WatchActivityType.RIDE, START, autoPauseUnavailable = true)
        assertEquals(recording, WatchRecording.fromJson(JSONObject(recording.toJson().toString())))

        val older = JSONObject().put("sessionId", "s").put("activityType", "ride").put("startedAt", START)
        assertEquals(false, WatchRecording.fromJson(older)?.autoPauseUnavailable)
    }

    @Test
    fun anAutomaticPauseIsKeptUntilTheResume() {
        val paused = WatchRecording("s", WatchActivityType.RUN, START).paused(START + 5_000, automatically = true)
        assertTrue(paused.pausedAutomatically)
        assertEquals(paused, WatchRecording.fromJson(JSONObject(paused.toJson().toString())))

        assertFalse(paused.resumed(START + 10_000).pausedAutomatically)
        assertFalse(WatchRecording("s", WatchActivityType.RUN, START).paused(START + 5_000).pausedAutomatically)
    }

    @Test
    fun olderRecordingsWereNotPausedAutomatically() {
        val older = JSONObject().put("sessionId", "s").put("activityType", "run").put("startedAt", START)
        assertEquals(false, WatchRecording.fromJson(older)?.pausedAutomatically)
    }

    @Test
    fun recordingRoundTripsThroughJson() {
        val recording = WatchRecording("s", WatchActivityType.HIKE, START).paused(START + 5_000)
        assertEquals(recording, WatchRecording.fromJson(JSONObject(recording.toJson().toString())))
    }

    @Test
    fun lapVectorsPressedOnAWatchRecording() {
        val cases = SharedFixtures.load("lap_mark_vectors.json").objects("watchCases")
        assertTrue(cases.isNotEmpty())
        for (spec in cases) {
            val startedAt = WatchProtocol.parseTimestamp(spec.getString("startedAt"))!!
            var recording = WatchRecording("vector", WatchActivityType.RUN, startedAt)
            for (event in spec.objects("events")) {
                recording =
                    when {
                        event.has("pauseAtMillis") -> recording.paused(startedAt + event.getLong("pauseAtMillis"))
                        event.has("resumeAtMillis") -> recording.resumed(startedAt + event.getLong("resumeAtMillis"))
                        else -> {
                            val at = startedAt + event.getLong("lapAtMillis")
                            recording.lapped(at, (recording.elapsedMillis(at) / 1000).toInt(), event.optionalDouble("distanceMeters"))
                                ?: recording
                        }
                    }
            }

            val expected =
                spec.objects("expect").map {
                    LapMarkData(it.getString("at"), it.getInt("elapsedSeconds"), it.optionalDouble("distanceMeters"))
                }
            assertEquals(spec.getString("name"), expected, recording.laps)
        }
    }

    @Test
    fun anIgnoredPressChangesNothing() {
        val recording = WatchRecording("s", WatchActivityType.RUN, START)

        assertNull(recording.lapped(START + 900, 0, 1.0))
        val lapped = recording.lapped(START + 60_000, 60, null)!!
        assertNull(lapped.lapped(START + 60_500, 60, null))
    }

    @Test
    fun activeTimeBetweenTwoInstantsLeavesOutThePauses() {
        val recording =
            WatchRecording("s", WatchActivityType.RUN, START)
                .paused(START + 70_000)
                .resumed(START + 130_000)
                .paused(START + 150_000)

        assertEquals(20_000, recording.activeMillisBetween(START + 60_000, START + 140_000))
        // The open pause counts up to the later instant.
        assertEquals(30_000, recording.activeMillisBetween(START + 60_000, START + 200_000))
        assertEquals(0, recording.activeMillisBetween(START + 80_000, START + 120_000))
        assertEquals(0, recording.activeMillisBetween(START + 140_000, START + 100_000))
    }

    @Test
    fun lapsRoundTripThroughJsonAndAnOlderFileHasNone() {
        val recording =
            WatchRecording("s", WatchActivityType.RUN, START)
                .lapped(START + 60_000, 60, 150.5)!!
                .lapped(START + 120_000, 120, null)!!

        assertEquals(recording, WatchRecording.fromJson(JSONObject(recording.toJson().toString())))
        assertEquals(2, WatchRecording.fromJson(JSONObject(recording.toJson().toString()))!!.laps.size)

        val older = JSONObject().put("sessionId", "s").put("activityType", "run").put("startedAt", START)
        assertTrue(WatchRecording.fromJson(older)!!.laps.isEmpty())
        assertFalse(WatchRecording("s", WatchActivityType.RUN, START).toJson().has("laps"))
    }

    @Test
    fun theHandoffCarriesTheLapsOnlyWhenThereAreAny() {
        val plain = WatchRecording("s", WatchActivityType.RUN, START)
        val lapped = plain.lapped(START + 60_000, 60, 150.5)!!

        fun session(recording: WatchRecording) =
            WatchHandoffBuilder.envelope(recording, emptyList(), emptyList(), null, START + 90_000, 90_000).getJSONObject("session")

        assertFalse(session(plain).has("laps"))
        val laps = session(lapped).getJSONArray("laps")
        assertEquals(1, laps.length())
        assertEquals(60, laps.getJSONObject(0).getInt("elapsedSeconds"))
        assertEquals(150.5, laps.getJSONObject(0).getDouble("distanceMeters"), 0.0)
    }

    @Test
    fun pointRoundTripsThroughJson() {
        val point =
            WatchRecordedPoint(
                timestampMillis = START,
                latitude = 38.7,
                longitude = -9.1,
                segmentIndex = 2,
                elevationMeters = 12.5,
                horizontalAccuracyMeters = 4.0,
                verticalAccuracyMeters = 3.0,
                headingDegrees = 90.0,
                heartRateBpm = 151,
            )
        val json = JSONObject(point.toJson().toString())

        assertEquals("2027-01-15T08:00:00.000Z", json.getString("t"))
        assertEquals(point, WatchRecordedPoint.fromJson(json))
    }

    @Test
    fun pointRejectsOutOfRangeCoordinates() {
        assertNull(WatchRecordedPoint.fromJson(JSONObject("""{"t":"2027-01-15T08:00:00.000Z","lat":91,"lon":0}""")))
        assertNull(WatchRecordedPoint.fromJson(JSONObject("""{"t":"2027-01-15T08:00:00.000Z","lat":0,"lon":181}""")))
        assertNull(WatchRecordedPoint.fromJson(JSONObject("""{"lat":0,"lon":0}""")))
    }

    @Test
    fun pausesAreKeptInTimeOrderAndRoundTripThroughJson() {
        val recording =
            WatchRecording("s", WatchActivityType.RUN, START)
                .paused(START + 10_000)
                .resumed(START + 20_000)
                .paused(START + 30_000)

        assertEquals(listOf(WatchPause(START + 10_000, START + 20_000)), recording.pauses)
        assertEquals(START + 30_000, recording.currentPauseStartedAtMillis)
        assertEquals(recording, WatchRecording.fromJson(JSONObject(recording.toJson().toString())))

        val resumed = recording.resumed(START + 45_000)
        assertNull(resumed.currentPauseStartedAtMillis)
        assertEquals(2, resumed.pauses.size)
        assertEquals(listOf(WatchPause(START + 30_000, START + 45_000)), resumed.pauses.takeLast(1))
    }

    @Test
    fun aRecordingSavedWithoutPausesLoadsWithNone() {
        val older = olderJson(0, 0, START)
        val loaded = WatchRecording.fromJson(older)!!
        assertTrue(loaded.pauses.isEmpty())
        assertNull(loaded.currentPauseStartedAtMillis)
    }

    private fun olderJson(
        segmentIndex: Int,
        activeBeforeRun: Long,
        runStartedAt: Long?,
    ): JSONObject =
        JSONObject()
            .put("sessionId", "s")
            .put("activityType", "run")
            .put("startedAt", START)
            .put("segmentIndex", segmentIndex)
            .put("activeMillisBeforeCurrentRun", activeBeforeRun)
            .apply { runStartedAt?.let { put("currentRunStartedAt", it) } }

    @Test
    fun anOlderRecordingSavedPausedBeforeAnyResumeDerivesItsPauseStart() {
        val loaded = WatchRecording.fromJson(olderJson(0, 30_000, null))!!

        assertEquals(START + 30_000, loaded.currentPauseStartedAtMillis)
        assertFalse(loaded.isRunningAt(START + 40_000))
        assertTrue(loaded.isRunningAt(START + 10_000))
        assertEquals(listOf(WatchPause(START + 30_000, START + 90_000)), loaded.pausesEndingAt(START + 90_000))
    }

    /**
     * test/fixtures/watch_segment_vectors.json: the Apple Watch tests read the
     * same cases, so both watches put a late fix in the same segment.
     */
    @Test
    fun theSegmentIsTheOneTheClockWasInThen() {
        val vectors = SharedFixtures.load("watch_segment_vectors.json")
        val startedAt = WatchProtocol.parseTimestamp(vectors.getString("startedAt"))!!
        fun at(seconds: Int) = startedAt + seconds * 1000L
        for (vector in vectors.objects("cases")) {
            var recording = WatchRecording("s", WatchActivityType.RUN, startedAt)
            for (pause in vector.objects("pauses")) {
                recording =
                    recording.paused(at(pause.getInt("startSeconds"))).resumed(at(pause.getInt("endSeconds")))
            }
            if (!vector.isNull("pausedAtSeconds")) {
                recording = recording.paused(at(vector.getInt("pausedAtSeconds")))
            }
            for (fix in vector.objects("fixes")) {
                val seconds = fix.getInt("atSeconds")
                assertEquals(
                    "${vector.getString("name")}, at $seconds",
                    if (fix.isNull("expectedSegment")) null else fix.getInt("expectedSegment"),
                    recording.segmentIndexAt(at(seconds)),
                )
            }
        }
    }

    @Test
    fun anOlderRecordingPausedAfterAResumeLeavesThePauseStartUnknown() {
        val loaded = WatchRecording.fromJson(olderJson(1, 50_000, null))!!

        assertNull(loaded.currentPauseStartedAtMillis)
        assertTrue(loaded.pausesEndingAt(START + 90_000).isEmpty())
    }

    @Test
    fun anOlderRunningRecordingGetsNoPause() {
        val loaded = WatchRecording.fromJson(olderJson(0, 0, START))!!

        assertNull(loaded.currentPauseStartedAtMillis)
        assertTrue(loaded.isRunningAt(START + 10_000))
    }

    @Test
    fun aCurrentFormatPausedRecordingIsReadAsSaved() {
        val recording =
            WatchRecording("s", WatchActivityType.RUN, START)
                .paused(START + 10_000)
                .resumed(START + 20_000)
                .paused(START + 30_000)
        assertEquals(START + 30_000, WatchRecording.fromJson(recording.toJson())?.currentPauseStartedAtMillis)

        val first = WatchRecording("s", WatchActivityType.RUN, START).paused(START + 10_000)
        assertEquals(first, WatchRecording.fromJson(first.toJson()))
    }

    @Test
    fun recordingKeepsItsLastDistanceThroughJson() {
        val recording = WatchRecording("s", WatchActivityType.RUN, 1_000, lastDistanceMeters = 12.5)
        assertEquals(12.5, WatchRecording.fromJson(recording.toJson())?.lastDistanceMeters)
        assertNull(WatchRecording.fromJson(recording.copy(lastDistanceMeters = null).toJson())?.lastDistanceMeters)
    }

    @Test
    fun recordingKeepsItsSplitTrackerThroughJson() {
        val splits =
            WatchSplitTracker(
                WatchSplitInterval(WatchSplitUnit.TIME, 1000.0, 600),
                splitIndex = 1,
                boundaryDistanceMeters = 1500.0,
                boundarySeconds = 600.0,
                lastDistanceMeters = 1600.0,
                lastSeconds = 640.0,
            )
        val recording = WatchRecording("s", WatchActivityType.RUN, START, splits = splits)

        assertEquals(splits, WatchRecording.fromJson(JSONObject(recording.toJson().toString()))?.splits)
    }

    // A recording saved before splits were tracked has no interval to keep,
    // so it goes on without split alerts.
    @Test
    fun olderRecordingsHaveNoSplitTracker() {
        val older = JSONObject().put("sessionId", "s").put("activityType", "run").put("startedAt", START)
        assertNull(WatchRecording.fromJson(older)?.splits)
    }

    @Test
    fun recordingKeepsItsAccountThroughJson() {
        val account = WatchAccount("https://endurain.example.test", "https://endurain.example.test#profile")
        val recording = WatchRecording("s", WatchActivityType.RUN, START, account = account)

        assertEquals(account, WatchRecording.fromJson(JSONObject(recording.toJson().toString()))?.account)
        assertNull(WatchRecording.fromJson(JSONObject(recording.copy(account = null).toJson().toString()))?.account)
    }

    // A recording saved before the account was kept belongs to none, so the
    // phone gives it to the next account that signs in.
    @Test
    fun olderRecordingsHaveNoAccount() {
        val older = JSONObject().put("sessionId", "s").put("activityType", "run").put("startedAt", START)
        assertNull(WatchRecording.fromJson(older)?.account)
    }
}

class WatchRecordingStoreTest {
    private lateinit var directory: File
    private lateinit var store: WatchRecordingStore

    @Before
    fun setUp() {
        directory = File(Files.createTempDirectory("recording").toFile(), "store")
        store = WatchRecordingStore(directory)
    }

    @After
    fun tearDown() {
        directory.parentFile?.deleteRecursively()
    }

    @Test
    fun nothingToLoadWithoutARecording() {
        assertNull(store.load())
    }

    @Test
    fun hasRecordingFollowsBeginAndClear() {
        assertFalse(store.hasRecording())

        store.begin(WatchRecording("s", WatchActivityType.RUN, START))
        assertTrue(store.hasRecording())

        store.clear()
        assertFalse(store.hasRecording())
    }

    @Test
    fun restoresTheRecordingAndItsPoints() {
        var recording = WatchRecording("s", WatchActivityType.HIKE, START)
        store.begin(recording)
        store.append(listOf(point(1), point(2)))
        recording = recording.paused(START + 5_000)
        store.update(recording)
        store.append(listOf(point(3)))

        val (loaded, points) = store.load()!!
        assertEquals(recording, loaded)
        assertEquals(listOf(1, 2, 3).map { START + it * 1000L }, points.map { it.timestampMillis })
    }

    @Test
    fun restoresThePauseHistoryAfterARestart() {
        val recording =
            WatchRecording("s", WatchActivityType.RUN, START)
                .paused(START + 10_000)
                .resumed(START + 20_000)
                .paused(START + 30_000)
        store.begin(recording)

        assertEquals(recording, WatchRecordingStore(directory).load()!!.recording)
    }

    @Test
    fun oldHeartRateLinesWithASegmentStillLoad() {
        store.begin(WatchRecording("s", WatchActivityType.RUN, START))
        File(directory, "heart_rate.jsonl").appendText("""{"t":"2027-01-15T08:00:01.000Z","bpm":120,"seg":1}""" + "\n")

        assertEquals(listOf(reading(1, 120)), store.load()!!.heartRate)
    }

    @Test
    fun restoresTheHeartRateReadingsAfterARestart() {
        val recording = WatchRecording("s", WatchActivityType.RUN, START)
        store.begin(recording)
        store.appendHeartRate(listOf(reading(1, 120), reading(2, 125)))
        store.appendHeartRate(listOf(reading(3, 130)))

        // A new store on the same directory is what a restarted process sees.
        val loaded = WatchRecordingStore(directory).load()!!
        assertEquals(listOf(reading(1, 120), reading(2, 125), reading(3, 130)), loaded.heartRate)
        assertTrue(loaded.points.isEmpty())
    }

    @Test
    fun skipsAHeartRateLineCutShortAndKeepsAppending() {
        store.begin(WatchRecording("s", WatchActivityType.RUN, START))
        store.appendHeartRate(listOf(reading(1, 120)))
        File(directory, "heart_rate.jsonl").appendText("""{"t":"2027-01-15T08:0""")
        store.appendHeartRate(listOf(reading(2, 121)))

        assertEquals(listOf(reading(1, 120), reading(2, 121)), store.load()!!.heartRate)
    }

    @Test
    fun clearAndBeginDropTheHeartRateReadings() {
        store.begin(WatchRecording("old", WatchActivityType.RUN, START))
        store.appendHeartRate(listOf(reading(1, 120)))
        store.begin(WatchRecording("new", WatchActivityType.RUN, START))
        assertTrue(store.load()!!.heartRate.isEmpty())

        store.appendHeartRate(listOf(reading(1, 120)))
        store.clear()
        assertFalse(File(directory, "heart_rate.jsonl").exists())
    }

    @Test
    fun aRecordingFromBeforeTheHeartRateLogHasNoReadings() {
        store.begin(WatchRecording("s", WatchActivityType.RUN, START))
        File(directory, "heart_rate.jsonl").delete()

        assertTrue(store.load()!!.heartRate.isEmpty())
    }

    @Test
    fun heartRateReadingRoundTripsThroughJson() {
        val json = JSONObject(reading(0, 151).toJson().toString())

        assertEquals("2027-01-15T08:00:00.000Z", json.getString("t"))
        assertEquals(151, json.getInt("bpm"))
        assertFalse(json.has("seg"))
        assertEquals(reading(0, 151), WatchHeartRateReading.fromJson(json))
        // A line of the log written before the segment was dropped still loads.
        val older = JSONObject("""{"t":"2027-01-15T08:00:00.000Z","bpm":151,"seg":2}""")
        assertEquals(reading(0, 151), WatchHeartRateReading.fromJson(older))
        assertNull(WatchHeartRateReading.fromJson(JSONObject("""{"t":"2027-01-15T08:00:00.000Z"}""")))
        assertNull(WatchHeartRateReading.fromJson(JSONObject("""{"bpm":90}""")))
    }

    @Test
    fun skipsALineCutShortByACrash() {
        store.begin(WatchRecording("s", WatchActivityType.RUN, START))
        store.append(listOf(point(1)))
        File(directory, "points.jsonl").appendText("""{"t":"2027-01-15T08:0""")

        assertEquals(1, store.load()!!.points.size)
    }

    @Test
    fun appendAfterALineCutShortKeepsTheNewPoints() {
        store.begin(WatchRecording("s", WatchActivityType.RUN, START))
        store.append(listOf(point(1)))
        File(directory, "points.jsonl").appendText("""{"t":"2027-01-15T08:0""")

        store.append(listOf(point(2), point(3)))

        assertEquals(listOf(1, 2, 3).map { START + it * 1000L }, store.load()!!.points.map { it.timestampMillis })
    }

    @Test
    fun loadClearsARecordingThatCannotBeParsed() {
        store.begin(WatchRecording("s", WatchActivityType.RUN, START))
        store.append(listOf(point(1)))
        File(directory, "recording.json").writeText("{not json")

        assertTrue(store.hasRecording())
        assertNull(store.load())
        assertFalse(store.hasRecording())
        assertFalse(directory.exists())
    }

    @Test
    fun loadClearsARecordingMissingRequiredFields() {
        store.begin(WatchRecording("s", WatchActivityType.RUN, START))
        File(directory, "recording.json").writeText("""{"sessionId":"s"}""")

        assertNull(store.load())
        assertFalse(store.hasRecording())
    }

    @Test
    fun beginDiscardsThePreviousRecording() {
        store.begin(WatchRecording("old", WatchActivityType.RUN, START))
        store.append(listOf(point(1)))
        store.begin(WatchRecording("new", WatchActivityType.WALK, START))

        val (loaded, points) = store.load()!!
        assertEquals("new", loaded.sessionId)
        assertTrue(points.isEmpty())
    }

    private fun point(seconds: Int) = WatchRecordedPoint(START + seconds * 1000L, 38.7, -9.1, 0)

    private fun reading(
        seconds: Int,
        bpm: Int,
    ) = WatchHeartRateReading(START + seconds * 1000L, bpm)
}

class WatchHandoffBuilderTest {
    /**
     * test/fixtures/watch_handoff_payload_vectors.json: the Dart tests read
     * the expected payloads and the Apple Watch tests build theirs, so the
     * envelope cannot drift from what the phone reads.
     */
    @Test
    fun buildsTheSharedPayloads() {
        val payloads = SharedFixtures.load("watch_handoff_payload_vectors.json").objects("payloads")
        val wear = payloads.filter { it.getString("platform") == "wear" }
        assertTrue(wear.isNotEmpty())
        for (vector in wear) {
            val input = vector.getJSONObject("recording")
            val startedAt = WatchProtocol.parseTimestamp(input.getString("startedAt"))!!
            var recording =
                WatchRecording(
                    sessionId = input.getString("sessionId"),
                    activityType = WatchActivityType.fromApiValue(input.getString("activityType"))!!,
                    startedAtMillis = startedAt,
                    autoPauseEnabled = input.getBoolean("autoPauseEnabled"),
                    lastDistanceMeters = input.optDouble("distanceMeters").takeIf(Double::isFinite),
                    account =
                        input.optJSONObject("account")?.let {
                            WatchAccount(it.getString("connectionOrigin"), it.getString("connectionProfileId"))
                        },
                )
            // The pauses and the Lap presses happen in one timeline, so each press sees the pauses before it.
            val timeline = mutableListOf<Pair<Long, (WatchRecording) -> WatchRecording>>()
            for (pause in input.objects("pauses")) {
                timeline += (pause.getLong("pausedAtSeconds") * 1000) to { r -> r.paused(startedAt + pause.getLong("pausedAtSeconds") * 1000) }
                if (pause.has("resumedAtSeconds")) {
                    timeline += (pause.getLong("resumedAtSeconds") * 1000) to { r -> r.resumed(startedAt + pause.getLong("resumedAtSeconds") * 1000) }
                }
            }
            for (press in input.optJSONArray("laps")?.let { (0 until it.length()).map(it::getJSONObject) }.orEmpty()) {
                val at = startedAt + press.getLong("atSeconds") * 1000
                timeline += (press.getLong("atSeconds") * 1000) to { r ->
                    r.lapped(at, (r.elapsedMillis(at) / 1000).toInt(), press.optionalDouble("distanceMeters")) ?: r
                }
            }
            for ((_, apply) in timeline.sortedBy { it.first }) recording = apply(recording)
            val points =
                input.objects("points").map {
                    WatchRecordedPoint(
                        timestampMillis = WatchProtocol.parseTimestamp(it.getString("t"))!!,
                        latitude = it.getDouble("lat"),
                        longitude = it.getDouble("lon"),
                        segmentIndex = it.getInt("seg"),
                        elevationMeters = it.optDouble("ele").takeIf(Double::isFinite),
                        horizontalAccuracyMeters = it.optDouble("hAcc").takeIf(Double::isFinite),
                        verticalAccuracyMeters = it.optDouble("vAcc").takeIf(Double::isFinite),
                        headingDegrees = it.optDouble("head").takeIf(Double::isFinite),
                        heartRateBpm = if (it.has("hr")) it.getInt("hr") else null,
                    )
                }

            val readings =
                input.objects("heartRate").map {
                    WatchHeartRateReading(
                        timestampMillis = WatchProtocol.parseTimestamp(it.getString("t"))!!,
                        bpm = it.getInt("bpm"),
                    )
                }

            // The readings go through the store, as a recording recovered after a kill does.
            val store = WatchRecordingStore(File(Files.createTempDirectory("vector").toFile(), "store"))
            val recovered =
                try {
                    store.begin(recording)
                    store.append(points)
                    store.appendHeartRate(readings)
                    store.load()!!
                } finally {
                    store.directory.parentFile?.deleteRecursively()
                }

            val built =
                WatchHandoffBuilder.bytes(
                    recovered.recording,
                    recovered.points,
                    recovered.heartRate,
                    recording.lastDistanceMeters,
                    endedAtMillis = WatchProtocol.parseTimestamp(input.getString("endedAt"))!!,
                    elapsedMillis = (input.getDouble("elapsedSeconds") * 1000).toLong(),
                )

            assertEquals(
                vector.getString("name"),
                plainJson(vector.getJSONObject("expected")),
                plainJson(JSONObject(built.toString(Charsets.UTF_8))),
            )
        }
    }

    @Test
    fun buildsTheEnvelopeDartReads() {
        val recording =
            WatchRecording("B7E2", WatchActivityType.RIDE, START)
                .paused(START + 30_000)
                .resumed(START + 60_000)
        val points =
            listOf(
                WatchRecordedPoint(START + 70_000, 1.0, 2.0, 1),
                WatchRecordedPoint(START + 10_000, 3.0, 4.0, 0),
            )

        val envelope =
            JSONObject(
                WatchHandoffBuilder
                    .bytes(recording, points, emptyList(), null, endedAtMillis = START + 90_000, elapsedMillis = 59_600)
                    .toString(Charsets.UTF_8),
            )

        assertEquals(3, envelope.getInt("version"))
        assertEquals("wearOs", envelope.getString("source"))
        assertFalse(envelope.has("healthWorkoutId"))
        val session = envelope.getJSONObject("session")
        assertEquals(5, session.getInt("schemaVersion"))
        assertEquals("B7E2", session.getString("localSessionId"))
        assertEquals("ride", session.getString("activityType"))
        assertEquals("completed", session.getString("status"))
        assertEquals("2027-01-15T08:00:00.000Z", session.getString("startedAt"))
        assertEquals("2027-01-15T08:01:30.000Z", session.getString("endedAt"))
        assertEquals(60, session.getInt("elapsedDurationSeconds"))
        assertEquals(1, session.getInt("currentSegmentIndex"))
        assertFalse(session.getBoolean("autoPauseEnabled"))
        val encoded = envelope.getJSONArray("points")
        assertEquals(listOf(0, 1), (0 until encoded.length()).map { encoded.getJSONObject(it).getInt("seg") })
        assertEquals(0, envelope.getJSONArray("heartRate").length())
        assertFalse(envelope.has("distanceMeters"))
        val pauses = envelope.getJSONArray("pauses")
        assertEquals(1, pauses.length())
        assertEquals("2027-01-15T08:00:30.000Z", pauses.getJSONObject(0).getString("start"))
        assertEquals("2027-01-15T08:01:00.000Z", pauses.getJSONObject(0).getString("end"))
    }

    @Test
    fun anOpenPauseEndsWithTheWorkout() {
        val recording = WatchRecording("s", WatchActivityType.RUN, START).paused(START + 20_000)

        val pauses = WatchHandoffBuilder.envelope(recording, emptyList(), emptyList(), null, START + 50_000, 20_000).getJSONArray("pauses")

        assertEquals(1, pauses.length())
        assertEquals("2027-01-15T08:00:20.000Z", pauses.getJSONObject(0).getString("start"))
        assertEquals("2027-01-15T08:00:50.000Z", pauses.getJSONObject(0).getString("end"))
    }

    @Test
    fun theEnvelopeAlwaysListsThePauses() {
        val recording = WatchRecording("s", WatchActivityType.RUN, START)

        val envelope = WatchHandoffBuilder.envelope(recording, emptyList(), emptyList(), null, START + 1_000, 1_000)

        assertEquals(0, envelope.getJSONArray("pauses").length())
    }

    @Test
    fun heartRateReadingsInTheEnvelopeCarryNoSegment() {
        val recording = WatchRecording("s", WatchActivityType.RUN, START)
        val readings = listOf(WatchHeartRateReading(START + 5_000, 100))

        val entry = WatchHandoffBuilder.envelope(recording, emptyList(), readings, null, START + 9_000, 9_000).getJSONArray("heartRate").getJSONObject(0)

        assertEquals(setOf("t", "bpm"), entry.keys().asSequence().toSet())
    }

    @Test
    fun distanceIsOmittedUnlessAboveZero() {
        val recording = WatchRecording("s", WatchActivityType.RUN, START)

        for (distance in listOf(null, 0.0)) {
            val envelope = WatchHandoffBuilder.envelope(recording, emptyList(), emptyList(), distance, START + 1_000, 1_000)
            assertFalse(envelope.has("distanceMeters"))
        }
        val envelope = WatchHandoffBuilder.envelope(recording, emptyList(), emptyList(), 12.5, START + 1_000, 1_000)
        assertEquals(12.5, envelope.getDouble("distanceMeters"), 0.0)
    }

    @Test
    fun theEnvelopeSaysWhetherTheWorkoutAutoPaused() {
        val recording = WatchRecording("s", WatchActivityType.RUN, START, autoPauseEnabled = true)

        val session = WatchHandoffBuilder.envelope(recording, emptyList(), emptyList(), null, START + 1_000, 1_000).getJSONObject("session")

        assertTrue(session.getBoolean("autoPauseEnabled"))
    }

    /**
     * test/fixtures/watch_interrupted_end_vectors.json: the Apple Watch tests
     * read the same cases, so both watches date a recording cut short alike.
     */
    @Test
    fun endsAnInterruptedRecordingAsTheSharedVectors() {
        val vectors = SharedFixtures.load("watch_interrupted_end_vectors.json")
        val startedAt = WatchProtocol.parseTimestamp(vectors.getString("startedAt"))!!
        fun at(seconds: Int) = startedAt + seconds * 1000L
        for (vector in vectors.objects("cases")) {
            var recording = WatchRecording("s", WatchActivityType.RUN, startedAt)
            if (!vector.isNull("pausedAtSeconds")) {
                recording = recording.paused(at(vector.getInt("pausedAtSeconds")))
            }
            val pointTimes = vector.getJSONArray("points")
            val points = (0 until pointTimes.length()).map { WatchRecordedPoint(at(pointTimes.getInt(it)), 0.0, 0.0, 0) }
            val readingTimes = vector.getJSONArray("heartRate")
            val readings = (0 until readingTimes.length()).map { WatchHeartRateReading(at(readingTimes.getInt(it)), 120) }

            assertEquals(
                vector.getString("name"),
                at(vector.getInt("expectedEndSeconds")),
                WatchHandoffBuilder.endOfInterruptedRecording(recording, points, readings),
            )
        }
    }
}
