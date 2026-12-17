import XCTest

@testable import Runner

/// Runs test/fixtures/geodesic_distance_vectors.json and
/// test/fixtures/track_outlier_filter_vectors.json, which the Dart track and
/// the Kotlin announcer also run, so the announcer counts the distance the
/// screen shows.
final class AnnouncementDistanceFilterTests: XCTestCase {

  private func load(_ name: String) throws -> [String: Any] {
    let url = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent()  // RunnerTests
      .deletingLastPathComponent()  // ios
      .deletingLastPathComponent()  // repo root
      .appendingPathComponent("test/fixtures/\(name)")
    return try XCTUnwrap(
      JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
  }

  private func double(_ value: Any?) -> Double {
    return (value as? NSNumber)?.doubleValue ?? .nan
  }

  func testGeodesicDistanceVectors() throws {
    let json = try load("geodesic_distance_vectors.json")
    let tolerance = double(json["toleranceMeters"])
    let cases = try XCTUnwrap(json["cases"] as? [[String: Any]])
    XCTAssertFalse(cases.isEmpty)
    for spec in cases {
      let from = try XCTUnwrap(spec["from"] as? [String: Any])
      let to = try XCTUnwrap(spec["to"] as? [String: Any])
      let actual = GeodesicDistance.meters(
        lat1: double(from["latitude"]), lon1: double(from["longitude"]),
        lat2: double(to["latitude"]), lon2: double(to["longitude"]))
      XCTAssertEqual(
        actual, double(spec["meters"]), accuracy: tolerance, spec["name"] as? String ?? "?")
    }
  }

  func testTrackOutlierFilterVectors() throws {
    let json = try load("track_outlier_filter_vectors.json")
    let tolerance = double(json["toleranceMeters"])
    let cases = try XCTUnwrap(json["cases"] as? [[String: Any]])
    XCTAssertFalse(cases.isEmpty)
    for spec in cases {
      let name = spec["name"] as? String ?? "?"
      let cap = double(spec["maxSpeedMetersPerSecond"])
      let segments = try XCTUnwrap(spec["segments"] as? [[[String: Any]]], name)
      var refs: [(AnnouncementFix, [Int])] = []
      var output: [[AnnouncementFix]] = []
      var state = AnnouncementFilterState()
      for (s, segment) in segments.enumerated() {
        var events = AnnouncementDistanceFilter.startSegment(state, maxSpeed: cap).events
        state = AnnouncementFilterState(inSegment: true)
        for (i, raw) in segment.enumerated() {
          // Round-trip the state through JSON, as a restarted recorder would.
          let data = try JSONSerialization.data(withJSONObject: state.toMap())
          state = AnnouncementFilterState.fromMap(
            try JSONSerialization.jsonObject(with: data) as? [String: Any])
          let fix = AnnouncementFix(
            latitude: double(raw["latitude"]),
            longitude: double(raw["longitude"]),
            timeMillis: try XCTUnwrap((raw["timeMillis"] as? NSNumber)?.int64Value, name),
            elapsedSeconds: i)
          refs.append((fix, [s, i]))
          let added = AnnouncementDistanceFilter.addFix(state, fix, maxSpeed: cap)
          events += added.events
          state = added.state
        }
        for event in events {
          switch event {
          case .startSegment: output.append([])
          case .keep(let fix): output[output.count - 1].append(fix)
          }
        }
      }

      let actualRefs = output.map { segment in
        segment.map { fix in refs.first { $0.0 == fix }?.1 ?? [] }
      }
      XCTAssertEqual(actualRefs, spec["kept"] as? [[[Int]]], name)
      var distance = 0.0
      for segment in output where segment.count > 1 {
        for index in 1..<segment.count {
          distance += GeodesicDistance.meters(
            lat1: segment[index - 1].latitude, lon1: segment[index - 1].longitude,
            lat2: segment[index].latitude, lon2: segment[index].longitude)
        }
      }
      XCTAssertEqual(distance, double(spec["keptDistanceMeters"]), accuracy: tolerance, name)
    }
  }

  func testAnnouncementStateRoundTripsTheCapAndTheFilter() throws {
    let filter = AnnouncementFilterState(
      inSegment: true,
      head: [AnnouncementFix(latitude: 38.7, longitude: -9.1, timeMillis: 1_767_225_601_000, elapsedSeconds: 1)],
      headSettled: false,
      lastKept: AnnouncementFix(latitude: 38.69, longitude: -9.1, timeMillis: 1_767_225_600_000, elapsedSeconds: 0),
      drops: 2)
    let state = AnnouncementStateData(
      enabled: true, duckOtherAudio: true, intervalUnit: "distance", distanceIntervalMeters: 1000,
      timeIntervalSeconds: 300, useImperialUnits: false, metric: "pace", languageTag: "en-US",
      distanceUnitTemplate: "{value} km", metricUnitTemplate: "{value} min/km", metricLabel: "Pace",
      messageTemplate: "{distance}", maxSpeedMetersPerSecond: 35, filter: filter)
    let json = try XCTUnwrap(state.toJsonString())
    let decoded = try XCTUnwrap(
      JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])

    XCTAssertEqual(AnnouncementStateData.fromJson(decoded), state)
  }

  func testStateSavedBeforeTheFilterCapsNothingAndStartsTheFilterAfresh() throws {
    let state = AnnouncementStateData.fromJson(["languageTag": "en-US"])

    XCTAssertEqual(state?.maxSpeedMetersPerSecond, AnnouncementStateData.noSpeedCap)
    XCTAssertEqual(state?.filter, AnnouncementFilterState())
  }

  func testStartArgumentsCarryTheCap() {
    let state = AnnouncementStateData.fromStartArguments([
      "languageTag": "en-US", "maxSpeedMetersPerSecond": 12,
    ])

    XCTAssertEqual(state?.maxSpeedMetersPerSecond, 12)
  }
}
