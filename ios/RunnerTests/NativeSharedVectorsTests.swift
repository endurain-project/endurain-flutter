@preconcurrency import Flutter
import HealthKit
import XCTest

@testable import Runner

/// Runs the cross-platform vectors in test/fixtures (geo_distance,
/// announcement_*, session_timing, active_points_log, location_fix, and the
/// recorder channel and Health save contracts). The Kotlin tests run the same files, so the
/// duplicated native logic cannot drift. Located relative to this source file
/// so the fixtures need no Xcode resource wiring.
final class NativeSharedVectorsTests: XCTestCase {

  private func load(_ name: String) throws -> [String: Any] {
    let url = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent()  // RunnerTests
      .deletingLastPathComponent()  // ios
      .deletingLastPathComponent()  // repo root
      .appendingPathComponent("test/fixtures/\(name)")
    return try XCTUnwrap(
      JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
  }

  private func array(_ json: [String: Any], _ key: String) throws -> [[String: Any]] {
    let items = try XCTUnwrap(json[key] as? [[String: Any]])
    XCTAssertFalse(items.isEmpty)
    return items
  }

  private func double(_ value: Any?) -> Double {
    return (value as? NSNumber)?.doubleValue ?? .nan
  }

  private func int(_ value: Any?) -> Int {
    return (value as? NSNumber)?.intValue ?? Int.min
  }

  /// JSON null decodes to NSNull; treat it as absent.
  private func optionalString(_ value: Any?) -> String? {
    return value as? String
  }

  private func optionalDouble(_ value: Any?) -> Double? {
    return (value as? NSNumber)?.doubleValue
  }

  private func state(config: [String: Any], initial: [String: Any]?) -> AnnouncementStateData {
    let base = AnnouncementStateData(
      enabled: config["enabled"] as? Bool ?? false,
      duckOtherAudio: true,
      intervalUnit: config["intervalUnit"] as? String ?? "",
      distanceIntervalMeters: double(config["distanceIntervalMeters"]),
      timeIntervalSeconds: int(config["timeIntervalSeconds"]),
      useImperialUnits: config["useImperialUnits"] as? Bool ?? false,
      metric: config["metric"] as? String ?? "",
      languageTag: config["languageTag"] as? String ?? "",
      distanceUnitTemplate: config["distanceUnitTemplate"] as? String ?? "",
      metricUnitTemplate: config["metricUnitTemplate"] as? String ?? "",
      metricLabel: config["metricLabel"] as? String ?? "",
      messageTemplate: config["messageTemplate"] as? String ?? "",
      noPaceMessage: config["noPaceMessage"] as? String ?? "",
      maxSpeedMetersPerSecond: optionalDouble(config["maxSpeedMetersPerSecond"])
        ?? AnnouncementStateData.noSpeedCap)
    guard let initial else {
      return base
    }
    return AnnouncementStateData(
      enabled: base.enabled,
      duckOtherAudio: base.duckOtherAudio,
      intervalUnit: base.intervalUnit,
      distanceIntervalMeters: base.distanceIntervalMeters,
      timeIntervalSeconds: base.timeIntervalSeconds,
      useImperialUnits: base.useImperialUnits,
      metric: base.metric,
      languageTag: base.languageTag,
      distanceUnitTemplate: base.distanceUnitTemplate,
      metricUnitTemplate: base.metricUnitTemplate,
      metricLabel: base.metricLabel,
      messageTemplate: base.messageTemplate,
      maxSpeedMetersPerSecond: base.maxSpeedMetersPerSecond,
      cumulativeDistanceMeters: optionalDouble(initial["cumulativeDistanceMeters"]) ?? 0,
      lastAnnouncedDistanceIndex: optionalDouble(initial["lastAnnouncedDistanceIndex"]).map(Int.init) ?? 0,
      lastAnnouncedTimeIndex: optionalDouble(initial["lastAnnouncedTimeIndex"]).map(Int.init) ?? 0,
      lastLatitude: optionalDouble(initial["lastLatitude"]),
      lastLongitude: optionalDouble(initial["lastLongitude"]),
      lastElapsedSeconds: optionalDouble(initial["lastElapsedSeconds"]).map(Int.init) ?? 0,
      lastAnnouncementDistanceMeters: optionalDouble(initial["lastAnnouncementDistanceMeters"]) ?? 0,
      lastAnnouncementElapsedSeconds:
        optionalDouble(initial["lastAnnouncementElapsedSeconds"]).map(Int.init) ?? 0,
      filter: AnnouncementFilterState.fromMap(initial["filter"] as? [String: Any]))
  }

  func testGeoDistanceVectors() throws {
    let json = try load("geo_distance_vectors.json")
    let tolerance = double(json["toleranceMeters"])
    for spec in try array(json, "cases") {
      let actual = MovementAutoPauseDetector.haversineMeters(
        double(spec["lat1"]), double(spec["lon1"]), double(spec["lat2"]), double(spec["lon2"]))
      XCTAssertEqual(
        actual, double(spec["meters"]), accuracy: tolerance, spec["name"] as? String ?? "?")
    }
  }

  func testThresholdCalculatorVectors() throws {
    let json = try load("announcement_threshold_vectors.json")
    for spec in try array(json, "cases") {
      let name = spec["name"] as? String ?? "?"
      let actual = AnnouncementThresholdCalculator.latestCrossing(
        intervalValue: double(spec["intervalValue"]),
        previousCumulative: double(spec["previousCumulative"]),
        newCumulative: double(spec["newCumulative"]),
        lastAnnouncedIndex: int(spec["lastAnnouncedIndex"]))
      guard let expect = spec["expect"] as? [String: Any] else {
        XCTAssertNil(actual, name)
        continue
      }
      let crossing = try XCTUnwrap(actual, name)
      XCTAssertEqual(crossing.thresholdIndex, int(expect["thresholdIndex"]), name)
      XCTAssertEqual(crossing.thresholdValue, double(expect["thresholdValue"]), accuracy: 1e-9, name)
      XCTAssertEqual(
        crossing.interpolationFraction, double(expect["interpolationFraction"]), accuracy: 1e-9,
        name)
    }
  }

  func testSpeechBuilderVectors() throws {
    let json = try load("announcement_speech_vectors.json")
    for spec in try array(json, "cases") {
      let name = spec["name"] as? String ?? "?"
      let config = try XCTUnwrap(spec["config"] as? [String: Any], name)
      let base = state(config: config, initial: nil)
      let actual: String
      if spec["preview"] as? Bool ?? false {
        actual = AnnouncementSpeechBuilder.buildPreview(state: base)
      } else {
        let withLap = base.copyWith(
          lastAnnouncementDistanceMeters: double(spec["lastAnnouncementDistanceMeters"]),
          lastAnnouncementElapsedSeconds: int(spec["lastAnnouncementElapsedSeconds"]))
        actual = AnnouncementSpeechBuilder.build(
          state: withLap,
          distanceMeters: double(spec["distanceMeters"]),
          elapsedSeconds: int(spec["elapsedSeconds"]))
      }
      XCTAssertEqual(actual, spec["expect"] as? String, name)
    }
  }

  func testSchedulerVectors() throws {
    let json = try load("announcement_scheduler_vectors.json")
    for spec in try array(json, "cases") {
      let name = spec["name"] as? String ?? "?"
      let config = try XCTUnwrap(spec["config"] as? [String: Any], name)
      var current = state(config: config, initial: spec["initial"] as? [String: Any])
      let steps = try XCTUnwrap(spec["steps"] as? [[String: Any]], name)
      for (index, step) in steps.enumerated() {
        let label = "\(name): step \(index)"
        let result: AnnouncementScheduler.Result
        if step["type"] as? String == "fix" {
          result = AnnouncementScheduler.onFix(
            state: current,
            latitude: double(step["latitude"]),
            longitude: double(step["longitude"]),
            timeMillis: try XCTUnwrap((step["timeMillis"] as? NSNumber)?.int64Value, label),
            elapsedSeconds: int(step["elapsedSeconds"]),
            isNewSegment: step["isNewSegment"] as? Bool ?? false)
        } else {
          result = AnnouncementScheduler.onElapsedTime(
            state: current, elapsedSeconds: int(step["elapsedSeconds"]))
        }
        current = result.state
        XCTAssertEqual(
          result.announcements, step["expectAnnouncements"] as? [String] ?? [], label)
        let expected = try XCTUnwrap(step["expectState"] as? [String: Any], label)
        XCTAssertEqual(
          current.cumulativeDistanceMeters, double(expected["cumulativeDistanceMeters"]),
          accuracy: 1e-6, label)
        XCTAssertEqual(
          current.lastAnnouncedDistanceIndex, int(expected["lastAnnouncedDistanceIndex"]), label)
        XCTAssertEqual(
          current.lastAnnouncedTimeIndex, int(expected["lastAnnouncedTimeIndex"]), label)
        XCTAssertEqual(current.lastElapsedSeconds, int(expected["lastElapsedSeconds"]), label)
        XCTAssertEqual(
          current.lastAnnouncementDistanceMeters,
          double(expected["lastAnnouncementDistanceMeters"]), accuracy: 1e-6, label)
        XCTAssertEqual(
          current.lastAnnouncementElapsedSeconds,
          int(expected["lastAnnouncementElapsedSeconds"]), label)
      }
    }
  }

  private func session(_ spec: [String: Any]) -> ActiveActivitySessionData {
    return ActiveActivitySessionData(
      localSessionId: "vector",
      activityType: "run",
      status: spec["status"] as? String ?? "",
      startedAt: spec["startedAt"] as? String ?? "",
      resumedAt: optionalString(spec["resumedAt"]),
      pausedAt: optionalString(spec["pausedAt"]),
      endedAt: optionalString(spec["endedAt"]),
      elapsedDurationSeconds: int(spec["elapsedDurationSeconds"]),
      pauses: RecordingPauseData.list(from: spec["pauses"]))
  }

  func testSessionTimingElapsedVectors() throws {
    let json = try load("session_timing_vectors.json")
    for spec in try array(json, "elapsedCases") {
      let name = spec["name"] as? String ?? "?"
      let input = try XCTUnwrap(spec["session"] as? [String: Any], name)
      let actual = SessionTiming.elapsedSeconds(
        session(input), referenceMillis: Int64(int(spec["referenceMillis"])))
      XCTAssertEqual(actual, int(spec["elapsedSeconds"]), name)
    }
  }

  func testSessionTimingInterruptionVectors() throws {
    let json = try load("session_timing_vectors.json")
    for spec in try array(json, "interruptionCases") {
      let name = spec["name"] as? String ?? "?"
      let input = try XCTUnwrap(spec["session"] as? [String: Any], name)
      let lastPoint = (spec["lastPointMillis"] as? NSNumber).map { Int64(truncating: $0) }
      let actual = SessionTiming.afterInterruption(
        session(input),
        lastPointMillis: lastPoint,
        nowMillis: Int64(int(spec["nowMillis"])))
      let expect = try XCTUnwrap(spec["expect"] as? [String: Any], name)
      XCTAssertEqual(actual.status, expect["status"] as? String, name)
      XCTAssertEqual(actual.resumedAt, optionalString(expect["resumedAt"]), name)
      XCTAssertEqual(actual.pausedAt, optionalString(expect["pausedAt"]), name)
      XCTAssertEqual(actual.endedAt, optionalString(expect["endedAt"]), name)
      XCTAssertEqual(
        actual.elapsedDurationSeconds, int(expect["elapsedDurationSeconds"]), name)
      XCTAssertEqual(actual.pauses, RecordingPauseData.list(from: expect["pauses"]), name)
    }
  }

  func testSessionTimingPauseVectors() throws {
    let json = try load("session_timing_vectors.json")
    for spec in try array(json, "pauseCases") {
      let name = spec["name"] as? String ?? "?"
      let paused = session(try XCTUnwrap(spec["session"] as? [String: Any], name))
      let nowMillis = Int64(int(spec["nowMillis"]))
      XCTAssertEqual(
        SessionTiming.pauseStart(paused, nowMillis: nowMillis), spec["pauseStart"] as? String, name)
      XCTAssertEqual(
        SessionTiming.pausesEnded(paused, atMillis: nowMillis),
        RecordingPauseData.list(from: spec["pausesEnded"]), name)
    }
  }

  func testSessionTimingCounterVectors() throws {
    let json = try load("session_timing_vectors.json")
    for spec in try array(json, "counterCases") {
      let name = spec["name"] as? String ?? "?"
      let input = try XCTUnwrap(spec["session"] as? [String: Any], name)
      let actual = SessionTiming.counterStartMillis(
        session(input), nowMillis: Int64(int(spec["nowMillis"])))
      let expected = (spec["counterStartMillis"] as? NSNumber).map { Int64(truncating: $0) }
      XCTAssertEqual(actual, expected, name)
    }
  }

  func testActivePointsLogPagedReadVectors() throws {
    let json = try load("active_points_log_vectors.json")
    let lines = try XCTUnwrap(json["lines"] as? [String])
    let reads = try array(json, "reads")
    for warm in [false, true] {
      let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
      try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
      defer { try? FileManager.default.removeItem(at: directory) }
      let file = directory.appendingPathComponent("points.jsonl")
      try Data((lines.joined(separator: "\n") + "\n").utf8).write(to: file)
      let log = ActivePointsLog(file: file)
      if warm {
        // Builds the checkpoint index, so reads seek instead of scanning.
        XCTAssertEqual(log.count(), int(json["count"]))
      }
      for read in reads {
        let expected = try XCTUnwrap(read["segments"] as? [NSNumber]).map(\.intValue)
        let actual = try log.read(
          sinceOffset: int(read["sinceOffset"]), limit: int(read["limit"])
        ).map(\.segmentIndex)
        XCTAssertEqual(actual, expected, "warm=\(warm) read=\(read)")
      }
    }
  }

  private func temporaryLogFile() throws -> URL {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    return directory.appendingPathComponent("points.jsonl")
  }

  func testActivePointsLogAppendAfterAPartialLineKeepsTheFirstNewPoint() throws {
    let vector = try XCTUnwrap(
      try load("active_points_log_vectors.json")["partialLineAppend"] as? [String: Any])
    let lines = try XCTUnwrap(vector["lines"] as? [String])
    let partialLine = try XCTUnwrap(vector["partialLine"] as? String)
    let append = try XCTUnwrap(vector["append"] as? [String]).compactMap {
      RecordedActivityPointData.tryParseLine($0)
    }
    let expected = try XCTUnwrap(vector["segments"] as? [NSNumber]).map(\.intValue)
    for warm in [false, true] {
      let file = try temporaryLogFile()
      try Data((lines.map { $0 + "\n" }.joined() + partialLine).utf8).write(to: file)
      let log = ActivePointsLog(file: file)
      if warm {
        // Builds the index, so the append starts from a cached state.
        _ = log.count()
      }

      try log.append(append)

      XCTAssertEqual(log.count(), int(vector["count"]), "warm=\(warm)")
      XCTAssertEqual(try log.read().map(\.segmentIndex), expected, "warm=\(warm)")
      XCTAssertEqual(
        try ActivePointsLog(file: file).read().map(\.segmentIndex), expected, "warm=\(warm)")
      XCTAssertEqual(log.last()?.segmentIndex, expected.last, "warm=\(warm)")
    }
  }

  func testActivePointsLogOrphanedSessionVectors() throws {
    for spec in try array(try load("active_points_log_vectors.json"), "orphanedSessions") {
      let name = spec["name"] as? String ?? ""
      let lines = try XCTUnwrap(spec["lines"] as? [String])
      let file = try temporaryLogFile()
      try Data(lines.map { $0 + "\n" }.joined().utf8).write(to: file)

      let session = ActivePointsLog(file: file).orphanedSession()

      guard let expect = spec["expect"] as? [String: Any] else {
        XCTAssertNil(session, name)
        continue
      }
      let modified = try XCTUnwrap(
        try FileManager.default.attributesOfItem(atPath: file.path)[.modificationDate] as? Date)
      let actual = try XCTUnwrap(session, name)
      XCTAssertEqual(
        actual.localSessionId, "recovered_\(Int64(modified.timeIntervalSince1970 * 1000))", name)
      XCTAssertEqual(actual.status, ActiveActivitySessionData.statusFailed, name)
      XCTAssertEqual(actual.startedAt, optionalString(expect["startedAt"]), name)
      XCTAssertEqual(actual.endedAt, optionalString(expect["endedAt"]), name)
      XCTAssertEqual(
        actual.elapsedDurationSeconds, int(expect["elapsedDurationSeconds"]), name)
      XCTAssertEqual(actual.currentSegmentIndex, int(expect["currentSegmentIndex"]), name)
    }
  }

  func testActivePointsLogExtendsItsIndexOnAppend() throws {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    let log = ActivePointsLog(file: directory.appendingPathComponent("points.jsonl"))
    func point(_ index: Int) -> RecordedActivityPointData {
      RecordedActivityPointData(
        timestamp: "2026-01-01T00:00:\(String(format: "%02d", index % 60)).000Z",
        latitude: 41, longitude: -8, segmentIndex: index
      )
    }

    try log.append((0..<100).map(point))
    try log.append((100..<150).map(point))

    XCTAssertEqual(log.count(), 150)
    XCTAssertEqual(log.first()?.segmentIndex, 0)
    XCTAssertEqual(log.last()?.segmentIndex, 149)
    XCTAssertEqual(try log.read(sinceOffset: 126, limit: 3).map(\.segmentIndex), [126, 127, 128])
  }

  func testLocationFixVectors() throws {
    let json = try load("location_fix_vectors.json")
    XCTAssertEqual(LocationFixPolicy.maxAccuracyMeters, double(json["maxAccuracyMeters"]))
    XCTAssertEqual(
      LocationFixPolicy.maxSpeedMetersPerSecond, double(json["maxSpeedMetersPerSecond"]))
    XCTAssertEqual(LocationFixPolicy.maxTimeGapMillis, Int64(int(json["maxTimeGapMillis"])))
    for sequence in try array(json, "sequences") {
      var segmenter = TrackSegmenter()
      segmenter.lastPointEpochMillis = (sequence["lastPointMillis"] as? NSNumber)?.int64Value
      var segment = int(sequence["currentSegmentIndex"])
      for (index, fix) in try array(sequence, "fixes").enumerated() {
        let name = "\(sequence["name"] as? String ?? "") fix \(index)"
        if fix["resumeBefore"] as? Bool == true {
          segmenter.resumedFromPause = true
        }
        let millis = Int64(int(fix["timeMillis"]))
        // What CoreLocationActivityRecorder checks before storing a fix; an
        // unknown speed is -1 in Core Location.
        let accepted = LocationFixPolicy.hasUsableAccuracy(double(fix["accuracyMeters"]))
          && !segmenter.isImplausible(
            millis: millis, speed: optionalDouble(fix["speedMetersPerSecond"]) ?? -1)
        guard let expect = fix["expect"] as? [String: Any] else {
          XCTAssertFalse(accepted, name)
          continue
        }
        XCTAssertTrue(accepted, name)
        let (actualSegment, isNew) = segmenter.segment(
          forPointAt: millis, currentSegmentIndex: segment)
        XCTAssertEqual(actualSegment, int(expect["segmentIndex"]), name)
        XCTAssertEqual(isNew, expect["isNewSegment"] as? Bool, name)
        segment = actualSegment
      }
    }
  }

  /// The shared and iOS-only entries of `key` in recorder_channel_contract.json.
  private func iosEntries(_ contract: [String: Any], _ key: String) throws -> Set<String> {
    let lists = try XCTUnwrap(contract[key] as? [String: [String]], key)
    return Set((lists["shared"] ?? []) + (lists["iosOnly"] ?? []))
  }

  @MainActor
  func testTheSensorReadingEventMatchesTheContract() throws {
    let contract = try load("recorder_channel_contract.json")
    let expected = try XCTUnwrap(contract["sensorReadingEvent"] as? [String: Any])
    let sample = try XCTUnwrap(
      RecordedSensorSampleData.fromJson(try XCTUnwrap(expected["sample"] as? [String: Any])))
    let coordinator = ActivityRecorderCoordinator()
    var events: [NSDictionary] = []
    coordinator.attach { event in
      if let payload = event as? [String: Any] {
        events.append(payload as NSDictionary)
      }
    }

    coordinator.emitSensorReading(
      sample, localSessionId: try XCTUnwrap(expected["localSessionId"] as? String))

    XCTAssertEqual(events, [expected as NSDictionary])
  }

  func testTheLiveActivityUpdateOfTheContractIsRead() throws {
    let contract = try load("recorder_channel_contract.json")
    let update = try XCTUnwrap(contract["liveActivityUpdate"] as? [String: Any])

    let metrics = try XCTUnwrap(WorkoutActivityAttributes.Metrics(channelArguments: update))

    XCTAssertEqual(metrics.title, "Run")
    XCTAssertEqual(metrics.distanceValue, "5.20 km")
    XCTAssertEqual(metrics.speedValue, "5:12 min/km")
    let format = try XCTUnwrap(metrics.format)
    XCTAssertEqual(format.distance(5_200), metrics.distanceValue)
    XCTAssertEqual(format.paceOrSpeed(1_000.0 / 312), metrics.speedValue)
  }

  private func metricsFormat(
    imperial: Bool,
    showsPace: Bool = true,
    decimalSeparator: String = ".",
    groupingSeparator: String = ","
  ) -> WorkoutActivityAttributes.MetricsFormat {
    return WorkoutActivityAttributes.MetricsFormat(
      maxSpeedMetersPerSecond: 12,
      showsPace: showsPace,
      useImperialUnits: imperial,
      decimalSeparator: decimalSeparator,
      groupingSeparator: groupingSeparator,
      shortDistanceTemplate: imperial ? "{value} ft" : "{value} m",
      longDistanceTemplate: imperial ? "{value} mi" : "{value} km",
      speedTemplate: "{value}"
    )
  }

  func testRecordingTrackMeterVectors() throws {
    let vectors = try load("recording_notification_vectors.json")
    let tolerance = double(vectors["tolerance"])
    for vector in try array(vectors, "track") {
      var meter = RecordingTrackMeter(maxSpeedMetersPerSecond: double(vector["maxSpeedMetersPerSecond"]))
      XCTAssertNil(meter.speedMetersPerSecond)
      for (index, fix) in try array(vector, "fixes").enumerated() {
        let name = "\(vector["name"] ?? ""), fix \(index)"
        meter.add(
          latitude: double(fix["latitude"]),
          longitude: double(fix["longitude"]),
          timeMillis: try XCTUnwrap(fix["timeMillis"] as? NSNumber).int64Value,
          segmentIndex: int(fix["segmentIndex"])
        )
        XCTAssertEqual(meter.distanceMeters, double(fix["distanceMeters"]), accuracy: tolerance, name)
        let speed = try XCTUnwrap(meter.speedMetersPerSecond, name)
        XCTAssertEqual(speed, double(fix["speedMetersPerSecond"]), accuracy: tolerance, name)
      }
    }
  }

  func testRecordingDistanceFormatVectors() throws {
    for vector in try array(try load("recording_notification_vectors.json"), "distance") {
      let format = metricsFormat(
        imperial: try XCTUnwrap(vector["useImperialUnits"] as? Bool),
        decimalSeparator: try XCTUnwrap(vector["decimalSeparator"] as? String),
        groupingSeparator: try XCTUnwrap(vector["groupingSeparator"] as? String)
      )
      XCTAssertEqual(
        format.distance(double(vector["meters"])), vector["expected"] as? String, "\(vector["name"] ?? "")")
    }
  }

  func testRecordingPaceAndSpeedFormatVectors() throws {
    let vectors = try load("pace_speed_vectors.json")
    for key in ["pace", "speed"] {
      for vector in try array(vectors, key) {
        let format = metricsFormat(
          imperial: try XCTUnwrap(vector["imperial"] as? Bool), showsPace: key == "pace")
        XCTAssertEqual(
          format.paceOrSpeed(optionalDouble(vector["metersPerSecond"])),
          optionalString(vector["expected"]) ?? "-",
          "\(key): \(vector["name"] ?? "")"
        )
      }
    }
  }

  @MainActor
  func testStartWarmUpTimeoutVectors() throws {
    for vector in try array(try load("start_countdown_vectors.json"), "warmUpTimeouts") {
      let countdown = (vector["countdownSeconds"] as? NSNumber)?.intValue
      XCTAssertEqual(
        StartCountdownWarmUp.timeoutSeconds(countdownSeconds: countdown),
        int(vector["expected"]), "\(String(describing: countdown))")
    }
  }

  @MainActor
  func testRecorderChannelConstantsMatchTheContract() throws {
    let contract = try load("recorder_channel_contract.json")
    XCTAssertEqual(ActivityRecorderChannel.payloadVersion, int(contract["payloadVersion"]))
    XCTAssertEqual(
      ActivityRecorderChannel.methodChannelName, optionalString(contract["methodChannel"]))
    XCTAssertEqual(
      ActivityRecorderChannel.eventChannelName, optionalString(contract["eventChannel"]))
    XCTAssertEqual(
      Set([
        ActivityRecorderChannel.methodStart,
        ActivityRecorderChannel.methodPause,
        ActivityRecorderChannel.methodResume,
        ActivityRecorderChannel.methodStop,
        ActivityRecorderChannel.methodDiscard,
        ActivityRecorderChannel.methodDrain,
        ActivityRecorderChannel.methodAppendSensorSample,
        ActivityRecorderChannel.methodDrainSensorSamples,
        ActivityRecorderChannel.methodRecover,
        ActivityRecorderChannel.methodSpeakPreview,
        ActivityRecorderChannel.methodSpeakCue,
        ActivityRecorderChannel.methodBeginStartWarmUp,
        ActivityRecorderChannel.methodEndStartWarmUp,
        ActivityRecorderChannel.methodUpdateLiveActivity,
        ActivityRecorderChannel.methodMarkLap,
        ActivityRecorderChannel.methodUpdateAutoPause,
        ActivityRecorderChannel.methodRequestNotificationPermission,
      ]),
      try iosEntries(contract, "methods"))
    XCTAssertEqual(
      Set([
        ActivityRecorderCoordinator.eventStarted,
        ActivityRecorderCoordinator.eventPointBatchAvailable,
        ActivityRecorderCoordinator.eventPaused,
        ActivityRecorderCoordinator.eventResumed,
        ActivityRecorderCoordinator.eventAutoPaused,
        ActivityRecorderCoordinator.eventAutoResumed,
        ActivityRecorderCoordinator.eventStopped,
        ActivityRecorderCoordinator.eventFailed,
        ActivityRecorderCoordinator.eventRecoverableStateChanged,
        ActivityRecorderCoordinator.eventSensorReading,
      ]),
      try iosEntries(contract, "eventTypes"))
    XCTAssertEqual(
      Set([
        ActivityRecorderCoordinator.reasonLocationStreamFailed,
        ActivityRecorderCoordinator.reasonPermissionLost,
        ActivityRecorderCoordinator.reasonPersistenceFailed,
        ActivityRecorderCoordinator.reasonPrecisionRequired,
      ]),
      try iosEntries(contract, "failureReasons"))
    XCTAssertEqual(
      Set([
        ActivityRecorderChannel.errorArgs,
        ActivityRecorderChannel.errorState,
        ActivityRecorderChannel.errorService,
        ActivityRecorderChannel.errorVersion,
        ActivityRecorderChannel.errorStore,
        ActivityRecorderChannel.errorStoreWrite,
      ]),
      try iosEntries(contract, "errorCodes"))
  }

  /// test/fixtures/shared_constants.json, which Dart, Android, Wear OS and
  /// the Apple Watch tests also read.
  @MainActor
  func testConstantsMatchTheSharedConstants() throws {
    let constants = try load("shared_constants.json")
    XCTAssertEqual(
      ActiveActivitySessionData.defaultAutoPauseDelaySeconds,
      int(constants["autoPauseDefaultDelaySeconds"]))
    XCTAssertEqual(
      WatchAutoPauseSettings.defaultDelaySeconds, int(constants["autoPauseDefaultDelaySeconds"]))
    XCTAssertEqual(
      WatchProtocol.minAutoPauseDelaySeconds,
      int(constants["watchSettingsMinAutoPauseDelaySeconds"]))
    XCTAssertEqual(
      ActiveActivitySessionData.schemaVersionValue, int(constants["sessionSchemaVersion"]))
    XCTAssertEqual(WatchProtocol.sessionSchemaVersion, int(constants["sessionSchemaVersion"]))
    XCTAssertEqual(WatchProtocol.settingsVersion, int(constants["watchSettingsVersion"]))
    XCTAssertEqual(
      ActivityAnnouncementController.minTimeAnnouncementIntervalSeconds,
      int(constants["announcementMinTimeIntervalSeconds"]))
    XCTAssertEqual(
      ActivityAnnouncementController.maxTimeAnnouncementIntervalSeconds,
      int(constants["announcementMaxTimeIntervalSeconds"]))
    XCTAssertEqual(
      AnnouncementStateCache.defaultCheckpointInterval,
      double(constants["announcementCheckpointIntervalSeconds"]))
    XCTAssertEqual(
      LocationFixPolicy.distanceFilterMeters, double(constants["phoneDistanceFilterMeters"]))
    XCTAssertEqual(
      CoreLocationActivityRecorder.fullAccuracyPurposeKey,
      optionalString(constants["phoneFullAccuracyPurposeKey"]))
    XCTAssertEqual(WatchProtocol.maxPayloadBytes, int(constants["watchHandoffMaxPayloadBytes"]))
    XCTAssertEqual(
      HandoffFileStore.maxSessionIdBytes, int(constants["watchHandoffMaxSessionIdBytes"]))
  }

  // MARK: - Health save (health_workout_save.json)

  /// The fixture's `arguments` as the Flutter codec hands them over.
  private func channelArguments(_ json: [String: Any]) throws -> [String: Any] {
    var arguments = json
    let pauses = try XCTUnwrap(json["pauses"] as? [NSNumber]).map(\.int64Value)
    arguments["pauses"] = FlutterStandardTypedData(
      int64: pauses.withUnsafeBufferPointer { Data(buffer: $0) })
    for key in ["route", "heartRate"] {
      let values = try XCTUnwrap(json[key] as? [Any]).map { double($0) }
      arguments[key] = FlutterStandardTypedData(
        float64: values.withUnsafeBufferPointer { Data(buffer: $0) })
    }
    return arguments
  }

  private func milliseconds(_ date: Date) -> Int {
    return Int((date.timeIntervalSince1970 * 1000).rounded())
  }

  @MainActor
  func testTheHealthSaveChannelMatchesTheContract() throws {
    let contract = try load("health_workout_save.json")
    let errorCodes = try XCTUnwrap(contract["errorCodes"] as? [String: String])

    XCTAssertEqual(HealthWorkoutSaveChannel.channelName, optionalString(contract["channel"]))
    XCTAssertEqual(HealthWorkoutSaveChannel.saveMethod, optionalString(contract["method"]))
    XCTAssertEqual(HealthWorkoutSavePayload.payloadVersion, int(contract["payloadVersion"]))
    XCTAssertEqual(
      HealthWorkoutSaveChannel.errorPermissionDenied, errorCodes["permissionDenied"])
    XCTAssertEqual(HealthWorkoutSaveChannel.errorNotSupported, errorCodes["notSupported"])
    XCTAssertEqual(HealthWorkoutSaveChannel.errorInvalidArgument, errorCodes["invalidArgument"])
    XCTAssertEqual(
      HealthKitErrorCode.code(for: CocoaError(.fileNoSuchFile)), errorCodes["healthError"])
  }

  @MainActor
  func testSavesTheHealthWorkoutsOfTheContract() throws {
    let beatsPerMinute = HKUnit.count().unitDivided(by: .minute())
    for vector in try array(load("health_workout_save.json"), "workouts") {
      let name = try XCTUnwrap(vector["name"] as? String)
      let workout = try XCTUnwrap(vector["workout"] as? [String: Any], name)
      let pauses = try XCTUnwrap(workout["pauses"] as? [[String: Any]], name)
      let route = try XCTUnwrap(workout["route"] as? [[String: Any]], name)
      let heartRate = try XCTUnwrap(workout["heartRate"] as? [[String: Any]], name)
      let arguments = try channelArguments(XCTUnwrap(vector["arguments"] as? [String: Any], name))

      let content = try XCTUnwrap(HealthWorkoutSaveChannel.decode(arguments), name).content()

      XCTAssertEqual(content.syncIdentifier, workout["id"] as? String, name)
      XCTAssertEqual(
        content.configuration.activityType,
        WatchActivityType.healthKitActivityType(
          forApiValue: try XCTUnwrap(workout["activityType"] as? String, name)),
        name)
      XCTAssertEqual(milliseconds(content.start), int(workout["startMs"]), name)
      XCTAssertEqual(milliseconds(content.end), int(workout["endMs"]), name)
      XCTAssertEqual(
        content.events.map { milliseconds($0.dateInterval.start) },
        pauses.flatMap { [int($0["startMs"]), int($0["endMs"])] }, name)
      XCTAssertEqual(
        content.events.map(\.type), pauses.flatMap { _ in [.pause, .resume] }, name)

      XCTAssertEqual(content.route.count, route.count, name)
      for (location, point) in zip(content.route, route) {
        XCTAssertEqual(milliseconds(location.timestamp), int(point["timeMs"]), name)
        XCTAssertEqual(location.coordinate.latitude, double(point["latitude"]), name)
        XCTAssertEqual(location.coordinate.longitude, double(point["longitude"]), name)
        // A negative accuracy marks an altitude nobody measured.
        XCTAssertEqual(
          location.verticalAccuracy < 0 ? nil : location.altitude,
          optionalDouble(point["elevation"]), name)
      }

      let readings = content.samples.filter { $0.quantityType == HKQuantityType(.heartRate) }
      XCTAssertEqual(
        readings.map { milliseconds($0.startDate) }, heartRate.map { int($0["timeMs"]) }, name)
      XCTAssertEqual(
        readings.map { $0.quantity.doubleValue(for: beatsPerMinute) },
        heartRate.map { double($0["bpm"]) }, name)
      let distances = content.samples.filter { $0.quantityType != HKQuantityType(.heartRate) }
      XCTAssertEqual(
        distances.map { $0.quantity.doubleValue(for: .meter()) },
        optionalDouble(workout["distanceMeters"]).map { [$0] } ?? [], name)
    }
  }

  @MainActor
  func testRejectsTheMalformedHealthWorkoutsOfTheContract() throws {
    let contract = try load("health_workout_save.json")
    let first = try XCTUnwrap(try array(contract, "workouts").first)
    let valid = try channelArguments(XCTUnwrap(first["arguments"] as? [String: Any]))
    for vector in try array(contract, "malformed") {
      let name = try XCTUnwrap(vector["name"] as? String)
      var arguments = valid
      for (key, value) in try XCTUnwrap(vector["set"] as? [String: Any], name) {
        arguments[key] = value
      }
      for key in try XCTUnwrap(vector["remove"] as? [String], name) {
        arguments[key] = nil
      }

      XCTAssertNil(HealthWorkoutSaveChannel.decode(arguments), name)
    }
    XCTAssertNil(HealthWorkoutSaveChannel.decode("not a map"))
  }
}
