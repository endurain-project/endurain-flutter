package com.endurain.endurain.activity

import java.io.File
import java.util.Date
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

/**
 * JVM unit tests for [ActivePointsLog], the durable append-only points log that
 * backs crash-recovery and draining for the Android background recorder.
 *
 * A regression here silently drops or corrupts a user's in-progress activity,
 * so the drain offset, malformed-line tolerance, and orphaned-session
 * reconstruction are locked down. Semantics must stay compatible with the Dart
 * `FileActiveActivityStore` so either recorder can recover the other's state.
 */
class ActivePointsLogTest {

    @get:Rule
    val tempFolder = TemporaryFolder()

    private fun newLog(): Pair<ActivePointsLog, File> {
        val file = File(tempFolder.newFolder("active"), "points.jsonl")
        return ActivePointsLog(file) to file
    }

    private fun point(
        second: Int,
        segment: Int = 0,
        lat: Double = 38.7,
        lon: Double = -9.1,
    ): RecordedActivityPointData {
        return RecordedActivityPointData(
            timestamp = IsoTime.format(Date(BASE_EPOCH_MILLIS + second * 1000L)),
            latitude = lat,
            longitude = lon,
            segmentIndex = segment,
        )
    }

    @Test
    fun readIsEmptyBeforeAnythingIsWritten() {
        val (log, _) = newLog()

        assertTrue(log.read().isEmpty())
        assertEquals(0, log.count())
        assertNull(log.last())
        assertNull(log.orphanedSession())
    }

    @Test
    fun appendThenReadReturnsEveryPointInOrder() {
        val (log, _) = newLog()

        log.append(listOf(point(0, segment = 0), point(30, segment = 1)))
        log.append(listOf(point(60, segment = 2)))

        assertEquals(listOf(0, 1, 2), log.read().map { it.segmentIndex })
        assertEquals(3, log.count())
    }

    @Test
    fun appendIsANoOpForAnEmptyBatch() {
        val (log, file) = newLog()

        log.append(emptyList())

        assertEquals(0, log.count())
        // No batch means no file is created; recovery must treat this as empty.
        assertTrue(!file.exists())
    }

    @Test
    fun readSkipsValidPointsBeforeTheOffset() {
        val (log, _) = newLog()
        log.append(
            listOf(
                point(0, segment = 0),
                point(30, segment = 1),
                point(60, segment = 2),
                point(90, segment = 3),
            ),
        )

        // Draining after acknowledging the first two points must return only
        // the remaining, still-pending points.
        assertEquals(
            listOf(2, 3),
            log.read(sinceOffset = 2).map { it.segmentIndex },
        )
    }

    @Test
    fun pagedReadsMatchTheSharedVector() {
        val vectors = SharedFixtures.load("active_points_log_vectors.json")
        val lines = vectors.getJSONArray("lines")
        val reads = vectors.getJSONArray("reads")
        for (warm in listOf(false, true)) {
            val file = File(tempFolder.newFolder("vector-$warm"), "points.jsonl")
            val log = ActivePointsLog(file)
            file.writeText((0 until lines.length()).joinToString("\n") { lines.getString(it) } + "\n")
            if (warm) {
                // Builds the checkpoint index, so reads seek instead of scanning.
                assertEquals(vectors.getInt("count"), log.count())
            }
            for (index in 0 until reads.length()) {
                val read = reads.getJSONObject(index)
                val expected = read.getJSONArray("segments")
                assertEquals(
                    "warm=$warm read=$read",
                    (0 until expected.length()).map { expected.getInt(it) },
                    log.read(read.getInt("sinceOffset"), read.getInt("limit")).map { it.segmentIndex },
                )
            }
        }
    }

    @Test
    fun appendingAfterAPartialLineKeepsTheFirstNewPoint() {
        val vector = SharedFixtures.load("active_points_log_vectors.json")
            .getJSONObject("partialLineAppend")
        val lines = vector.getJSONArray("lines")
        val append = vector.getJSONArray("append")
        val expected = vector.getJSONArray("segments")
            .let { array -> (0 until array.length()).map { array.getInt(it) } }
        for (warm in listOf(false, true)) {
            val file = File(tempFolder.newFolder("partial-$warm"), "points.jsonl")
            file.writeText(
                (0 until lines.length()).joinToString("") { lines.getString(it) + "\n" } +
                    vector.getString("partialLine"),
            )
            val log = ActivePointsLog(file)
            if (warm) {
                // Builds the index, so the append starts from a cached state.
                log.count()
            }

            log.append(
                (0 until append.length()).map {
                    RecordedActivityPointData.tryParseLine(append.getString(it))!!
                },
            )

            assertEquals("warm=$warm", vector.getInt("count"), log.count())
            assertEquals("warm=$warm", expected, log.read().map { it.segmentIndex })
            assertEquals("warm=$warm", expected, ActivePointsLog(file).read().map { it.segmentIndex })
            assertEquals("warm=$warm", expected.last(), log.last()?.segmentIndex)
        }
    }

    @Test
    fun orphanedSessionsMatchTheSharedVector() {
        val cases = SharedFixtures.load("active_points_log_vectors.json")
            .getJSONArray("orphanedSessions")
        assertTrue(cases.length() > 0)
        for (index in 0 until cases.length()) {
            val spec = cases.getJSONObject(index)
            val name = spec.getString("name")
            val lines = spec.getJSONArray("lines")
            val file = File(tempFolder.newFolder("orphan-$index"), "points.jsonl")
            file.writeText((0 until lines.length()).joinToString("") { lines.getString(it) + "\n" })

            val session = ActivePointsLog(file).orphanedSession()

            if (spec.isNull("expect")) {
                assertNull(name, session)
                continue
            }
            val expect = spec.getJSONObject("expect")
            assertNotNull(name, session)
            assertEquals(name, "recovered_${file.lastModified()}", session!!.localSessionId)
            assertEquals(name, ActiveActivitySessionData.STATUS_FAILED, session.status)
            assertEquals(name, expect.getString("startedAt"), session.startedAt)
            assertEquals(name, expect.getString("endedAt"), session.endedAt)
            assertEquals(name, expect.getInt("elapsedDurationSeconds"), session.elapsedDurationSeconds)
            assertEquals(name, expect.getInt("currentSegmentIndex"), session.currentSegmentIndex)
        }
    }

