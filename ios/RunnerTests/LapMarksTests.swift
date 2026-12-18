import Flutter
import XCTest

@testable import Runner

/// Manual laps: the shared vectors in test/fixtures/lap_mark_vectors.json
/// and the `lapCases` of announcement_speech_vectors.json, which the Dart and
/// Kotlin tests also read, and the recorder channel's `markLap`.
@MainActor
final class LapMarksTests: XCTestCase {
  private enum WriteFailure: Error {
    case simulated
  }

  private func load(_ name: String) throws -> [String: Any] {
    let url = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent()  // RunnerTests
      .deletingLastPathComponent()  // ios
      .deletingLastPathComponent()  // repo root
      .appendingPathComponent("test/fixtures/\(name)")
    return try XCTUnwrap(
      JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
  }

  private func cases(_ json: [String: Any], _ key: String) throws -> [[String: Any]] {
    let items = try XCTUnwrap(json[key] as? [[String: Any]], key)
    XCTAssertFalse(items.isEmpty)
    return items
  }

  private func marks(_ value: Any?) throws -> [LapMarkData] {
    return try XCTUnwrap(value as? [[String: Any]]).map {
      LapMarkData(
        at: try XCTUnwrap($0["at"] as? String),
        elapsedSeconds: try XCTUnwrap(($0["elapsedSeconds"] as? NSNumber)?.intValue),
        distanceMeters: ($0["distanceMeters"] as? NSNumber)?.doubleValue)
    }
  }

  func testMarkVectors() throws {
    for spec in try cases(try load("lap_mark_vectors.json"), "markCases") {
      let name = spec["name"] as? String ?? "?"
      var json = try XCTUnwrap(spec["session"] as? [String: Any], name)
      json["localSessionId"] = "vector"
      let session = try XCTUnwrap(ActiveActivitySessionData.fromJson(json), name)
      let nowMillis = try XCTUnwrap((spec["nowMillis"] as? NSNumber)?.int64Value, name)

      let marked = LapMarks.mark(session: session, nowMillis: nowMillis)

      guard spec["expect"] is [Any] else {
        XCTAssertNil(marked, name)
        continue
      }
      XCTAssertEqual(try XCTUnwrap(marked, name).laps, try marks(spec["expect"]), name)
    }
  }

  func testParseVectors() throws {
    for spec in try cases(try load("lap_mark_vectors.json"), "parseCases") {
      let name = spec["name"] as? String ?? "?"
      var json = try XCTUnwrap(spec["session"] as? [String: Any], name)
      json["localSessionId"] = "vector"
      json["startedAt"] = "2026-03-01T10:00:00.000Z"

      let session = try XCTUnwrap(ActiveActivitySessionData.fromJson(json), name)

      XCTAssertEqual(session.laps, try marks(spec["expect"]), name)
    }
  }

  func testRuleIgnoresAPressWithoutAReferenceTime() {
    let now: Int64 = 1_800_000_000_000

    XCTAssertNil(LapMarkRule.next(previous: nil, startMillis: nil, nowMillis: now, elapsedSeconds: 60))
    // The previous mark's own time is the reference: a broken one does not
    // fall back to the start.
    XCTAssertNil(LapMarkRule.next(
      previous: LapMarkData(at: "broken", elapsedSeconds: 10), startMillis: 0, nowMillis: now,
      elapsedSeconds: 60))
  }

  func testRuleCarriesTheDistanceOfAnAcceptedPress() throws {
    let mark = try XCTUnwrap(LapMarkRule.next(
      previous: nil, startMillis: 0, nowMillis: 125_000, elapsedSeconds: 125, distanceMeters: 410.5))

    XCTAssertEqual(mark, LapMarkData(at: "1970-01-01T00:02:05.000Z", elapsedSeconds: 125, distanceMeters: 410.5))
  }

  func testAMarkWritesItsDistanceOnlyWhenSet() {
    XCTAssertEqual(
      LapMarkData(at: "a", elapsedSeconds: 1).toMap().keys.sorted(), ["at", "elapsedSeconds"])
    XCTAssertEqual(
      LapMarkData(at: "a", elapsedSeconds: 1, distanceMeters: 0).toMap()["distanceMeters"] as? Double, 0)
  }

  func testLapSpeechVectors() throws {
    for spec in try cases(try load("announcement_speech_vectors.json"), "lapCases") {
      let name = spec["name"] as? String ?? "?"
      // The config uses the field names of AnnouncementStateData.
      let config = try XCTUnwrap(spec["config"] as? [String: Any], name)
      let state = try XCTUnwrap(AnnouncementStateData.fromJson(config), name)

      let actual = AnnouncementSpeechBuilder.buildLap(
        state: state,
        lap: try XCTUnwrap((spec["lap"] as? NSNumber)?.intValue, name),
        distanceMeters: try XCTUnwrap((spec["distanceMeters"] as? NSNumber)?.doubleValue, name),
        elapsedSeconds: try XCTUnwrap((spec["elapsedSeconds"] as? NSNumber)?.intValue, name))

      XCTAssertEqual(actual, spec["expect"] as? String, name)
    }
  }

  func testSessionWritesItsLapsAndReadsThemBack() throws {
    let session = ActiveActivitySessionData(
      localSessionId: "laps",
      activityType: "run",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: "2026-03-01T10:00:00.000Z",
      laps: [LapMarkData(at: "2026-03-01T10:02:05.000Z", elapsedSeconds: 125)])

    let map = session.toMap()
    let decoded = try XCTUnwrap(ActiveActivitySessionData.fromJson(
      try XCTUnwrap(JSONSerialization.jsonObject(
        with: Data(try XCTUnwrap(session.toJsonString()).utf8)) as? [String: Any])))

    XCTAssertEqual(
      map["laps"] as? [[String: AnyHashable]],
      [["at": "2026-03-01T10:02:05.000Z", "elapsedSeconds": 125]])
    XCTAssertEqual(decoded.laps, session.laps)
    let withoutLaps = ActiveActivitySessionData(
      localSessionId: "none", activityType: "run",
      status: ActiveActivitySessionData.statusRecording, startedAt: "2026-03-01T10:00:00.000Z")
    XCTAssertEqual((withoutLaps.toMap()["laps"] as? [Any])?.count, 0)
    XCTAssertEqual(session.copyWith(status: ActiveActivitySessionData.statusPaused).laps, session.laps)
  }

  // MARK: - markLap on the recorder channel

  private func makeChannel(
    session: ActiveActivitySessionData?,
    failWrites: TestSwitch = TestSwitch(isOn: false)
  ) async throws -> (ActiveActivityStore, CoreLocationActivityRecorder, ActivityRecorderChannel) {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    let store = ActiveActivityStore(activeDirectory: directory, sessionWriter: { data, url in
      if failWrites.isOn {
        throw WriteFailure.simulated
      }
      try data.write(to: url, options: .atomic)
    })
    if let session {
      try await store.saveSession(session)
    }
    let recorder = CoreLocationActivityRecorder(
      store: store, manager: RecoveryLocationManager(), locationSource: FakeLiveLocationSource())
    return (store, recorder, ActivityRecorderChannel(store: store, recorder: recorder))
  }

  private func session(
    _ status: String = ActiveActivitySessionData.statusPaused,
    laps: [LapMarkData] = []
  ) -> ActiveActivitySessionData {
    return ActiveActivitySessionData(
      localSessionId: "lap_session",
      activityType: "run",
      status: status,
      startedAt: IsoTime.format(Date().addingTimeInterval(-600)),
      pausedAt: IsoTime.nowUtc(),
      elapsedDurationSeconds: 300,
      laps: laps)
  }

  private func markLap(
    _ channel: ActivityRecorderChannel,
    _ recorder: CoreLocationActivityRecorder,
    version: Int = ActivityRecorderChannel.payloadVersion
  ) async -> Any? {
    var reply: Any? = "pending"
    channel.handle(FlutterMethodCall(
      methodName: ActivityRecorderChannel.methodMarkLap, arguments: ["version": version]
    )) { reply = $0 }
    await recorder.pipeline.settle()
    return reply
  }

  func testMarkLapStoresTheMarkAndRepliesWithTheSession() async throws {
    let (store, recorder, channel) = try await makeChannel(session: session())

    let reply = await markLap(channel, recorder)

    let stored = try unwrapped(await store.loadSession())
    XCTAssertEqual(stored.laps.map(\.elapsedSeconds), [300])
    let replied = try XCTUnwrap(ActiveActivitySessionData.fromJson(
      try XCTUnwrap(reply as? [String: Any])))
    XCTAssertEqual(replied.laps, stored.laps)
    XCTAssertEqual(replied.status, ActiveActivitySessionData.statusPaused)
  }

  func testIgnoredMarkLapRepliesWithTheUnchangedSession() async throws {
    let previous = LapMarkData(at: IsoTime.nowUtc(), elapsedSeconds: 300)
    let (store, recorder, channel) = try await makeChannel(session: session(laps: [previous]))

    let reply = await markLap(channel, recorder)

    let replied = try XCTUnwrap(ActiveActivitySessionData.fromJson(
      try XCTUnwrap(reply as? [String: Any])))
    XCTAssertEqual(replied.laps, [previous])
    let stored = try unwrapped(await store.loadSession())
    XCTAssertEqual(stored.laps, [previous])
  }

  func testMarkLapWithoutAnActiveSessionIsAnInvalidState() async throws {
    for initial in [nil, session(ActiveActivitySessionData.statusCompleted)] {
      let (store, recorder, channel) = try await makeChannel(session: initial)

      let reply = await markLap(channel, recorder)

      XCTAssertEqual((reply as? FlutterError)?.code, ActivityRecorderChannel.errorState)
      let laps = await store.loadSession()?.laps
      XCTAssertEqual(laps ?? [], [])
    }
  }

  func testMarkLapRejectsAnotherPayloadVersion() async throws {
    let (store, recorder, channel) = try await makeChannel(session: session())

    let reply = await markLap(channel, recorder, version: ActivityRecorderChannel.payloadVersion - 1)

    XCTAssertEqual((reply as? FlutterError)?.code, ActivityRecorderChannel.errorVersion)
    let laps = await store.loadSession()?.laps
    XCTAssertEqual(laps, [])
  }

  func testMarkLapReportsAFailedWrite() async throws {
    let failWrites = TestSwitch(isOn: false)
    let (store, recorder, channel) = try await makeChannel(
      session: session(), failWrites: failWrites)
    failWrites.isOn = true

    let reply = await markLap(channel, recorder)

    XCTAssertEqual((reply as? FlutterError)?.code, ActivityRecorderChannel.errorStoreWrite)
    let laps = await store.loadSession()?.laps
    XCTAssertEqual(laps, [])
  }

  func testMarkLapStartsTheNextLapOfTheAnnouncements() async throws {
    let (store, recorder, channel) = try await makeChannel(session: session())
    let announcements = try XCTUnwrap(AnnouncementStateData.fromStartArguments([
      "languageTag": "en-US", "enabled": false, "lapMessageTemplate": "Lap {lap}",
    ])).copyWith(cumulativeDistanceMeters: 640)
    _ = await store.saveAnnouncementState(announcements)

    _ = await markLap(channel, recorder)

    let stored = try unwrapped(await store.loadAnnouncementState())
    XCTAssertEqual(stored.lapStartDistanceMeters, 640)
    XCTAssertEqual(stored.lapStartElapsedSeconds, 300)
    XCTAssertEqual(stored.lapMessageTemplate, "Lap {lap}")
  }
}
