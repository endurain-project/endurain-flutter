import XCTest

@testable import Runner

/// Unit tests for `AnnouncementScheduler`: the sequencing that ties the
/// durable `AnnouncementStateData` to `AnnouncementThresholdCalculator` and
/// `AnnouncementSpeechBuilder` for GPS and elapsed-time callbacks. Mirrors
/// the Android `AnnouncementSchedulerTest` exactly, exercising the same
/// "durable, no duplicates, interpolated, filtered" contract on both platforms.
final class AnnouncementSchedulerTests: XCTestCase {

  private func baseState(
    intervalUnit: String = AnnouncementStateData.unitDistance,
    distanceIntervalMeters: Double = 1000,
    timeIntervalSeconds: Int = 300
  ) -> AnnouncementStateData {
    return AnnouncementStateData(
      enabled: true,
      duckOtherAudio: true,
      intervalUnit: intervalUnit,
      distanceIntervalMeters: distanceIntervalMeters,
      timeIntervalSeconds: timeIntervalSeconds,
      useImperialUnits: false,
      metric: AnnouncementStateData.metricPace,
      languageTag: "en-US",
      distanceUnitTemplate: "{value} km",
      metricUnitTemplate: "{value} min/km",
      metricLabel: "Pace",
      messageTemplate:
        "Distance {distance}. Time {duration}. Lap {lapMetric}. Overall {overallMetric}.",
      maxSpeedMetersPerSecond: 12
    )
  }

  /// A state whose last counted fix, settled by the filter, is at the given place and time.
  private func seeded(
    _ state: AnnouncementStateData,
    latitude: Double,
    longitude: Double,
    elapsedSeconds: Int
  ) -> AnnouncementStateData {
    var seeded = state
    seeded.lastLatitude = latitude
    seeded.lastLongitude = longitude
    seeded.lastElapsedSeconds = elapsedSeconds
    seeded.filter = AnnouncementFilterState(
      inSegment: true,
      headSettled: true,
      lastKept: AnnouncementFix(
        latitude: latitude,
        longitude: longitude,
        timeMillis: Int64(elapsedSeconds) * 1000,
        elapsedSeconds: elapsedSeconds))
    return seeded
  }

  func testDisabledStateNeverAnnouncesOrAccumulates() {
    let state = AnnouncementStateData(
      enabled: false,
      duckOtherAudio: true,
      intervalUnit: AnnouncementStateData.unitDistance,
      distanceIntervalMeters: 1000,
      timeIntervalSeconds: 300,
      useImperialUnits: false,
      metric: AnnouncementStateData.metricPace,
      languageTag: "en-US",
      distanceUnitTemplate: "{value} km",
      metricUnitTemplate: "{value} min/km",
      metricLabel: "Pace",
      messageTemplate:
        "Distance {distance}. Time {duration}. Lap {lapMetric}. Overall {overallMetric}.",
      lastLatitude: 0,
      lastLongitude: 0
    )

    let result = AnnouncementScheduler.onFix(
      state: state,
      latitude: 0.01,
      longitude: 0,
      timeMillis: 100_000,
      elapsedSeconds: 100,
      isNewSegment: false
    )

    XCTAssertTrue(result.announcements.isEmpty)
    XCTAssertEqual(result.state.cumulativeDistanceMeters, 0)
  }

  func testFirstFixIsHeldUntilTheNextFixSettlesIt() {
    let first = AnnouncementScheduler.onFix(
      state: baseState(),
      latitude: 38.7169,
      longitude: -9.1399,
      timeMillis: 0,
      elapsedSeconds: 0,
      isNewSegment: false
    )
    XCTAssertTrue(first.announcements.isEmpty)
    XCTAssertNil(first.state.lastLatitude)
    XCTAssertEqual(first.state.cumulativeDistanceMeters, 0)

    let second = AnnouncementScheduler.onFix(
      state: first.state,
      latitude: 38.71693,
      longitude: -9.1399,
      timeMillis: 1_000,
      elapsedSeconds: 1,
      isNewSegment: false
    )

    XCTAssertEqual(second.state.lastLatitude, 38.71693)
    XCTAssertEqual(
      second.state.cumulativeDistanceMeters,
      GeodesicDistance.meters(lat1: 38.7169, lon1: -9.1399, lat2: 38.71693, lon2: -9.1399),
      accuracy: 1e-9)
  }

