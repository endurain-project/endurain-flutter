package com.endurain.endurain.watch

import com.endurain.endurain.watchlink.HandoffFileStore
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Before
import org.junit.Test
import java.nio.file.Files

class PendingHandoffsTest {
    private lateinit var inbox: HandoffFileStore
    private lateinit var rejected: HandoffFileStore

    @Before
    fun setUp() {
        val root = Files.createTempDirectory("pending").toFile()
        inbox = HandoffFileStore(root.resolve("inbox"))
        rejected = HandoffFileStore(root.resolve("rejected"))
    }

    @Test
    fun skipsAcknowledgedStoredAndRejectedSessions() {
        inbox.save("{}".toByteArray(), "stored")
        PendingHandoffs.reject(rejected, "oversize")

        val pending =
            PendingHandoffs.select(
                published = listOf("new", "acknowledged", "stored", "oversize", "other"),
                acknowledged = setOf("acknowledged"),
                inbox = inbox,
                rejected = rejected,
            )

        assertEquals(listOf("new", "other"), pending)
    }

    @Test
    fun forgetsRejectionsOfSessionsTheWatchNoLongerPublishes() {
        PendingHandoffs.reject(rejected, "oversize")
        PendingHandoffs.reject(rejected, "deleted")

        PendingHandoffs.select(
            published = listOf("oversize"),
            acknowledged = emptySet(),
            inbox = inbox,
            rejected = rejected,
        )

        assertEquals(listOf("oversize"), rejected.entries().map { it.sessionId })
        assertNull(rejected.entry("deleted"))
    }
}
