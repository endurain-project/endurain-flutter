package com.endurain.endurain.activity

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * Unit tests for [AnnouncementScheduler]: the sequencing that ties the
 * durable [AnnouncementStateData] to [AnnouncementThresholdCalculator] and
 * [AnnouncementSpeechBuilder] for GPS and elapsed-time callbacks. These tests
 * exercise the exact "durable, no duplicates, interpolated" contract the
 * announcement feature depends on:
 * - a threshold is announced exactly once, even across two separate
 *   `onFix` calls (the durable progress carries forward);
 * - a segment break (pause/resume or a GPS gap) never counts as distance
 *   covered;
 * - a fix [AnnouncementDistanceFilter] drops never counts as distance;
 * - distance- and time-based intervals both work.
 *
 * Runs on Robolectric for the system's duration formatter.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class AnnouncementSchedulerTest {

    private fun baseState(
        intervalUnit: String = AnnouncementStateData.UNIT_DISTANCE,
        distanceIntervalMeters: Double = 1000.0,
        timeIntervalSeconds: Int = 300,
    ) = AnnouncementStateData(
        enabled = true,
        duckOtherAudio = true,
        intervalUnit = intervalUnit,
        distanceIntervalMeters = distanceIntervalMeters,
        timeIntervalSeconds = timeIntervalSeconds,
        useImperialUnits = false,
        metric = AnnouncementStateData.METRIC_PACE,
        languageTag = "en-US",
        distanceUnitTemplate = "{value} km",
        metricUnitTemplate = "{value} min/km",
        metricLabel = "Pace",
        messageTemplate =
            "Distance {distance}. Time {duration}. " +
                "Lap {lapMetric}. Overall {overallMetric}.",
        maxSpeedMetersPerSecond = 12.0,
    )

    /** A state whose last counted fix, settled by the filter, is at the given place and time. */
    private fun AnnouncementStateData.seededAt(
        latitude: Double,
        longitude: Double,
        elapsedSeconds: Int,
    ) = copy(
        lastLatitude = latitude,
        lastLongitude = longitude,
        lastElapsedSeconds = elapsedSeconds,
        filter = AnnouncementFilterState(
            inSegment = true,
            headSettled = true,
            lastKept = AnnouncementFix(latitude, longitude, elapsedSeconds * 1000L, elapsedSeconds),
        ),
    )

    @Test
    fun disabledStateNeverAnnouncesOrAccumulates() {
        val result = AnnouncementScheduler.onFix(
            state = baseState().copy(enabled = false, lastLatitude = 0.0, lastLongitude = 0.0),
            latitude = 0.01,
            longitude = 0.0,
            timeMillis = 100_000L,
            elapsedSeconds = 100,
            isNewSegment = false,
        )

        assertTrue(result.announcements.isEmpty())
        assertEquals(0.0, result.state.cumulativeDistanceMeters, 0.0)
    }

    @Test
    fun firstFixIsHeldUntilTheNextFixSettlesIt() {
        val first = AnnouncementScheduler.onFix(
            state = baseState(),
            latitude = 38.7169,
            longitude = -9.1399,
            timeMillis = 0L,
            elapsedSeconds = 0,
            isNewSegment = false,
        )
        assertTrue(first.announcements.isEmpty())
        assertNull(first.state.lastLatitude)
        assertEquals(0.0, first.state.cumulativeDistanceMeters, 0.0)

        val second = AnnouncementScheduler.onFix(
            state = first.state,
            latitude = 38.71693,
            longitude = -9.1399,
            timeMillis = 1_000L,
            elapsedSeconds = 1,
            isNewSegment = false,
        )

        assertEquals(38.71693, second.state.lastLatitude!!, 0.0)
        assertEquals(
            GeodesicDistance.meters(38.7169, -9.1399, 38.71693, -9.1399),
            second.state.cumulativeDistanceMeters,
            1e-9,
        )
    }

    @Test
    fun aFixTheFilterDropsNeverCountsAsDistance() {
        val seeded = baseState().seededAt(0.0, 0.0, 0)

        // ~111 m in one second: faster than a run's cap.
        val jump = AnnouncementScheduler.onFix(
            state = seeded,
            latitude = 0.0,
            longitude = 0.001,
            timeMillis = 1_000L,
            elapsedSeconds = 1,
            isNewSegment = false,
        )
        assertEquals(0.0, jump.state.cumulativeDistanceMeters, 0.0)
        assertEquals(1, jump.state.filter.drops)

        val back = AnnouncementScheduler.onFix(
            state = jump.state,
            latitude = 0.0,
            longitude = 0.00003,
            timeMillis = 2_000L,
            elapsedSeconds = 2,
            isNewSegment = false,
        )
        assertEquals(
            GeodesicDistance.meters(0.0, 0.0, 0.0, 0.00003),
            back.state.cumulativeDistanceMeters,
            1e-9,
        )
    }

    @Test
    fun aNewSegmentReseedsWithoutCountingTheGapAsDistance() {
        val seeded = baseState().seededAt(0.0, 0.0, 10).copy(cumulativeDistanceMeters = 500.0)

        val result = AnnouncementScheduler.onFix(
            state = seeded,
            // Far away, as if the recording paused here and resumed elsewhere.
            latitude = 10.0,
            longitude = 10.0,
            timeMillis = 400_000L,
            elapsedSeconds = 400,
            isNewSegment = true,
        )

        assertTrue(result.announcements.isEmpty())
        val next = AnnouncementScheduler.onFix(
            state = result.state,
            latitude = 10.00003,
            longitude = 10.0,
            timeMillis = 401_000L,
            elapsedSeconds = 401,
            isNewSegment = false,
        )

        // Distance accumulated before the break is preserved; the gap itself
        // adds nothing.
        assertEquals(
            500.0 + GeodesicDistance.meters(10.0, 10.0, 10.00003, 10.0),
            next.state.cumulativeDistanceMeters,
            1e-9,
        )
        assertEquals(10.00003, next.state.lastLatitude!!, 0.0)
    }

    @Test
    fun announcesOnceWhenCrossingADistanceThreshold() {
        // 0.009 degrees of longitude at the equator is ~1001m — just over 1km.
        val result = AnnouncementScheduler.onFix(
            state = baseState().seededAt(0.0, 0.0, 0),
            latitude = 0.0,
            longitude = 0.009,
            timeMillis = 300_000L,
            elapsedSeconds = 300,
            isNewSegment = false,
        )

        assertEquals(1, result.announcements.size)
        assertEquals(1, result.state.lastAnnouncedDistanceIndex)
        assertEquals(1000.0, result.state.lastAnnouncementDistanceMeters, 0.001)
        // 0.009 degrees of the equator is 1001.9 m, so 1 km falls at 299.4 s.
        assertEquals(299, result.state.lastAnnouncementElapsedSeconds)
        assertTrue(result.announcements.single().contains("1.0 km"))
    }

    @Test
    fun neverAnnouncesTheSameThresholdTwiceAcrossCalls() {
        var state = baseState()
        val first = AnnouncementScheduler.onFix(
            state = state,
            latitude = 0.0,
            longitude = 0.0,
            timeMillis = 0L,
            elapsedSeconds = 0,
            isNewSegment = false,
        )
        state = first.state

        val second = AnnouncementScheduler.onFix(
            state = state,
            latitude = 0.0,
            longitude = 0.009, // crosses the 1km threshold
            timeMillis = 300_000L,
            elapsedSeconds = 300,
            isNewSegment = false,
        )
        state = second.state
        assertEquals(1, second.announcements.size)

        // A further fix that does not cross a new threshold announces nothing,
        // even though cumulative distance is still past the first threshold.
        val third = AnnouncementScheduler.onFix(
            state = state,
            latitude = 0.0,
            longitude = 0.0091,
            timeMillis = 305_000L,
            elapsedSeconds = 305,
            isNewSegment = false,
        )

        assertTrue(third.announcements.isEmpty())
    }

    @Test
    fun timeBasedIntervalAnnouncesOnElapsedSecondsNotDistance() {
        val result = AnnouncementScheduler.onFix(
            state = baseState(
                intervalUnit = AnnouncementStateData.UNIT_TIME,
                timeIntervalSeconds = 300,
            ).seededAt(0.0, 0.0, 250),
            latitude = 0.0001,
            longitude = 0.0001,
            timeMillis = 320_000L,
            elapsedSeconds = 320,
            isNewSegment = false,
        )

        assertEquals(1, result.announcements.size)
        assertEquals(1, result.state.lastAnnouncedTimeIndex)
        // Distance-based bookkeeping is untouched by a time-based interval.
        assertEquals(0, result.state.lastAnnouncedDistanceIndex)
    }

    @Test
    fun timeBasedIntervalAdvancesWithoutALocationFix() {
        val state = baseState(
            intervalUnit = AnnouncementStateData.UNIT_TIME,
            timeIntervalSeconds = 300,
        ).copy(
            cumulativeDistanceMeters = 750.0,
            lastElapsedSeconds = 250,
        )

        val result = AnnouncementScheduler.onElapsedTime(
            state = state,
            elapsedSeconds = 300,
        )

        assertEquals(1, result.announcements.size)
        assertEquals(1, result.state.lastAnnouncedTimeIndex)
        assertEquals(300, result.state.lastElapsedSeconds)
        assertEquals(750.0, result.state.cumulativeDistanceMeters, 0.0)
        assertEquals(750.0, result.state.lastAnnouncementDistanceMeters, 0.0)
        assertEquals(300, result.state.lastAnnouncementElapsedSeconds)
        assertTrue(result.announcements.single().contains("5 minutes"))
    }

    @Test
    fun locationFixDoesNotRepeatATimerAnnouncement() {
        val state = baseState(
            intervalUnit = AnnouncementStateData.UNIT_TIME,
            timeIntervalSeconds = 300,
        ).seededAt(0.0, 0.0, 250).copy(cumulativeDistanceMeters = 750.0)
        val timerResult = AnnouncementScheduler.onElapsedTime(state, 300)

        val locationResult = AnnouncementScheduler.onFix(
            state = timerResult.state,
            latitude = 0.0,
            longitude = 0.0001,
            timeMillis = 320_000L,
            elapsedSeconds = 320,
            isNewSegment = false,
        )

        assertEquals(1, timerResult.announcements.size)
        assertTrue(locationResult.announcements.isEmpty())
        assertEquals(1, locationResult.state.lastAnnouncedTimeIndex)
    }

    @Test
    fun delayedTimerCatchesThresholdAfterElapsedStateAdvanced() {
        val state = baseState(
            intervalUnit = AnnouncementStateData.UNIT_TIME,
            timeIntervalSeconds = 300,
        ).copy(
            lastElapsedSeconds = 320,
            lastAnnouncedTimeIndex = 0,
        )

        val result = AnnouncementScheduler.onElapsedTime(
            state = state,
            elapsedSeconds = 320,
        )

        assertEquals(1, result.announcements.size)
        assertEquals(1, result.state.lastAnnouncedTimeIndex)
    }

    @Test
    fun distanceJumpAnnouncesOnlyTheLatestMilestone() {
        val result = AnnouncementScheduler.onFix(
            state = baseState().seededAt(0.0, 0.0, 0),
            latitude = 0.0,
            longitude = 0.03,
            timeMillis = 900_000L,
            elapsedSeconds = 900,
            isNewSegment = false,
        )

        assertEquals(1, result.announcements.size)
        assertEquals(3, result.state.lastAnnouncedDistanceIndex)
        assertEquals(3000.0, result.state.lastAnnouncementDistanceMeters, 0.001)
        // 0.03 degrees of the equator is 3339.6 m, so 3 km falls at 808.5 s.
        assertEquals(808, result.state.lastAnnouncementElapsedSeconds)
        assertTrue(result.announcements.single().contains("3.0 km"))
    }

    @Test
    fun elapsedJumpAnnouncesOnlyTheLatestMilestone() {
        val result = AnnouncementScheduler.onElapsedTime(
            state = baseState(
                intervalUnit = AnnouncementStateData.UNIT_TIME,
                timeIntervalSeconds = 300,
            ),
            elapsedSeconds = 1250,
        )

        assertEquals(1, result.announcements.size)
        assertEquals(4, result.state.lastAnnouncedTimeIndex)
        assertEquals(1200, result.state.lastAnnouncementElapsedSeconds)
        assertTrue(result.announcements.single().contains("20 minutes"))
        assertTrue(
            AnnouncementScheduler.onElapsedTime(result.state, 1260).announcements.isEmpty(),
        )
    }
}
