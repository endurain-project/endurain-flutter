package com.endurain.endurain.watch

import com.endurain.endurain.activity.SharedFixtures
import com.endurain.endurain.watchlink.WatchProtocol
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import java.io.ByteArrayInputStream

@RunWith(RobolectricTestRunner::class)
class WatchProtocolTest {
    /**
     * test/fixtures/watch_handoff_payload_vectors.json: Dart and Swift read
     * the same versions, so a handoff the phone stores is one Dart reads.
     */
    @Test
    fun acceptsTheSharedPayloadVersions() {
        val vectors = SharedFixtures.load("watch_handoff_payload_vectors.json")
        assertEquals(vectors.getInt("currentVersion"), WatchProtocol.PAYLOAD_VERSION)
        val versions = vectors.getJSONArray("versions")
        assertTrue(versions.length() > 0)
        for (index in 0 until versions.length()) {
            val vector = versions.getJSONObject(index)
            val version = if (vector.isNull("version")) null else vector.getInt("version")
            assertEquals(
                vector.getString("name"),
                vector.getBoolean("accepted"),
                WatchProtocol.isSupportedVersion(version),
            )
        }
    }

    @Test
    fun readCappedReturnsPayloadsWithinTheLimit() {
        val data = ByteArray(20_000) { it.toByte() }
        assertEquals(data.toList(), WatchProtocol.readCapped(ByteArrayInputStream(data), maxBytes = 20_000)?.toList())
    }

    @Test
    fun readCappedDropsOversizePayloads() {
        val data = ByteArray(20_001)
        assertNull(WatchProtocol.readCapped(ByteArrayInputStream(data), maxBytes = 20_000))
    }

    @Test
    fun dataLayerUriUsesTheWearSchemeAndKeepsThePath() {
        val uri = WatchProtocol.dataLayerUri(WatchProtocol.ackPath("session/1"))
        assertEquals("wear", uri.scheme)
        assertEquals(WatchProtocol.ackPath("session/1"), uri.path)
    }
}