  func testAFixTheFilterDropsNeverCountsAsDistance() {
    let state = seeded(baseState(), latitude: 0, longitude: 0, elapsedSeconds: 0)

    // ~111 m in one second: faster than a run's cap.
    let jump = AnnouncementScheduler.onFix(
      state: state,
      latitude: 0,
      longitude: 0.001,
      timeMillis: 1_000,
      elapsedSeconds: 1,
      isNewSegment: false
    )
    XCTAssertEqual(jump.state.cumulativeDistanceMeters, 0)
    XCTAssertEqual(jump.state.filter.drops, 1)

    let back = AnnouncementScheduler.onFix(
      state: jump.state,
      latitude: 0,
      longitude: 0.00003,
      timeMillis: 2_000,
      elapsedSeconds: 2,
      isNewSegment: false
    )
    XCTAssertEqual(
      back.state.cumulativeDistanceMeters,
      GeodesicDistance.meters(lat1: 0, lon1: 0, lat2: 0, lon2: 0.00003),
      accuracy: 1e-9)
  }

  func testANewSegmentReseedsWithoutCountingTheGapAsDistance() {
    var state = seeded(baseState(), latitude: 0, longitude: 0, elapsedSeconds: 10)
    state.cumulativeDistanceMeters = 500

    let result = AnnouncementScheduler.onFix(
      state: state,
      latitude: 10,
      longitude: 10,
      timeMillis: 400_000,
      elapsedSeconds: 400,
      isNewSegment: true
    )

    XCTAssertTrue(result.announcements.isEmpty)
    let next = AnnouncementScheduler.onFix(
      state: result.state,
      latitude: 10.00003,
      longitude: 10,
      timeMillis: 401_000,
      elapsedSeconds: 401,
      isNewSegment: false
    )

    // Distance accumulated before the break is preserved; the gap itself adds nothing.
    XCTAssertEqual(
      next.state.cumulativeDistanceMeters,
      500 + GeodesicDistance.meters(lat1: 10, lon1: 10, lat2: 10.00003, lon2: 10),
      accuracy: 1e-9)
    XCTAssertEqual(next.state.lastLatitude, 10.00003)
  }

  func testAnnouncesOnceWhenCrossingADistanceThreshold() {
    let state = seeded(baseState(), latitude: 0, longitude: 0, elapsedSeconds: 0)

    let result = AnnouncementScheduler.onFix(
      state: state,
      latitude: 0,
      longitude: 0.009,
      timeMillis: 300_000,
      elapsedSeconds: 300,
      isNewSegment: false
    )

    XCTAssertEqual(result.announcements.count, 1)
    XCTAssertEqual(result.state.lastAnnouncedDistanceIndex, 1)
    XCTAssertEqual(result.state.lastAnnouncementDistanceMeters, 1000, accuracy: 0.001)
    // 0.009 degrees of the equator is 1001.9 m, so 1 km falls at 299.4 s.
    XCTAssertEqual(result.state.lastAnnouncementElapsedSeconds, 299)
    XCTAssertTrue(result.announcements[0].contains("1.0 km"))
  }

  func testNeverAnnouncesTheSameThresholdTwiceAcrossCalls() {
    let first = AnnouncementScheduler.onFix(
      state: baseState(),
      latitude: 0,
      longitude: 0,
      timeMillis: 0,
      elapsedSeconds: 0,
      isNewSegment: false
    )

    let second = AnnouncementScheduler.onFix(
      state: first.state,
      latitude: 0,
      longitude: 0.009,
      timeMillis: 300_000,
      elapsedSeconds: 300,
      isNewSegment: false
    )
    XCTAssertEqual(second.announcements.count, 1)

    let third = AnnouncementScheduler.onFix(
      state: second.state,
      latitude: 0,
      longitude: 0.0091,
      timeMillis: 305_000,
      elapsedSeconds: 305,
      isNewSegment: false
    )

    XCTAssertTrue(third.announcements.isEmpty)
  }

  func testTimeBasedIntervalAnnouncesOnElapsedSecondsNotDistance() {
    let state = seeded(
      baseState(intervalUnit: AnnouncementStateData.unitTime, timeIntervalSeconds: 300),
      latitude: 0, longitude: 0, elapsedSeconds: 250)

    let result = AnnouncementScheduler.onFix(
      state: state,
      latitude: 0.0001,
      longitude: 0.0001,
      timeMillis: 320_000,
      elapsedSeconds: 320,
      isNewSegment: false
    )

    XCTAssertEqual(result.announcements.count, 1)
    XCTAssertEqual(result.state.lastAnnouncedTimeIndex, 1)
    XCTAssertEqual(result.state.lastAnnouncedDistanceIndex, 0)
  }

