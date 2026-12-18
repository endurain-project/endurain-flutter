package com.endurain.endurain.wear

import com.endurain.endurain.watchlink.HandoffFileStore
import com.endurain.endurain.watchlink.WatchProtocol
import org.junit.Assert.assertEquals
import org.junit.Test
import java.util.concurrent.TimeUnit

/**
 * The Wear OS copies of test/fixtures/shared_constants.json, which Dart, the
 * phone apps and the Apple Watch tests also read.
 */
class SharedConstantsTest {
    private val constants = SharedFixtures.load("shared_constants.json")

    @Test
    fun routeConstantsMatch() {
        assertEquals(
            constants.getDouble("watchMaxHorizontalAccuracyMeters"),
            LocationSampleMapper.MAX_HORIZONTAL_ERROR_METERS,
            0.0,
        )
        assertEquals(
            TimeUnit.SECONDS.toMillis(constants.getLong("watchHeartRateFreshnessSeconds")),
            LocationSampleMapper.HEART_RATE_FRESHNESS_MILLIS,
        )
        assertEquals(constants.getInt("watchPointFlushThreshold"), WorkoutTrack.POINT_FLUSH_THRESHOLD)
    }

    @Test
    fun handoffConstantsMatch() {
        assertEquals(
            TimeUnit.DAYS.toMillis(constants.getLong("watchHandoffRetentionDays")),
            PhoneLink.RETENTION_MILLIS,
        )
        assertEquals(
            constants.getInt("autoPauseDefaultDelaySeconds"),
            WatchProtocol.DEFAULT_AUTO_PAUSE_DELAY_SECONDS,
        )
        assertEquals(constants.getInt("sessionSchemaVersion"), WatchProtocol.SESSION_SCHEMA_VERSION)
        assertEquals(constants.getInt("watchSettingsVersion"), WatchProtocol.SETTINGS_VERSION)
        assertEquals(constants.getInt("watchHandoffMaxPayloadBytes"), WatchProtocol.MAX_PAYLOAD_BYTES)
        assertEquals(constants.getInt("watchHandoffMaxSessionIdBytes"), HandoffFileStore.MAX_SESSION_ID_BYTES)
    }
}
