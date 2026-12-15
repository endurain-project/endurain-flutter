package com.endurain.endurain.watch

import com.endurain.endurain.watchlink.appendLogData
import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File
import java.io.IOException
import java.nio.file.Files

class AppendLogDataTest {
    private lateinit var file: File

    @Before
    fun setUp() {
        file = File(Files.createTempDirectory("log").toFile(), "points.jsonl")
    }

    private val payload = "{\"a\":1}\n{\"a\":2}\n".toByteArray()

    @Test
    fun appendsAfterEndingACutLine() {
        file.writeText("{\"a\":0}\n{\"cut")

        appendLogData(file, payload)

        assertEquals("{\"a\":0}\n{\"cut\n{\"a\":1}\n{\"a\":2}\n", file.readText())
    }

    @Test
    fun aFailureMidWriteLeavesTheFileUnchangedAndARetryWritesEachLineOnce() {
        file.writeText("{\"a\":0}\n")
        val failure = IOException("disk full")

        try {
            appendLogData(file, payload) { log, bytes ->
                log.write(bytes, 0, bytes.size / 2)
                throw failure
            }
            throw AssertionError("expected an IOException")
        } catch (error: IOException) {
            assertSame(failure, error)
        }
        assertEquals("{\"a\":0}\n", file.readText())

        appendLogData(file, payload)

        assertEquals("{\"a\":0}\n{\"a\":1}\n{\"a\":2}\n", file.readText())
    }

    @Test
    fun aFailureKeepsTheNewlineThatEndedACutLine() {
        file.writeText("{\"cut")

        try {
            appendLogData(file, payload) { log, bytes ->
                log.write(bytes, 0, 3)
                throw IOException("disk full")
            }
        } catch (_: IOException) {
        }

        assertEquals("{\"cut\n", file.readText())
    }

    @Test
    fun aFailureOnANewFileLeavesItEmpty() {
        try {
            appendLogData(file, payload) { log, bytes ->
                log.write(bytes, 0, 3)
                throw IOException("disk full")
            }
        } catch (_: IOException) {
        }

        assertTrue(file.exists())
        assertEquals(0L, file.length())
    }
}
