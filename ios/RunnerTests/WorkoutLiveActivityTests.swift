import Flutter
import XCTest

@testable import Runner

@MainActor
final class WorkoutLiveActivityTests: XCTestCase {
  private let metrics = WorkoutActivityAttributes.Metrics(
    title: "Run",
    distanceLabel: "Distance",
    distanceValue: "5.20 km",
    speedLabel: "Pace",
    speedValue: "5:12 /km",
    pausedLabel: "Paused",
    staleLabel: "Open Endurain to keep recording",
    format: WorkoutActivityAttributes.MetricsFormat(
      maxSpeedMetersPerSecond: 12,
      showsPace: true,
      useImperialUnits: false,
      decimalSeparator: ".",
      groupingSeparator: ",",
      shortDistanceTemplate: "{value} m",
      longDistanceTemplate: "{value} km",
      speedTemplate: "{value} /km"
    )
  )

  private func session(
    status: String,
    resumedAt: String? = nil,
    pausedAt: String? = nil,
    elapsedDurationSeconds: Int = 0
  ) -> ActiveActivitySessionData {
    ActiveActivitySessionData(
      localSessionId: "live_session",
      activityType: "run",
      status: status,
      startedAt: "2026-11-27T10:00:00.000Z",
      resumedAt: resumedAt,
      pausedAt: pausedAt,
      elapsedDurationSeconds: elapsedDurationSeconds
    )
  }

  private func date(_ iso: String) throws -> Date {
    let millis = try XCTUnwrap(IsoTime.toEpochMillis(iso))
    return Date(timeIntervalSince1970: Double(millis) / 1000)
  }

  func testRecordingCountsFromTheStartLessNoTimeBeforeTheFirstPause() throws {
    let state = WorkoutLiveActivity.contentState(
      for: session(status: ActiveActivitySessionData.statusRecording),
      metrics: metrics,
      nowMillis: 0
    )

    XCTAssertEqual(state.timerStart, try date("2026-11-27T10:00:00.000Z"))
    XCTAssertNil(state.pausedAt)
    XCTAssertFalse(state.isPaused)
    XCTAssertEqual(state.metrics, metrics)
  }

  func testResumedRecordingCountsOnFromTheTimeRecordedBeforeThePause() throws {
    let state = WorkoutLiveActivity.contentState(
      for: session(
        status: ActiveActivitySessionData.statusRecording,
        resumedAt: "2026-11-27T10:30:00.000Z",
        elapsedDurationSeconds: 600
      ),
      metrics: metrics,
      nowMillis: 0
    )

    // 10 minutes recorded before resuming at 10:30 reads as starting at 10:20.
    XCTAssertEqual(state.timerStart, try date("2026-11-27T10:20:00.000Z"))
    XCTAssertNil(state.pausedAt)
  }

  func testPausedRecordingStopsTheCounterAtTheRecordedTime() throws {
    let state = WorkoutLiveActivity.contentState(
      for: session(
        status: ActiveActivitySessionData.statusPaused,
        pausedAt: "2026-11-27T10:15:00.000Z",
        elapsedDurationSeconds: 900
      ),
      metrics: metrics,
      nowMillis: 0
    )

    let pausedAt = try date("2026-11-27T10:15:00.000Z")
    XCTAssertEqual(state.pausedAt, pausedAt)
    XCTAssertEqual(try XCTUnwrap(state.pausedAt).timeIntervalSince(state.timerStart), 900)
    XCTAssertTrue(state.isPaused)
  }

  func testPausedWithoutAPauseTimeStopsTheCounterNow() {
    let nowMillis: Int64 = 1_800_000_000_000
    let state = WorkoutLiveActivity.contentState(
      for: session(status: ActiveActivitySessionData.statusFailed, elapsedDurationSeconds: 60),
      metrics: metrics,
      nowMillis: nowMillis
    )

    XCTAssertEqual(state.pausedAt, Date(timeIntervalSince1970: 1_800_000_000))
    XCTAssertEqual(state.timerStart, Date(timeIntervalSince1970: 1_800_000_000 - 60))
  }

