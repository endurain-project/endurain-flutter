package com.endurain.endurain.wear

import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchSplitAlert
import com.endurain.endurain.watchlink.WatchSplitInterval
import com.endurain.endurain.watchlink.WatchSplitTracker
import com.endurain.endurain.watchlink.WatchSplitUnit
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.fail
import org.junit.Test

/** Runs test/fixtures/watch_split_vectors.json, which the Dart and Apple Watch tests run too. */
class WatchSplitsTest {
    private val fixture = SharedFixtures.load("watch_split_vectors.json")
    private val toleranceMeters = fixture.getDouble("toleranceMeters")
    private val toleranceSeconds = fixture.getDouble("toleranceSeconds")

    @Test
    fun theIntervalOfAnActivityTypeFollowsThePhonesSettings() {
        for (case in fixture.objects("intervalCases")) {
            val name = case.getString("name")
            val type = WatchActivityType.fromApiValue(case.getString("activityType"))!!
            val interval =
                WatchSplitInterval.resolve(
                    payload = case.optionalString("payload"),
                    type = type,
                    imperial = case.optionalString("measurementSystem") == "imperial",
                )
            val expect = case.getJSONObject("expect")
            assertEquals(name, expect.getString("unit"), interval.unit.apiValue)
            assertEquals(name, expect.getDouble("distanceMeters"), interval.distanceMeters, toleranceMeters)
            assertEquals(name, expect.getInt("timeSeconds"), interval.timeSeconds)
        }
    }

    @Test
    fun theTrackerAlertsEachSplitOnceWithItsValue() {
        for (case in fixture.objects("trackerCases")) {
            val name = case.getString("name")
            val interval = WatchSplitInterval.fromJson(case.getJSONObject("interval"))
            var tracker =
                if (case.has("initial")) {
                    WatchSplitTracker.fromJson(case.getJSONObject("initial").put("interval", interval.toJson()))
                } else {
                    WatchSplitTracker(interval)
                }
            for (update in case.objects("updates")) {
                val result = tracker.update(update.getDouble("distanceMeters"), update.getDouble("movingSeconds"))
                tracker = result.tracker
                assertAlert(name, update.optJSONObject("expectAlert"), result.alert)
            }
            val expect = case.getJSONObject("expectState")
            assertEquals(name, expect.getInt("splitIndex"), tracker.splitIndex)
            assertEquals(name, expect.getDouble("boundaryDistanceMeters"), tracker.boundaryDistanceMeters, toleranceMeters)
            assertEquals(name, expect.getDouble("boundarySeconds"), tracker.boundarySeconds, toleranceSeconds)
            assertEquals(name, expect.getDouble("lastDistanceMeters"), tracker.lastDistanceMeters, toleranceMeters)
            assertEquals(name, expect.getDouble("lastSeconds"), tracker.lastSeconds, toleranceSeconds)
        }
    }

    @Test
    fun theTrackerRoundTripsThroughJson() {
        val tracker =
            WatchSplitTracker(
                WatchSplitInterval(WatchSplitUnit.TIME, 1000.0, 600),
                splitIndex = 2,
                boundaryDistanceMeters = 1677.4,
                boundarySeconds = 1200.0,
                lastDistanceMeters = 1700.0,
                lastSeconds = 1210.5,
            )

        assertEquals(tracker, WatchSplitTracker.fromJson(JSONObject(tracker.toJson().toString())))
    }

    private fun assertAlert(
        name: String,
        expect: JSONObject?,
        alert: WatchSplitAlert?,
    ) {
        if (expect == null) {
            assertNull(name, alert)
            return
        }
        when (alert) {
            null -> fail("$name: expected the alert $expect")
            is WatchSplitAlert.Distance -> {
                assertEquals(name, expect.getInt("splitIndex"), alert.splitIndex)
                assertEquals(name, expect.getDouble("splitSeconds"), alert.splitSeconds, toleranceSeconds)
            }
            is WatchSplitAlert.Time -> {
                assertEquals(name, expect.getInt("splitIndex"), alert.splitIndex)
                assertEquals(name, expect.getDouble("splitMeters"), alert.splitMeters, toleranceMeters)
            }
        }
    }
}
