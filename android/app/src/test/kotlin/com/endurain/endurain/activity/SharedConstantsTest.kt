package com.endurain.endurain.activity

import com.endurain.endurain.watchlink.HandoffFileStore
import com.endurain.endurain.watchlink.WatchProtocol
import org.junit.Assert.assertEquals
import org.junit.Test

/**
 * The phone's copies of test/fixtures/shared_constants.json, which Dart,
 * Wear OS, the iPhone and the Apple Watch tests also read.
 */
class SharedConstantsTest {
    private val constants = SharedFixtures.load("shared_constants.json")

    @Test
    fun recordingConstantsMatch() {
        assertEquals(
            constants.getInt("autoPauseDefaultDelaySeconds"),
            ActiveActivitySessionData.DEFAULT_AUTO_PAUSE_DELAY_SECONDS,
        )
        assertEquals(constants.getInt("sessionSchemaVersion"), ActiveActivitySessionData.SCHEMA_VERSION)
        assertEquals(
            constants.getDouble("phoneDistanceFilterMeters"),
            RecorderCollection.MIN_UPDATE_DISTANCE_METERS.toDouble(),
            0.0,
        )
    }

    @Test
    fun announcementConstantsMatch() {
        assertEquals(
            constants.getInt("announcementMinTimeIntervalSeconds"),
            RecorderAnnouncementDriver.MIN_TIME_INTERVAL_SECONDS,
        )
        assertEquals(
            constants.getInt("announcementMaxTimeIntervalSeconds"),
            RecorderAnnouncementDriver.MAX_TIME_INTERVAL_SECONDS,
        )
        assertEquals(
            constants.getLong("announcementCheckpointIntervalSeconds") * 1000,
            AnnouncementStateCache.DEFAULT_CHECKPOINT_INTERVAL_MILLIS,
        )
    }

    @Test
    fun watchProtocolConstantsMatch() {
        assertEquals(
            constants.getInt("autoPauseDefaultDelaySeconds"),
            WatchProtocol.DEFAULT_AUTO_PAUSE_DELAY_SECONDS,
        )
        assertEquals(
            constants.getInt("watchSettingsMinAutoPauseDelaySeconds"),
            WatchProtocol.MIN_AUTO_PAUSE_DELAY_SECONDS,
        )
        assertEquals(constants.getInt("sessionSchemaVersion"), WatchProtocol.SESSION_SCHEMA_VERSION)
        assertEquals(constants.getInt("watchSettingsVersion"), WatchProtocol.SETTINGS_VERSION)
        assertEquals(constants.getInt("watchHandoffMaxPayloadBytes"), WatchProtocol.MAX_PAYLOAD_BYTES)
        assertEquals(constants.getInt("watchHandoffMaxSessionIdBytes"), HandoffFileStore.MAX_SESSION_ID_BYTES)
    }
}