  func testARecordingGoesStaleUnlessTheAppRefreshesItInTime() {
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    let state = WorkoutLiveActivity.contentState(
      for: session(status: ActiveActivitySessionData.statusRecording),
      metrics: metrics,
      nowMillis: 0
    )

    XCTAssertEqual(
      WorkoutLiveActivity.staleDate(for: state, now: now),
      now.addingTimeInterval(WorkoutLiveActivity.staleAfter)
    )
    // Refreshed at least twice before it goes stale, so one late refresh
    // does not mark a live recording stale.
    XCTAssertLessThanOrEqual(
      WorkoutLiveActivity.refreshInterval * 2,
      .seconds(WorkoutLiveActivity.staleAfter)
    )
  }

  func testAPausedRecordingNeverGoesStale() {
    let state = WorkoutLiveActivity.contentState(
      for: session(
        status: ActiveActivitySessionData.statusPaused,
        pausedAt: "2026-11-27T10:15:00.000Z",
        elapsedDurationSeconds: 900
      ),
      metrics: metrics,
      nowMillis: 0
    )

    XCTAssertNil(WorkoutLiveActivity.staleDate(for: state, now: Date()))
  }

  func testMetricsReadEveryChannelArgumentAndRejectAMissingOne() {
    let format: [String: Any] = [
      "maxSpeedMetersPerSecond": 12.0,
      "showsPace": true,
      "useImperialUnits": false,
      "decimalSeparator": ".",
      "groupingSeparator": ",",
      "shortDistanceTemplate": "{value} m",
      "longDistanceTemplate": "{value} km",
      "speedTemplate": "{value} /km",
    ]
    let arguments: [String: Any] = [
      "metricsFormat": format,
      "title": "Run",
      "distanceLabel": "Distance",
      "distanceValue": "5.20 km",
      "speedLabel": "Pace",
      "speedValue": "5:12 /km",
      "pausedLabel": "Paused",
      "staleLabel": "Open Endurain to keep recording",
    ]
    XCTAssertEqual(WorkoutActivityAttributes.Metrics(channelArguments: arguments), metrics)
    for key in arguments.keys {
      var incomplete = arguments
      incomplete.removeValue(forKey: key)
      XCTAssertNil(WorkoutActivityAttributes.Metrics(channelArguments: incomplete), key)
    }
    for key in format.keys {
      var incomplete = arguments
      incomplete["metricsFormat"] = format.filter { $0.key != key }
      XCTAssertNil(WorkoutActivityAttributes.Metrics(channelArguments: incomplete), key)
    }
  }

  /// After an app update, iOS still holds the activity the earlier version
  /// started, which must stay readable to be updated and ended.
  func testAnActivityStartedWithoutAFormatIsStillRead() throws {
    let encoded = try JSONEncoder().encode(metrics)
    var json = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
    XCTAssertNotNil(json.removeValue(forKey: "format"))

    let decoded = try JSONDecoder().decode(
      WorkoutActivityAttributes.Metrics.self, from: JSONSerialization.data(withJSONObject: json))

    XCTAssertNil(decoded.format)
    XCTAssertEqual(decoded.title, "Run")
  }

  func testChannelRejectsInvalidLiveActivityArguments() {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    let channel = ActivityRecorderChannel(store: ActiveActivityStore(activeDirectory: directory))
    var reply: Any?

    channel.handle(FlutterMethodCall(
      methodName: ActivityRecorderChannel.methodUpdateLiveActivity,
      arguments: ["version": ActivityRecorderChannel.payloadVersion, "title": "Run"]
    )) { reply = $0 }

    XCTAssertEqual((reply as? FlutterError)?.code, ActivityRecorderChannel.errorArgs)
  }

  func testPipelineReportsSavesAndClears() async throws {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    let pipeline = ActivityRecorderPipeline(store: ActiveActivityStore(activeDirectory: directory))
    var changes: [String?] = []
    pipeline.onSessionChange = { changes.append($0?.status) }

    let saved = await pipeline.saveSession(session(status: ActiveActivitySessionData.statusRecording))
    let cleared = await pipeline.clear()

    XCTAssertTrue(saved)
    XCTAssertTrue(cleared)
    XCTAssertEqual(changes, [ActiveActivitySessionData.statusRecording, nil])
  }
}