    @Test
    fun malformedLinesAreSkippedWithoutConsumingTheOffset() {
        val (log, file) = newLog()
        log.append(listOf(point(0, segment = 0)))
        // A corrupt entry between two valid points must not shift the drain
        // offset, or a real pending point would be silently dropped.
        file.appendText("not-json\n")
        file.appendText("{\"missing\":\"coords\"}\n")
        log.append(listOf(point(30, segment = 5)))

        assertEquals(2, log.count())
        assertEquals(listOf(0, 5), log.read().map { it.segmentIndex })
        assertEquals(
            listOf(5),
            log.read(sinceOffset = 1).map { it.segmentIndex },
        )
    }

    @Test
    fun lastReturnsTheMostRecentValidPointIgnoringTrailingGarbage() {
        val (log, file) = newLog()
        log.append(listOf(point(0, segment = 0), point(30, segment = 4)))
        file.appendText("garbage\n")

        assertEquals(4, log.last()?.segmentIndex)
    }

    @Test
    fun orphanedSessionReconstructsAFailedSessionSpanningTheRecordedPoints() {
        val (log, _) = newLog()
        log.append(listOf(point(0, segment = 0), point(120, segment = 2)))

        val session = log.orphanedSession()

        assertNotNull(session)
        assertEquals(ActiveActivitySessionData.STATUS_FAILED, session!!.status)
        assertEquals("other", session.activityType)
        assertEquals(120, session.elapsedDurationSeconds)
        assertEquals(2, session.currentSegmentIndex)
        assertTrue(session.localSessionId.startsWith("recovered_"))
    }

    @Test
    fun orphanedSessionIsNullWhenOnlyMalformedLinesExist() {
        val (log, file) = newLog()
        file.appendText("nope\n\n{\"broken\":true}\n")

        assertNull(log.orphanedSession())
        assertEquals(0, log.count())
    }

    @Test
    fun cachedReadsMatchAFullScanAcrossCheckpoints() {
        val (log, file) = newLog()
        var second = 0
        repeat(5) { batch ->
            log.append((0 until 47).map { point(second++, segment = second) })
            // Written behind the log's back, so its cache must rebuild.
            file.appendText("not-json\n")
            if (batch % 2 == 0) {
                log.count()
            }
        }
        log.append((0 until 30).map { point(second++, segment = second) })

        val fresh = ActivePointsLog(file)
        assertEquals(265, log.count())
        assertEquals(fresh.count(), log.count())
        assertEquals(fresh.last(), log.last())
        for (offset in listOf(-1, 0, 1, 63, 64, 65, 128, 200, 264, 265, 300)) {
            val expected = ActivePointsLog(file).read(offset)
            assertEquals("offset $offset", expected, log.read(offset))
            assertEquals("offset $offset", maxOf(0, 265 - maxOf(offset, 0)), expected.size)
        }
    }

    @Test
    fun countAndLastFollowAppendsWithoutRescanning() {
        val (log, _) = newLog()
        assertEquals(0, log.count())

        log.append(listOf(point(0, segment = 0)))
        assertEquals(1, log.count())
        log.append(listOf(point(30, segment = 1), point(60, segment = 2)))

        assertEquals(3, log.count())
        assertEquals(2, log.last()?.segmentIndex)
        assertEquals(listOf(1, 2), log.read(sinceOffset = 1).map { it.segmentIndex })
    }

    @Test
    fun aWriteFromElsewhereRebuildsTheCache() {
        val (log, file) = newLog()
        log.append(listOf(point(0, segment = 0)))
        assertEquals(1, log.count())

        file.appendText(point(30, segment = 7).toJsonLine() + "\n")

        assertEquals(2, log.count())
        assertEquals(7, log.last()?.segmentIndex)
        assertEquals(listOf(7), log.read(sinceOffset = 1).map { it.segmentIndex })
    }

    @Test
    fun appendingAfterAPartialLineStaysConsistentWithAFullScan() {
        val (log, file) = newLog()
        log.append(listOf(point(0, segment = 0)))
        log.count()
        file.appendText("{\"partial\":")
        log.count()

        log.append(listOf(point(30, segment = 1)))
        log.append(listOf(point(60, segment = 2)))

        val fresh = ActivePointsLog(file)
        assertEquals(fresh.count(), log.count())
        assertEquals(fresh.read(), log.read())
        assertEquals(2, log.last()?.segmentIndex)
    }

    @Test
    fun aDeletedFileReadsAsEmptyAndStartsOver() {
        val (log, file) = newLog()
        log.append(listOf(point(0, segment = 0), point(30, segment = 1)))
        assertEquals(2, log.count())

        file.delete()
        assertEquals(0, log.count())
        assertNull(log.last())

        log.append(listOf(point(60, segment = 3)))
        assertEquals(1, log.count())
        assertEquals(listOf(3), log.read().map { it.segmentIndex })
    }

    private companion object {
        // Fixed, deterministic epoch (2023-11-14T22:13:20Z) so timestamp math
        // in the tests never depends on the wall clock.
        const val BASE_EPOCH_MILLIS = 1_700_000_000_000L
    }
}
