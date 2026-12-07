package com.endurain.endurain.watch

import com.endurain.endurain.watchlink.writeFileAtomically
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File
import java.io.IOException
import java.nio.file.Files

class WriteFileAtomicallyTest {
    private lateinit var directory: File
    private lateinit var target: File

    @Before
    fun setUp() {
        directory = Files.createTempDirectory("atomic").toFile()
        target = File(directory, "state.json")
    }

    @Test
    fun writesTheFullPayloadAndLeavesNoTemporaryFile() {
        writeFileAtomically(target, "first".toByteArray())

        assertEquals("first", target.readText())
        assertEquals(listOf("state.json"), directory.list()!!.toList())
    }

    @Test
    fun replacesAnExistingFile() {
        target.writeText("old and longer content")

        writeFileAtomically(target, "new".toByteArray())

        assertArrayEquals("new".toByteArray(), target.readBytes())
        assertEquals(listOf("state.json"), directory.list()!!.toList())
    }

    @Test
    fun aFailedWriteKeepsThePreviousFile() {
        target.writeText("previous")
        // A directory squatting on the temporary name makes the write fail.
        val blocker = File(directory, "state.json.tmp")
        assertTrue(blocker.mkdir())
        File(blocker, "child").writeText("x")

        try {
            writeFileAtomically(target, "new".toByteArray())
            throw AssertionError("expected an IOException")
        } catch (_: IOException) {
            // expected
        }

        assertEquals("previous", target.readText())
    }

    @Test
    fun aFailedRenameDeletesTheTemporaryFile() {
        // A non-empty directory at the target makes the rename fail.
        assertTrue(target.mkdir())
        File(target, "child").writeText("x")

        try {
            writeFileAtomically(target, "new".toByteArray())
            throw AssertionError("expected an IOException")
        } catch (_: IOException) {
            // expected
        }

        assertFalse(File(directory, "state.json.tmp").exists())
        assertTrue(target.isDirectory)
    }
}