  func testTimeBasedIntervalAdvancesWithoutALocationFix() {
    var state = baseState(
      intervalUnit: AnnouncementStateData.unitTime,
      timeIntervalSeconds: 300
    )
    state.cumulativeDistanceMeters = 750
    state.lastElapsedSeconds = 250

    let result = AnnouncementScheduler.onElapsedTime(
      state: state,
      elapsedSeconds: 300
    )

    XCTAssertEqual(result.announcements.count, 1)
    XCTAssertEqual(result.state.lastAnnouncedTimeIndex, 1)
    XCTAssertEqual(result.state.lastElapsedSeconds, 300)
    XCTAssertEqual(result.state.cumulativeDistanceMeters, 750)
    XCTAssertEqual(result.state.lastAnnouncementDistanceMeters, 750)
    XCTAssertEqual(result.state.lastAnnouncementElapsedSeconds, 300)
    XCTAssertTrue(result.announcements[0].contains("5 minutes"))
  }

  func testLocationFixDoesNotRepeatATimerAnnouncement() {
    var state = seeded(
      baseState(intervalUnit: AnnouncementStateData.unitTime, timeIntervalSeconds: 300),
      latitude: 0, longitude: 0, elapsedSeconds: 250)
    state.cumulativeDistanceMeters = 750
    let timerResult = AnnouncementScheduler.onElapsedTime(
      state: state,
      elapsedSeconds: 300
    )

    let locationResult = AnnouncementScheduler.onFix(
      state: timerResult.state,
      latitude: 0,
      longitude: 0.0001,
      timeMillis: 320_000,
      elapsedSeconds: 320,
      isNewSegment: false
    )

    XCTAssertEqual(timerResult.announcements.count, 1)
    XCTAssertTrue(locationResult.announcements.isEmpty)
    XCTAssertEqual(locationResult.state.lastAnnouncedTimeIndex, 1)
  }

  func testDelayedTimerCatchesThresholdAfterElapsedStateAdvanced() {
    var state = baseState(
      intervalUnit: AnnouncementStateData.unitTime,
      timeIntervalSeconds: 300
    )
    state.lastElapsedSeconds = 320
    state.lastAnnouncedTimeIndex = 0

    let result = AnnouncementScheduler.onElapsedTime(
      state: state,
      elapsedSeconds: 320
    )

    XCTAssertEqual(result.announcements.count, 1)
    XCTAssertEqual(result.state.lastAnnouncedTimeIndex, 1)
  }

  func testDistanceJumpAnnouncesOnlyTheLatestMilestone() {
    let state = seeded(baseState(), latitude: 0, longitude: 0, elapsedSeconds: 0)

    let result = AnnouncementScheduler.onFix(
      state: state,
      latitude: 0,
      longitude: 0.03,
      timeMillis: 900_000,
      elapsedSeconds: 900,
      isNewSegment: false
    )

    XCTAssertEqual(result.announcements.count, 1)
    XCTAssertEqual(result.state.lastAnnouncedDistanceIndex, 3)
    XCTAssertEqual(result.state.lastAnnouncementDistanceMeters, 3000, accuracy: 0.001)
    // 0.03 degrees of the equator is 3339.6 m, so 3 km falls at 808.5 s.
    XCTAssertEqual(result.state.lastAnnouncementElapsedSeconds, 808)
    XCTAssertTrue(result.announcements[0].contains("3.0 km"))
  }

  func testElapsedJumpAnnouncesOnlyTheLatestMilestone() {
    let result = AnnouncementScheduler.onElapsedTime(
      state: baseState(
        intervalUnit: AnnouncementStateData.unitTime,
        timeIntervalSeconds: 300
      ),
      elapsedSeconds: 1250
    )

    XCTAssertEqual(result.announcements.count, 1)
    XCTAssertEqual(result.state.lastAnnouncedTimeIndex, 4)
    XCTAssertEqual(result.state.lastAnnouncementElapsedSeconds, 1200)
    XCTAssertTrue(result.announcements[0].contains("20 minutes"))
    XCTAssertTrue(
      AnnouncementScheduler.onElapsedTime(
        state: result.state,
        elapsedSeconds: 1260
      ).announcements.isEmpty
    )
  }
}
