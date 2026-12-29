import CoreLocation
import Flutter
import XCTest
import os

@testable import Runner

@MainActor
final class ActiveSensorRecordingTests: XCTestCase {
  private var directory: URL!
  private var store: ActiveActivityStore!
  private let sessionId = "sensor_session"

  // The async overrides run on the main actor, like this class.
  override func setUp() async throws {
    directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    store = ActiveActivityStore(activeDirectory: directory)
    try await store.saveSession(ActiveActivitySessionData(
      localSessionId: sessionId,
      activityType: "ride",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: "2026-09-11T10:00:00.000Z"
    ))
  }

  override func tearDown() async throws {
    if FileManager.default.fileExists(atPath: directory.path) {
      try FileManager.default.removeItem(at: directory)
    }
  }

  func testSamplesSurviveAReplacementStoreInstance() async throws {
    let samples = [
      RecordedSensorSampleData(kind: "heartRate", timestamp: "2026-09-11T10:00:01.000Z", value: 142),
      RecordedSensorSampleData(kind: "power", timestamp: "2026-09-11T10:00:01.000Z", value: 230),
      RecordedSensorSampleData(kind: "cadence", timestamp: "2026-09-11T10:00:01.000Z", value: 88),
    ]
    for sample in samples {
      try await store.appendSensorSample(sample, localSessionId: sessionId)
    }
    let recovered = ActiveActivityStore(activeDirectory: directory)
    let read = try await recovered.readSensorSamples(localSessionId: sessionId)
    XCTAssertEqual(read, samples)
  }

  func testRejectsSamplesAndReadsForAnotherSession() async throws {
    let sample = RecordedSensorSampleData(kind: "heartRate", timestamp: IsoTime.nowUtc(), value: 142)
    await assertThrows { try await self.store.appendSensorSample(sample, localSessionId: "other") }
    await assertThrows { _ = try await self.store.readSensorSamples(localSessionId: "other") }
    let read = try await store.readSensorSamples(localSessionId: sessionId)
    XCTAssertEqual(read, [])
  }

  func testPausedSessionRetainsSamplesButRejectsNewWrites() async throws {
    let sample = RecordedSensorSampleData(kind: "power", timestamp: IsoTime.nowUtc(), value: 0)
    try await store.appendSensorSample(sample, localSessionId: sessionId)
    let session = try unwrapped(await store.loadSession())
    try await store.saveSession(session.copyWith(status: ActiveActivitySessionData.statusPaused))
    await assertThrows { try await self.store.appendSensorSample(sample, localSessionId: self.sessionId) }
    let read = try await store.readSensorSamples(localSessionId: sessionId)
    XCTAssertEqual(read, [sample])
  }

  func testAppendAfterTruncatedTailPreservesTheNextSample() async throws {
    let sample = RecordedSensorSampleData(kind: "cadence", timestamp: IsoTime.nowUtc(), value: 88)
    try Data("{\"kind\":".utf8).write(to: directory.appendingPathComponent("sensors.jsonl"))
    try await store.appendSensorSample(sample, localSessionId: sessionId)
    let read = try await store.readSensorSamples(localSessionId: sessionId)
    XCTAssertEqual(read, [sample])
  }

  func testDiscardRemovesSamplesAndRejectsLateWrites() async throws {
    let sample = RecordedSensorSampleData(kind: "heartRate", timestamp: IsoTime.nowUtc(), value: 142)
    try await store.appendSensorSample(sample, localSessionId: sessionId)
    try await store.clear()
    await assertThrows { try await self.store.appendSensorSample(sample, localSessionId: self.sessionId) }
    XCTAssertFalse(FileManager.default.fileExists(atPath: directory.path))
  }

  func testChannelRoundTripsSamplesAndReportsWriteFailures() async throws {
    let recorder = CoreLocationActivityRecorder(
      store: store, manager: RecoveryLocationManager(), locationSource: FakeLiveLocationSource()
    )
    let channel = ActivityRecorderChannel(store: store, recorder: recorder)
    let sample = RecordedSensorSampleData(kind: "heartRate", timestamp: IsoTime.nowUtc(), value: 142)
    let append = FlutterMethodCall(methodName: ActivityRecorderChannel.methodAppendSensorSample, arguments: [
      "version": ActivityRecorderChannel.payloadVersion,
      "localSessionId": sessionId,
      "sample": sample.toMap(),
    ])
    var appendReply: Any? = "pending"
    channel.handle(append) { appendReply = $0 }
    var drained: Any?
    channel.handle(FlutterMethodCall(
      methodName: ActivityRecorderChannel.methodDrainSensorSamples,
      arguments: ["localSessionId": sessionId]
    )) { drained = $0 }
    await recorder.pipeline.settle()
    XCTAssertNil(appendReply)
    let payloads = try XCTUnwrap(drained as? [[String: Any]])
    XCTAssertEqual(payloads.compactMap(RecordedSensorSampleData.fromJson), [sample])
    let sensorFile = directory.appendingPathComponent("sensors.jsonl")
    try FileManager.default.removeItem(at: sensorFile)
    try FileManager.default.createDirectory(at: sensorFile, withIntermediateDirectories: false)
    channel.handle(append) { appendReply = $0 }
    await recorder.pipeline.settle()
    XCTAssertEqual((appendReply as? FlutterError)?.code, ActivityRecorderChannel.errorStoreWrite)
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusFailed)
  }

  func testSampleValidationRejectsMalformedValues() {
    let sample = RecordedSensorSampleData(kind: "power", timestamp: IsoTime.nowUtc(), value: 0)
    XCTAssertEqual(RecordedSensorSampleData.fromJson(sample.toMap()), sample)
    for invalid: Any in [-1, true, 1.5, "142"] {
      var payload = sample.toMap()
      payload["value"] = invalid
      XCTAssertNil(RecordedSensorSampleData.fromJson(payload))
    }
    for (key, invalid) in [("schemaVersion", 2 as Any), ("kind", "unknown"), ("t", "invalid")] {
      var payload = sample.toMap()
      payload[key] = invalid
      XCTAssertNil(RecordedSensorSampleData.fromJson(payload))
    }
  }
}

@MainActor
final class ActivityRecorderChannelPersistenceTests: XCTestCase {
  private enum WriteFailure: Error {
    case simulated
  }

  func testStartDoesNotAcknowledgeFailedPersistence() async throws {
    try await assertFailedWrite(method: ActivityRecorderChannel.methodStart)
  }

  func testPauseDoesNotAcknowledgeFailedPersistence() async throws {
    try await assertFailedWrite(
      method: ActivityRecorderChannel.methodPause,
      initialStatus: ActiveActivitySessionData.statusRecording
    )
  }

  func testResumeDoesNotStartCollectionAfterFailedPersistence() async throws {
    try await assertFailedWrite(
      method: ActivityRecorderChannel.methodResume,
      initialStatus: ActiveActivitySessionData.statusPaused
    )
  }

  func testStopDoesNotAcknowledgeFailedPersistence() async throws {
    try await assertFailedWrite(
      method: ActivityRecorderChannel.methodStop,
      initialStatus: ActiveActivitySessionData.statusRecording
    )
  }

  func testAResumeWithoutLocationAccessKeepsTheSessionPaused() async throws {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    let store = ActiveActivityStore(activeDirectory: directory)
    let paused = ActiveActivitySessionData(
      localSessionId: "paused_session",
      activityType: "run",
      status: ActiveActivitySessionData.statusPaused,
      startedAt: IsoTime.format(Date().addingTimeInterval(-600)),
      pausedAt: IsoTime.nowUtc(),
      elapsedDurationSeconds: 120
    )
    try await store.saveSession(paused)
    let manager = RecoveryLocationManager()
    manager.permission = .denied
    let source = FakeLiveLocationSource()
    let recorder = CoreLocationActivityRecorder(store: store, manager: manager, locationSource: source)
    let channel = ActivityRecorderChannel(store: store, recorder: recorder)
    var reply: Any? = "pending"

    channel.handle(FlutterMethodCall(methodName: ActivityRecorderChannel.methodResume, arguments: nil)) {
      reply = $0
    }
    await recorder.pipeline.settle()

    // As on Android: the recording is intact, so it stays paused and can be
    // resumed once access is back.
    XCTAssertEqual((reply as? FlutterError)?.code, ActivityRecorderChannel.errorService)
    XCTAssertEqual(source.startCount, 0)
    let stored = try unwrapped(await store.loadSession())
    XCTAssertEqual(stored.status, ActiveActivitySessionData.statusPaused)
    XCTAssertEqual(stored.pausedAt, paused.pausedAt)
    XCTAssertEqual(stored.elapsedDurationSeconds, 120)
  }

  func testStoppingAFailedSessionKeepsTheElapsedTimeStoredAtTheFailure() async throws {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    let store = ActiveActivityStore(activeDirectory: directory)
    try await store.saveSession(ActiveActivitySessionData(
      localSessionId: "failed_session",
      activityType: "run",
      status: ActiveActivitySessionData.statusFailed,
      startedAt: IsoTime.format(Date().addingTimeInterval(-600)),
      pausedAt: IsoTime.nowUtc(),
      elapsedDurationSeconds: 120
    ))
    let recorder = CoreLocationActivityRecorder(
      store: store, manager: RecoveryLocationManager(), locationSource: FakeLiveLocationSource()
    )
    let channel = ActivityRecorderChannel(store: store, recorder: recorder)
    var reply: Any? = "pending"

    channel.handle(FlutterMethodCall(methodName: ActivityRecorderChannel.methodStop, arguments: nil)) {
      reply = $0
    }
    await recorder.pipeline.settle()

    let stopped = try unwrapped(await store.loadSession())
    XCTAssertEqual(reply as? NSDictionary, stopped.toMap() as NSDictionary)
    XCTAssertEqual(stopped.status, ActiveActivitySessionData.statusCompleted)
    XCTAssertEqual(stopped.elapsedDurationSeconds, 120)
  }

  func testDiscardRetainsTheRecordingAndReportsDeletionFailure() async throws {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    let failDeletion = TestSwitch(isOn: true)
    let store = ActiveActivityStore(
      activeDirectory: directory,
      directoryRemover: { url in
        if failDeletion.isOn {
          throw WriteFailure.simulated
        }
        try FileManager.default.removeItem(at: url)
      }
    )
    try await store.saveSession(ActiveActivitySessionData(
      localSessionId: "retained_session",
      activityType: "run",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: IsoTime.nowUtc()
    ))
    let sample = RecordedSensorSampleData(kind: "heartRate", timestamp: IsoTime.nowUtc(), value: 142)
    try await store.appendSensorSample(sample, localSessionId: "retained_session")
    let recorder = CoreLocationActivityRecorder(
      store: store, manager: RecoveryLocationManager(), locationSource: FakeLiveLocationSource()
    )
    let channel = ActivityRecorderChannel(store: store, recorder: recorder)
    defer { _ = channel.onCancel(withArguments: nil) }
    var events: [String] = []
    _ = channel.onListen(withArguments: nil) { payload in
      if let event = payload as? [String: Any], let type = event["type"] as? String {
        events.append(type)
      }
    }
    let discard = FlutterMethodCall(methodName: ActivityRecorderChannel.methodDiscard, arguments: nil)
    var reply: Any?
    channel.handle(discard) { reply = $0 }
    await recorder.pipeline.settle()
    XCTAssertEqual((reply as? FlutterError)?.code, ActivityRecorderChannel.errorStoreWrite)
    XCTAssertEqual(events, [ActivityRecorderCoordinator.eventFailed])
    let retained = try await store.readSensorSamples(localSessionId: "retained_session")
    XCTAssertEqual(retained, [sample])
    failDeletion.isOn = false
    channel.handle(discard) { reply = $0 }
    await recorder.pipeline.settle()
    XCTAssertNil(reply)
    let recoverable = await store.hasRecoverableData()
    XCTAssertFalse(recoverable)
    XCTAssertEqual(events.last, ActivityRecorderCoordinator.eventRecoverableStateChanged)
  }

  /// Each recorder reports to the Flutter listener of its own channel only,
  /// so another recorder (such as the hosted app's) cannot take its events.
  func testEachRecorderReportsOnlyToItsOwnListener() async throws {
    func makeChannel() -> (ActivityRecorderChannel, CoreLocationActivityRecorder) {
      let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
      addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
      let store = ActiveActivityStore(activeDirectory: directory)
      let recorder = CoreLocationActivityRecorder(
        store: store, manager: RecoveryLocationManager(), locationSource: FakeLiveLocationSource()
      )
      return (ActivityRecorderChannel(store: store, recorder: recorder), recorder)
    }
    let (first, firstRecorder) = makeChannel()
    let (second, _) = makeChannel()
    defer {
      _ = first.onCancel(withArguments: nil)
      _ = second.onCancel(withArguments: nil)
    }
    var firstEvents: [String] = []
    var secondEvents: [String] = []
    _ = first.onListen(withArguments: nil) { payload in
      if let type = (payload as? [String: Any])?["type"] as? String { firstEvents.append(type) }
    }
    _ = second.onListen(withArguments: nil) { payload in
      if let type = (payload as? [String: Any])?["type"] as? String { secondEvents.append(type) }
    }

    first.handle(FlutterMethodCall(methodName: ActivityRecorderChannel.methodDiscard, arguments: nil)) { _ in }
    await firstRecorder.pipeline.settle()

    XCTAssertEqual(firstEvents, [ActivityRecorderCoordinator.eventRecoverableStateChanged])
    XCTAssertEqual(secondEvents, [])
  }

  func testTheSessionIsWrittenThroughTheFlushedTemporaryFile() async throws {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    // What a power loss during an earlier write leaves behind.
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    try Data("{".utf8).write(to: directory.appendingPathComponent("session.json.tmp"))
    let store = ActiveActivityStore(activeDirectory: directory)

    try await store.saveSession(ActiveActivitySessionData(
      localSessionId: "flushed_session",
      activityType: "run",
      status: ActiveActivitySessionData.statusPaused,
      startedAt: IsoTime.nowUtc()
    ))

    XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: directory.path), ["session.json"])
    let stored = await ActiveActivityStore(activeDirectory: directory).loadSession()
    XCTAssertEqual(stored?.localSessionId, "flushed_session")
  }

  private func assertFailedWrite(method: String, initialStatus: String? = nil) async throws {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    let failWrites = TestSwitch(isOn: false)
    let store = ActiveActivityStore(activeDirectory: directory, sessionWriter: { data, url in
      if failWrites.isOn {
        throw WriteFailure.simulated
      }
      try data.write(to: url, options: .atomic)
    })
    let manager = RecoveryLocationManager()
    let source = FakeLiveLocationSource()
    let recorder = CoreLocationActivityRecorder(store: store, manager: manager, locationSource: source)
    let channel = ActivityRecorderChannel(store: store, recorder: recorder)
    addTeardownBlock { await recorder.stopCollection() }
    defer { _ = channel.onCancel(withArguments: nil) }
    if let initialStatus {
      try await store.saveSession(ActiveActivitySessionData(
        localSessionId: "write_failure_session",
        activityType: "run",
        status: initialStatus,
        startedAt: IsoTime.nowUtc()
      ))
      try await store.appendPoints([
        RecordedActivityPointData(
          timestamp: IsoTime.nowUtc(), latitude: 41.1, longitude: -8, segmentIndex: 0
        )
      ])
      if initialStatus == ActiveActivitySessionData.statusRecording {
        let started = await recorder.startCollection()
        XCTAssertTrue(started)
      }
    }
    let startsBeforeCommand = source.startCount
    var events: [[String: Any]] = []
    _ = channel.onListen(withArguments: nil) { payload in
      if let event = payload as? [String: Any] {
        events.append(event)
      }
    }
    failWrites.isOn = true
    var replies = 0
    var reply: Any?

    channel.handle(FlutterMethodCall(methodName: method, arguments: [
      "version": ActivityRecorderChannel.payloadVersion,
      "localSessionId": "write_failure_session",
      "activityType": "run",
    ])) { value in
      replies += 1
      reply = value
    }
    await recorder.pipeline.settle()

    XCTAssertEqual(replies, 1)
    XCTAssertEqual((reply as? FlutterError)?.code, ActivityRecorderChannel.errorStoreWrite)
    XCTAssertEqual(source.startCount, startsBeforeCommand)
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, initialStatus)
    let pointCount = await store.pointCount()
    XCTAssertEqual(pointCount, initialStatus == nil ? 0 : 1)
    XCTAssertEqual(events.compactMap { $0["type"] as? String }, [
      ActivityRecorderCoordinator.eventFailed
    ])
  }
}

@MainActor
final class ActivityRecordingRecoveryTests: XCTestCase {
  private func makeStore() -> ActiveActivityStore {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    return ActiveActivityStore(activeDirectory: directory)
  }

  /// A recorder on [store] driven by [source], stopped when the test ends.
  private func makeRecorder(
    _ store: ActiveActivityStore,
    manager: RecoveryLocationManager = RecoveryLocationManager(),
    source: FakeLiveLocationSource
  ) -> CoreLocationActivityRecorder {
    let recorder = CoreLocationActivityRecorder(store: store, manager: manager, locationSource: source)
    addTeardownBlock { await recorder.stopCollection() }
    return recorder
  }

  private func session(_ status: String = ActiveActivitySessionData.statusRecording)
    -> ActiveActivitySessionData {
    ActiveActivitySessionData(
      localSessionId: "existing_session",
      activityType: "ride",
      status: status,
      startedAt: IsoTime.format(Date().addingTimeInterval(-60)),
      connectionOrigin: "https://example.test",
      connectionProfileId: "profile_1"
    )
  }

  private func location(_ timestamp: Date, latitude: Double) -> CLLocation {
    CLLocation(
      coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: -8),
      altitude: 100,
      horizontalAccuracy: 5,
      verticalAccuracy: 5,
      timestamp: timestamp
    )
  }

  func testLiveRecoveryDoesNotStopOrRestartLocationUpdates() async throws {
    let store = makeStore()
    let original = session()
    try await store.saveSession(original)
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    let firstTime = Date()
    await source.deliver([location(firstTime, latitude: 41.1)], to: recorder)

    let recovered = try unwrapped(await recorder.recoverActiveSession())
    let again = try unwrapped(await recorder.recoverActiveSession())

    XCTAssertEqual(recovered.localSessionId, original.localSessionId)
    XCTAssertEqual(recovered.connectionProfileId, original.connectionProfileId)
    XCTAssertEqual(recovered.status, ActiveActivitySessionData.statusRecording)
    XCTAssertEqual(recovered.startedAt, original.startedAt)
    XCTAssertNil(recovered.resumedAt)
    XCTAssertEqual(again.resumedAt, recovered.resumedAt)
    XCTAssertEqual(source.startCount, 1)
    XCTAssertEqual(source.stopCount, 0)
    await source.deliver([location(firstTime.addingTimeInterval(1), latitude: 41.2)], to: recorder)
    let points = try await store.readPoints()
    XCTAssertEqual(points.count, 2)
    XCTAssertEqual(points.map { $0.segmentIndex }, [0, 0])
  }

  func testALocationStreamThatEndsByItselfFailsTheRecording() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    var events: [[String: Any]] = []
    recorder.pipeline.events.attach { payload in
      if let event = payload as? [String: Any] {
        events.append(event)
      }
    }
    defer { recorder.pipeline.events.detach() }
    let started = await recorder.startCollection()
    XCTAssertTrue(started)

    source.end()
    await recorder.pipeline.settle()

    // Like a lost permission: collection stops and the session is kept
    // failed, so a later `recover` brings it back paused.
    XCTAssertFalse(source.isRunning)
    let stored = await store.loadSession()
    XCTAssertEqual(stored?.status, ActiveActivitySessionData.statusFailed)
    XCTAssertEqual(events.map { $0["type"] as? String }, [ActivityRecorderCoordinator.eventFailed])
    XCTAssertEqual(
      events.first?["reason"] as? String, ActivityRecorderCoordinator.reasonLocationStreamFailed)
  }

  func testRestartUsesTheSameSessionAndOpensANewSegment() async throws {
    let store = makeStore()
    let original = session()
    try await store.saveSession(original)
    let firstSource = FakeLiveLocationSource()
    let first = makeRecorder(store, source: firstSource)
    let started = await first.startCollection()
    XCTAssertTrue(started)
    let firstTime = Date().addingTimeInterval(-1)
    await firstSource.deliver([location(firstTime, latitude: 41.1)], to: first)
    await first.stopCollection()

    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let recovered = try unwrapped(await recorder.recoverActiveSession())
    XCTAssertEqual(recovered.localSessionId, original.localSessionId)
    XCTAssertEqual(recovered.connectionProfileId, original.connectionProfileId)
    XCTAssertEqual(recovered.status, ActiveActivitySessionData.statusRecording)
    XCTAssertNotNil(recovered.resumedAt)
    XCTAssertEqual(source.startCount, 1)
    await source.deliver([location(Date(), latitude: 41.2)], to: recorder)
    let segments = try await store.readPoints().map { $0.segmentIndex }
    XCTAssertEqual(segments, [0, 1])
  }

  func testPausedAndFailedSessionsStayStoppedWithoutDroppingPoints() async throws {
    for status in [ActiveActivitySessionData.statusPaused, ActiveActivitySessionData.statusFailed] {
      let store = makeStore()
      try await store.saveSession(session(status))
      try await store.appendPoints([
        RecordedActivityPointData(
          timestamp: IsoTime.nowUtc(), latitude: 41.1, longitude: -8, segmentIndex: 0
        )
      ])
      let source = FakeLiveLocationSource()
      let recorder = makeRecorder(store, source: source)
      let recovered = try unwrapped(await recorder.recoverActiveSession())
      XCTAssertEqual(recovered.status, ActiveActivitySessionData.statusPaused)
      XCTAssertEqual(recovered.localSessionId, "existing_session")
      XCTAssertEqual(source.startCount, 0)
      let pointCount = await store.pointCount()
      XCTAssertEqual(pointCount, 1)
    }
  }

  func testRecoveryBeforeFirstFixKeepsRecording() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)

    let recovered = await recorder.recoverActiveSession()
    XCTAssertEqual(recovered?.status, ActiveActivitySessionData.statusRecording)
    let stored = await store.loadSession()
    XCTAssertEqual(stored?.localSessionId, "existing_session")
    XCTAssertEqual(source.startCount, 1)
    let pointCount = await store.pointCount()
    XCTAssertEqual(pointCount, 0)
  }

  func testRelaunchResumesARecordingAndReportsTheStoredSession() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    var changes: [String?] = []
    recorder.pipeline.onSessionChange = { changes.append($0?.status) }
    var changesBeforeRelaunched: Int?
    recorder.onRelaunched = {
      XCTAssertEqual($0?.localSessionId, "existing_session")
      changesBeforeRelaunched = changes.count
    }

    await recorder.resumeAfterRelaunch().value

    // Before the stored session is reported, so the Live Activity counted the
    // recording by then.
    XCTAssertEqual(changesBeforeRelaunched, 1)
    XCTAssertTrue(source.isRunning)
    XCTAssertTrue(recorder.isCollecting)
    // The recovered session's save, then the stored session for the Live
    // Activity.
    XCTAssertEqual(changes, [
      ActiveActivitySessionData.statusRecording, ActiveActivitySessionData.statusRecording,
    ])
  }

  func testRelaunchLeavesAManuallyPausedRecordingStopped() async throws {
    let store = makeStore()
    try await store.saveSession(session(ActiveActivitySessionData.statusPaused))
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    var changes: [String?] = []
    recorder.pipeline.onSessionChange = { changes.append($0?.status) }

    await recorder.resumeAfterRelaunch().value

    XCTAssertEqual(source.startCount, 0)
    XCTAssertEqual(changes, [ActiveActivitySessionData.statusPaused])
  }

  func testDeniedPermissionKeepsTheSessionPausedAndRecoverable() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let manager = RecoveryLocationManager()
    let source = FakeLiveLocationSource()
    manager.permission = .denied
    let recorder = makeRecorder(store, manager: manager, source: source)
    var events: [[String: Any]] = []
    recorder.pipeline.events.attach { payload in
      if let event = payload as? [String: Any] {
        events.append(event)
      }
    }
    defer { recorder.pipeline.events.detach() }

    let recovered = await recorder.recoverActiveSession()
    XCTAssertEqual(recovered?.status, ActiveActivitySessionData.statusPaused)
    let stored = await store.loadSession()
    XCTAssertEqual(stored?.localSessionId, "existing_session")
    XCTAssertEqual(stored?.status, ActiveActivitySessionData.statusPaused)
    XCTAssertEqual(source.startCount, 0)
    // Like the Android `SessionRecovery`, a recording that cannot reconnect
    // reports why.
    XCTAssertEqual(events.map { $0["type"] as? String }, [ActivityRecorderCoordinator.eventFailed])
    XCTAssertEqual(
      events.first?["reason"] as? String, ActivityRecorderCoordinator.reasonPermissionLost)
  }

  func testFailedRecoveryWriteDoesNotStartCollectionOrErasePoints() async throws {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    let store = ActiveActivityStore(activeDirectory: directory)
    try await store.saveSession(session())
    try await store.appendPoints([
      RecordedActivityPointData(
        timestamp: IsoTime.nowUtc(), latitude: 41.1, longitude: -8, segmentIndex: 0
      )
    ])
    let sessionFile = directory.appendingPathComponent("session.json")
    try FileManager.default.removeItem(at: sessionFile)
    try FileManager.default.createDirectory(at: sessionFile, withIntermediateDirectories: false)
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let recovered = await recorder.recoverActiveSession()
    XCTAssertEqual(recovered?.status, ActiveActivitySessionData.statusFailed)
    XCTAssertEqual(source.startCount, 0)
    let pointCount = await store.pointCount()
    XCTAssertEqual(pointCount, 1)
  }

  func testSegmentWriteFailureDoesNotAppendUncommittedPoints() async throws {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    let failWrites = TestSwitch(isOn: false)
    let store = ActiveActivityStore(activeDirectory: directory, sessionWriter: { data, url in
      if failWrites.isOn {
        throw CocoaError(.fileWriteOutOfSpace)
      }
      try data.write(to: url, options: .atomic)
    })
    try await store.saveSession(session())
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    let firstTime = Date()
    await source.deliver([location(firstTime, latitude: 41.1)], to: recorder)
    failWrites.isOn = true
    await source.deliver([location(firstTime.addingTimeInterval(31), latitude: 41.2)], to: recorder)
    let pointCount = await store.pointCount()
    XCTAssertEqual(pointCount, 1)
    let segment = await store.loadSession()?.currentSegmentIndex
    XCTAssertEqual(segment, 0)
    XCTAssertEqual(source.stopCount, 1)
  }

  private func millis(_ date: Date) -> Int64 {
    Int64(date.timeIntervalSince1970 * 1000)
  }

  private func fix(
    _ timestamp: Date,
    latitude: Double = 41.1,
    speed: CLLocationSpeed = 0,
    horizontalAccuracy: CLLocationAccuracy = 5
  ) -> CLLocation {
    CLLocation(
      coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: -8),
      altitude: 100,
      horizontalAccuracy: horizontalAccuracy,
      verticalAccuracy: 5,
      course: -1,
      speed: speed,
      timestamp: timestamp
    )
  }

  func testManualResumeWhileAutoPausedRestartsStillnessAndTimeAnnouncements() async throws {
    let store = makeStore()
    let start = Date()
    try await store.saveSession(ActiveActivitySessionData(
      localSessionId: "auto_session",
      activityType: "run",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: IsoTime.format(start),
      autoPauseEnabled: true,
      autoPauseDelaySeconds: 5
    ))
    let announcementSaved = await store.saveAnnouncementState(try XCTUnwrap(
      AnnouncementStateData.fromStartArguments([
        "languageTag": "en-US",
        "enabled": true,
        "intervalUnit": AnnouncementStateData.unitTime,
        "timeIntervalSeconds": 300,
      ])
    ))
    XCTAssertTrue(announcementSaved)
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    XCTAssertTrue(recorder.isTimeAnnouncementScheduled)

    await source.deliver([
      fix(start.addingTimeInterval(1), speed: 3),
      fix(start.addingTimeInterval(2)),
      fix(start.addingTimeInterval(8)),
    ], to: recorder)
    let autoPaused = try unwrapped(await store.loadSession())
    XCTAssertEqual(autoPaused.status, ActiveActivitySessionData.statusPaused)
    XCTAssertTrue(autoPaused.pausedAutomatically)
    XCTAssertFalse(recorder.isTimeAnnouncementScheduled)

    // What `ActivityRecorderChannel.handleResume` persists before resuming.
    let resumeTime = start.addingTimeInterval(20)
    try await store.saveSession(autoPaused.copyWith(
      status: ActiveActivitySessionData.statusRecording,
      resumedAt: .some(IsoTime.format(resumeTime)),
      pausedAt: .some(nil),
      pausedAutomatically: false
    ))
    let pointsBeforeResume = await store.pointCount()
    let resumed = await recorder.resumeCollection(nowMillis: millis(resumeTime))
    XCTAssertTrue(resumed)
    XCTAssertTrue(recorder.isTimeAnnouncementScheduled)

    // Still for 1 s since the resume: the movement seen before the
    // auto-pause must not count, or this fix would auto-pause again.
    await source.deliver([fix(start.addingTimeInterval(21))], to: recorder)

    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusRecording)
    let pointCount = await store.pointCount()
    XCTAssertEqual(pointCount, pointsBeforeResume + 1)
    let lastSegment = try await store.readPoints().last?.segmentIndex
    XCTAssertEqual(lastSegment, 1)
    XCTAssertEqual(source.startCount, 1)
  }

  func testRejectsFixesWithInvalidOrPoorAccuracy() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    let now = Date()

    await source.deliver([
      fix(now, horizontalAccuracy: -1),
      fix(now, horizontalAccuracy: 101),
    ], to: recorder)
    var pointCount = await store.pointCount()
    XCTAssertEqual(pointCount, 0)

    await source.deliver([fix(now, horizontalAccuracy: 100)], to: recorder)
    pointCount = await store.pointCount()
    XCTAssertEqual(pointCount, 1)
  }

  func testRejectsCachedFixesFromBeforeTheCollectionStarted() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    let now = Date()

    await source.deliver([
      fix(now.addingTimeInterval(-30), latitude: 40.0),
      fix(now, latitude: 41.1),
    ], to: recorder)

    let points = try await store.readPoints()
    XCTAssertEqual(points.map { $0.latitude }, [41.1])
  }

  func testFreshFixPolicy() {
    let start: Int64 = 1_000_000
    // Before the (re)start beyond the tolerance: a cached position.
    XCTAssertFalse(LocationFixPolicy.isFreshFix(
      timestampMillis: start - LocationFixPolicy.staleFixToleranceMillis - 1,
      nowMillis: start, collectionStartedAtMillis: start, isFirstFix: false
    ))
    XCTAssertTrue(LocationFixPolicy.isFreshFix(
      timestampMillis: start - LocationFixPolicy.staleFixToleranceMillis,
      nowMillis: start, collectionStartedAtMillis: start, isFirstFix: true
    ))
    // The first fix must also be recent; later ones may arrive late.
    let old = start + 1_000
    let now = old + LocationFixPolicy.maxFirstFixAgeMillis + 1
    XCTAssertFalse(LocationFixPolicy.isFreshFix(
      timestampMillis: old, nowMillis: now, collectionStartedAtMillis: start, isFirstFix: true
    ))
    XCTAssertTrue(LocationFixPolicy.isFreshFix(
      timestampMillis: old, nowMillis: now, collectionStartedAtMillis: start, isFirstFix: false
    ))
  }

  func testWhenInUseRecordsOnTheLiveUpdateStream() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let manager = RecoveryLocationManager()
    manager.permission = .authorizedWhenInUse
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, manager: manager, source: source)

    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    XCTAssertTrue(source.isRunning)
    await source.deliver([fix(Date())], to: recorder)
    let pointCount = await store.pointCount()
    XCTAssertEqual(pointCount, 1)
  }

  func testUndecidedPermissionAsksForWhenInUseOnly() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let manager = RecoveryLocationManager()
    manager.permission = .notDetermined
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, manager: manager, source: source)

    let started = await recorder.startCollection()
    XCTAssertFalse(started)

    // The background activity session keeps a recording going with the
    // screen locked under When In Use, so Always is never asked for.
    XCTAssertEqual(manager.whenInUseRequests, 1)
    XCTAssertEqual(manager.alwaysRequests, 0)
    XCTAssertFalse(source.isRunning)
  }

  func testApproximateLocationAsksForPreciseAndRecordsNothing() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let manager = RecoveryLocationManager()
    manager.permission = .authorizedWhenInUse
    manager.accuracy = .reducedAccuracy
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, manager: manager, source: source)
    var events: [[String: Any]] = []
    recorder.pipeline.events.attach { payload in
      if let event = payload as? [String: Any] {
        events.append(event)
      }
    }
    defer { recorder.pipeline.events.detach() }

    var started = await recorder.startCollection()
    XCTAssertFalse(started)
    // Asked once per launch; the user retries once the prompt is answered.
    started = await recorder.startCollection()
    XCTAssertFalse(started)

    XCTAssertEqual(manager.fullAccuracyRequests, 1)
    XCTAssertFalse(source.isRunning)
    XCTAssertEqual(
      events.compactMap { $0["reason"] as? String },
      Array(repeating: ActivityRecorderCoordinator.reasonPrecisionRequired, count: 2))
  }

  func testApproximateLocationKeepsARecoveredSessionPaused() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let manager = RecoveryLocationManager()
    manager.accuracy = .reducedAccuracy
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, manager: manager, source: source)

    let recovered = await recorder.recoverActiveSession()
    XCTAssertEqual(recovered?.status, ActiveActivitySessionData.statusPaused)
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusPaused)
    XCTAssertEqual(source.startCount, 0)
  }

  func testDowngradeToWhenInUseKeepsRecording() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let manager = RecoveryLocationManager()
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, manager: manager, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)

    manager.permission = .authorizedWhenInUse
    recorder.locationManagerDidChangeAuthorization(manager)
    await recorder.pipeline.settle()

    XCTAssertEqual(source.stopCount, 0)
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusRecording)
    await source.deliver([fix(Date())], to: recorder)
    let pointCount = await store.pointCount()
    XCTAssertEqual(pointCount, 1)
  }

  func testRevokedPermissionStopsTheStreamAndFailsTheSession() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let manager = RecoveryLocationManager()
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, manager: manager, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)

    manager.permission = .denied
    recorder.locationManagerDidChangeAuthorization(manager)
    await recorder.pipeline.settle()

    XCTAssertFalse(source.isRunning)
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusFailed)
  }

  func testTurningPreciseLocationOffStopsTheStreamAndFailsTheSession() async throws {
    let store = makeStore()
    try await store.saveSession(session())
    let manager = RecoveryLocationManager()
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, manager: manager, source: source)
    var events: [[String: Any]] = []
    recorder.pipeline.events.attach { payload in
      if let event = payload as? [String: Any] {
        events.append(event)
      }
    }
    defer { recorder.pipeline.events.detach() }
    let started = await recorder.startCollection()
    XCTAssertTrue(started)

    // Every approximate fix would fail the accuracy gate, leaving a
    // recording without a route.
    manager.accuracy = .reducedAccuracy
    recorder.locationManagerDidChangeAuthorization(manager)
    await recorder.pipeline.settle()

    XCTAssertFalse(source.isRunning)
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusFailed)
    XCTAssertEqual(
      events.compactMap { $0["reason"] as? String },
      [ActivityRecorderCoordinator.reasonPrecisionRequired])
  }

  func testDistanceFilterDropsNearbyFixesOnlyWithoutAutoPause() async throws {
    for autoPauseEnabled in [false, true] {
      let store = makeStore()
      try await store.saveSession(ActiveActivitySessionData(
        localSessionId: "filter_session",
        activityType: "run",
        status: ActiveActivitySessionData.statusRecording,
        startedAt: IsoTime.nowUtc(),
        autoPauseEnabled: autoPauseEnabled,
        autoPauseDelaySeconds: 60
      ))
      let source = FakeLiveLocationSource()
      let recorder = makeRecorder(store, source: source)
      let started = await recorder.startCollection()
      XCTAssertTrue(started)
      let now = Date()
      // ~1 m, then ~11 m north of the first fix.
      await source.deliver([
        fix(now, latitude: 41.1, speed: 3),
        fix(now.addingTimeInterval(1), latitude: 41.10001, speed: 3),
        fix(now.addingTimeInterval(2), latitude: 41.1001, speed: 3),
      ], to: recorder)
      let pointCount = await store.pointCount()
      XCTAssertEqual(pointCount, autoPauseEnabled ? 3 : 2)
      await recorder.stopCollection()
    }
  }

  func testStationaryUpdateAutoPausesWithoutFurtherFixes() async throws {
    let store = makeStore()
    try await store.saveSession(ActiveActivitySessionData(
      localSessionId: "stationary_session",
      activityType: "run",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: IsoTime.nowUtc(),
      autoPauseEnabled: true,
      autoPauseDelaySeconds: 1
    ))
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)

    await source.deliver([fix(Date())], isStationary: true, to: recorder)
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusRecording)
    try await Task.sleep(nanoseconds: 1_500_000_000)
    await recorder.pipeline.settle()

    let paused = try unwrapped(await store.loadSession())
    XCTAssertEqual(paused.status, ActiveActivitySessionData.statusPaused)
    XCTAssertTrue(paused.pausedAutomatically)
    XCTAssertTrue(source.isRunning)
  }

  private func autoPausingSession(delaySeconds: Int) -> ActiveActivitySessionData {
    ActiveActivitySessionData(
      localSessionId: "stationary_session",
      activityType: "run",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: IsoTime.nowUtc(),
      autoPauseEnabled: true,
      autoPauseDelaySeconds: delaySeconds
    )
  }

  func testMovingFixAfterAnOverdueStationaryPauseAutoPausesFirst() async throws {
    let store = makeStore()
    try await store.saveSession(autoPausingSession(delaySeconds: 60))
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    let start = Date()
    await source.deliver([fix(start)], isStationary: true, to: recorder)

    // The app slept through the scheduled pause; movement wakes it later.
    await source.deliver([fix(start.addingTimeInterval(120), latitude: 41.2, speed: 3)], to: recorder)

    let paused = try unwrapped(await store.loadSession())
    XCTAssertEqual(paused.status, ActiveActivitySessionData.statusPaused)
    XCTAssertTrue(paused.pausedAutomatically)
    // Back-dated to the last movement: the collection start.
    let pausedAtMillis = try XCTUnwrap(IsoTime.toEpochMillis(paused.pausedAt))
    XCTAssertLessThan(pausedAtMillis, millis(start.addingTimeInterval(60)))
    let pointCount = await store.pointCount()
    XCTAssertEqual(pointCount, 1)
  }

  func testManualResumeWhileStationaryAutoPausesAgain() async throws {
    let store = makeStore()
    try await store.saveSession(autoPausingSession(delaySeconds: 1))
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    await source.deliver([fix(Date())], isStationary: true, to: recorder)
    try await Task.sleep(nanoseconds: 1_500_000_000)
    await recorder.pipeline.settle()
    let autoPaused = try unwrapped(await store.loadSession())
    XCTAssertTrue(autoPaused.pausedAutomatically)

    // What `ActivityRecorderChannel.handleResume` does; no update follows
    // while the device stays still.
    let resumeTime = Date()
    try await store.saveSession(autoPaused.copyWith(
      status: ActiveActivitySessionData.statusRecording,
      resumedAt: .some(IsoTime.format(resumeTime)),
      pausedAt: .some(nil),
      pausedAutomatically: false
    ))
    let resumed = await recorder.resumeCollection(nowMillis: millis(resumeTime))
    XCTAssertTrue(resumed)
    try await Task.sleep(nanoseconds: 1_500_000_000)
    await recorder.pipeline.settle()

    let pausedAgain = try unwrapped(await store.loadSession())
    XCTAssertEqual(pausedAgain.status, ActiveActivitySessionData.statusPaused)
    XCTAssertTrue(pausedAgain.pausedAutomatically)
  }

  func testAFailureWhilePausedAndItsRecoveryKeepTheStartOfThePause() async throws {
    let store = makeStore()
    let pausedAt = IsoTime.format(Date().addingTimeInterval(-30))
    try await store.saveSession(
      session(ActiveActivitySessionData.statusPaused)
        .copyWith(pausedAt: .some(pausedAt), pausedAutomatically: true, pauses: []))
    let recorder = makeRecorder(store, source: FakeLiveLocationSource())

    await recorder.persistFailure()
    let failed = try unwrapped(await store.loadSession())
    XCTAssertEqual(failed.status, ActiveActivitySessionData.statusFailed)
    XCTAssertEqual(failed.pausedAt, pausedAt)
    let recovered = await recorder.recoverActiveSession()

    XCTAssertEqual(recovered?.status, ActiveActivitySessionData.statusPaused)
    XCTAssertEqual(recovered?.pausedAt, pausedAt)
    // Nothing watches for movement any more, so it is not an auto-pause.
    XCTAssertEqual(recovered?.pausedAutomatically, false)
    let stored = await store.loadSession()
    XCTAssertEqual(stored?.pausedAutomatically, false)
  }

  func testAnAutomaticPauseThatCannotReconnectBecomesAManualOneFromItsFirstStart() async throws {
    let store = makeStore()
    let pausedAt = IsoTime.format(Date().addingTimeInterval(-30))
    try await store.saveSession(
      session(ActiveActivitySessionData.statusPaused)
        .copyWith(pausedAt: .some(pausedAt), pausedAutomatically: true, pauses: []))
    let manager = RecoveryLocationManager()
    manager.permission = .denied
    let recorder = makeRecorder(store, manager: manager, source: FakeLiveLocationSource())

    let recovered = await recorder.recoverActiveSession()

    XCTAssertEqual(recovered?.status, ActiveActivitySessionData.statusPaused)
    XCTAssertEqual(recovered?.pausedAt, pausedAt)
    XCTAssertEqual(recovered?.pausedAutomatically, false)
    let stored = await store.loadSession()
    XCTAssertEqual(stored?.pausedAt, pausedAt)
    XCTAssertEqual(stored?.pausedAutomatically, false)
  }

  func testAnAutomaticPauseIsStoredOnceMovementEndsIt() async throws {
    let store = makeStore()
    let start = Date()
    try await store.saveSession(autoPausingSession(delaySeconds: 2).copyWith(pauses: []))
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    await source.deliver((0...6).map { fix(start.addingTimeInterval(Double($0))) }, to: recorder)
    let paused = try unwrapped(await store.loadSession())
    XCTAssertTrue(paused.pausedAutomatically)
    XCTAssertEqual(paused.pauses, [])

    await source.deliver((7...10).map {
      fix(start.addingTimeInterval(Double($0)), latitude: 41.1 + Double($0) * 0.00003, speed: 3)
    }, to: recorder)

    let resumed = try unwrapped(await store.loadSession())
    XCTAssertEqual(resumed.status, ActiveActivitySessionData.statusRecording)
    XCTAssertEqual(resumed.pauses, [
      RecordingPauseData(start: try XCTUnwrap(paused.pausedAt), end: try XCTUnwrap(resumed.resumedAt))
    ])
  }

  func testMovingUpdateCancelsTheStationaryAutoPause() async throws {
    let store = makeStore()
    try await store.saveSession(ActiveActivitySessionData(
      localSessionId: "stationary_session",
      activityType: "run",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: IsoTime.nowUtc(),
      autoPauseEnabled: true,
      autoPauseDelaySeconds: 1
    ))
    let source = FakeLiveLocationSource()
    let recorder = makeRecorder(store, source: source)
    let started = await recorder.startCollection()
    XCTAssertTrue(started)

    await source.deliver([fix(Date())], isStationary: true, to: recorder)
    await source.deliver([fix(Date(), latitude: 41.2, speed: 3)], to: recorder)
    try await Task.sleep(nanoseconds: 1_500_000_000)
    await recorder.pipeline.settle()

    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusRecording)
  }
}

/// Grants precise location access without touching Core Location, and counts
/// the authorization requests the recorder makes.
final class RecoveryLocationManager: CLLocationManager {
  var permission = CLAuthorizationStatus.authorizedAlways
  var accuracy = CLAccuracyAuthorization.fullAccuracy
  private(set) var whenInUseRequests = 0
  private(set) var alwaysRequests = 0
  private(set) var fullAccuracyRequests = 0

  override var authorizationStatus: CLAuthorizationStatus { permission }
  override var accuracyAuthorization: CLAccuracyAuthorization { accuracy }
  override func requestWhenInUseAuthorization() { whenInUseRequests += 1 }
  override func requestAlwaysAuthorization() { alwaysRequests += 1 }
  override func requestTemporaryFullAccuracyAuthorization(withPurposeKey purposeKey: String) {
    fullAccuracyRequests += 1
  }
}

/// Live location stream the tests push fixes through.
@MainActor
final class FakeLiveLocationSource: LiveLocationSource {
  private(set) var startCount = 0
  private(set) var stopCount = 0
  private var onUpdate: (@MainActor (LiveLocationUpdate) -> Void)?
  private var onEnd: (@MainActor () -> Void)?

  var isRunning: Bool { onUpdate != nil }

  func start(
    onUpdate: @escaping @MainActor (LiveLocationUpdate) -> Void,
    onEnd: @escaping @MainActor () -> Void
  ) {
    guard self.onUpdate == nil else { return }
    startCount += 1
    self.onUpdate = onUpdate
    self.onEnd = onEnd
  }

  func stop() {
    guard onUpdate != nil else { return }
    stopCount += 1
    onUpdate = nil
    onEnd = nil
  }

  /// Ends the stream by itself, as Core Location can.
  func end() {
    let onEnd = self.onEnd
    onUpdate = nil
    self.onEnd = nil
    onEnd?()
  }

  /// Delivers [locations] like the stream does, queueing each on the
  /// recorder's pipeline, without waiting for them to be handled.
  func deliver(_ locations: [CLLocation], isStationary: Bool = false) {
    for location in locations {
      onUpdate?(LiveLocationUpdate(location: location, isStationary: isStationary))
    }
  }

  /// Delivers [locations] and waits until [recorder] has handled them.
  func deliver(
    _ locations: [CLLocation],
    isStationary: Bool = false,
    to recorder: CoreLocationActivityRecorder
  ) async {
    deliver(locations, isStationary: isStationary)
    await recorder.pipeline.settle()
  }
}

extension ActivityRecorderPipeline {
  /// Waits until every operation enqueued so far has run.
  func settle() async {
    await enqueue {}.value
  }
}

/// A flag the tests flip while the store's actor reads it.
final class TestSwitch: Sendable {
  private let state: OSAllocatedUnfairLock<Bool>

  init(isOn: Bool) {
    state = OSAllocatedUnfairLock(initialState: isOn)
  }

  var isOn: Bool {
    get { state.withLock { $0 } }
    set { state.withLock { $0 = newValue } }
  }
}

/// `XCTUnwrap` for a value read with `await`, which its autoclosure cannot
/// take.
func unwrapped<T>(
  _ value: T?,
  file: StaticString = #filePath,
  line: UInt = #line
) throws -> T {
  return try XCTUnwrap(value, file: file, line: line)
}

/// Fails unless [body] throws.
@MainActor
func assertThrows(
  file: StaticString = #filePath,
  line: UInt = #line,
  _ body: () async throws -> Void
) async {
  do {
    try await body()
    XCTFail("Expected an error", file: file, line: line)
  } catch {}
}

/// Unit tests for the native activity-recorder serialization models.
///
/// These models are the durability contract between the iOS background
/// recorder and the Dart side: points and sessions are persisted as JSON and
/// later drained/recovered. A regression here would silently corrupt or drop a
/// user's recorded activity, so the round-trip and validation behavior is
/// locked down here. The JSON keys must stay compatible with the Dart models
/// in `lib/features/activity/models/` and the Android mirror.
final class ActiveRecordingModelsTests: XCTestCase {

  // MARK: - ActiveActivitySessionData

  func testSessionRoundTripsThroughMapPreservingEveryField() {
    let session = ActiveActivitySessionData(
      localSessionId: "activity_123",
      activityType: "run",
      status: ActiveActivitySessionData.statusPaused,
      startedAt: "2026-07-15T10:00:00.000Z",
      connectionOrigin: "https://example.test",
      connectionProfileId: "42",
      resumedAt: "2026-07-15T10:05:00.000Z",
      pausedAt: "2026-07-15T10:10:00.000Z",
      endedAt: "2026-07-15T10:20:00.000Z",
      elapsedDurationSeconds: 600,
      currentSegmentIndex: 3,
      autoPauseEnabled: true,
      autoPauseDelaySeconds: 15,
      pausedAutomatically: true,
      pauses: [RecordingPauseData(start: "2026-07-15T10:03:00.000Z", end: "2026-07-15T10:05:00.000Z")]
    )

    let decoded = ActiveActivitySessionData.fromJson(session.toMap())

    XCTAssertEqual(decoded?.localSessionId, "activity_123")
    XCTAssertEqual(decoded?.activityType, "run")
    XCTAssertEqual(decoded?.status, ActiveActivitySessionData.statusPaused)
    XCTAssertEqual(decoded?.startedAt, "2026-07-15T10:00:00.000Z")
    XCTAssertEqual(decoded?.connectionOrigin, "https://example.test")
    XCTAssertEqual(decoded?.connectionProfileId, "42")
    XCTAssertEqual(decoded?.resumedAt, "2026-07-15T10:05:00.000Z")
    XCTAssertEqual(decoded?.pausedAt, "2026-07-15T10:10:00.000Z")
    XCTAssertEqual(decoded?.endedAt, "2026-07-15T10:20:00.000Z")
    XCTAssertEqual(decoded?.elapsedDurationSeconds, 600)
    XCTAssertEqual(decoded?.currentSegmentIndex, 3)
    XCTAssertEqual(decoded?.autoPauseEnabled, true)
    XCTAssertEqual(decoded?.autoPauseDelaySeconds, 15)
    XCTAssertEqual(decoded?.pausedAutomatically, true)
    XCTAssertEqual(decoded?.pauses, session.pauses)
    XCTAssertEqual(
      decoded?.schemaVersion, ActiveActivitySessionData.schemaVersionValue)
  }

  func testSessionOmitsNilOptionalFieldsFromMap() {
    let session = ActiveActivitySessionData(
      localSessionId: "activity_1",
      activityType: "ride",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: "2026-07-15T10:00:00.000Z"
    )

    let map = session.toMap()

    XCTAssertNil(map["connectionOrigin"])
    XCTAssertNil(map["connectionProfileId"])
    XCTAssertNil(map["resumedAt"])
    XCTAssertNil(map["pausedAt"])
    XCTAssertNil(map["endedAt"])
    // Unknown, which is not the same as none.
    XCTAssertNil(map["pauses"])
    XCTAssertNil(ActiveActivitySessionData.fromJson(map)?.pauses)
    XCTAssertEqual(ActiveActivitySessionData.fromJson(session.copyWith(pauses: []).toMap())?.pauses, [])
    XCTAssertEqual(
      map["schemaVersion"] as? Int, ActiveActivitySessionData.schemaVersionValue)
  }

  func testAPauseWithoutTwoValidTimesIsSkipped() {
    let valid = ["start": "2026-07-15T10:03:00.000Z", "end": "2026-07-15T10:05:00.000Z"]
    let entries: [Any] = [
      ["start": "2026-07-15T10:03:00.000Z"], 7, ["start": "x", "end": "2026-07-15T10:05:00.000Z"], valid,
    ]

    XCTAssertEqual(
      RecordingPauseData.list(from: entries),
      [RecordingPauseData(start: "2026-07-15T10:03:00.000Z", end: "2026-07-15T10:05:00.000Z")])
    XCTAssertNil(RecordingPauseData.list(from: "none"))
  }

  func testSessionToJsonStringIsParseableBack() {
    let session = ActiveActivitySessionData(
      localSessionId: "activity_1",
      activityType: "walk",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: "2026-07-15T10:00:00.000Z"
    )

    guard
      let json = session.toJsonString(),
      let data = json.data(using: .utf8),
      let object = try? JSONSerialization.jsonObject(with: data)
        as? [String: Any]
    else {
      return XCTFail("session did not serialize to a JSON object")
    }

    XCTAssertEqual(
      ActiveActivitySessionData.fromJson(object)?.localSessionId, "activity_1")
  }

  func testSessionFromJsonReturnsNilWhenLocalSessionIdMissing() {
    let json: [String: Any] = [
      "activityType": "run",
      "status": ActiveActivitySessionData.statusRecording,
      "startedAt": "2026-07-15T10:00:00.000Z",
    ]

    XCTAssertNil(ActiveActivitySessionData.fromJson(json))
  }

  func testSessionFromJsonReturnsNilWhenStartedAtMissing() {
    let json: [String: Any] = [
      "localSessionId": "activity_1",
      "activityType": "run",
    ]

    XCTAssertNil(ActiveActivitySessionData.fromJson(json))
  }

  func testSessionFromJsonDefaultsStatusToFailedWhenAbsent() {
    let json: [String: Any] = [
      "localSessionId": "activity_1",
      "startedAt": "2026-07-15T10:00:00.000Z",
    ]

    XCTAssertEqual(
      ActiveActivitySessionData.fromJson(json)?.status,
      ActiveActivitySessionData.statusFailed)
  }

  func testSessionIsActiveOnlyWhileRecordingOrPaused() {
    func session(_ status: String) -> ActiveActivitySessionData {
      ActiveActivitySessionData(
        localSessionId: "activity_1",
        activityType: "run",
        status: status,
        startedAt: "2026-07-15T10:00:00.000Z"
      )
    }

    XCTAssertTrue(session(ActiveActivitySessionData.statusRecording).isActive)
    XCTAssertTrue(session(ActiveActivitySessionData.statusPaused).isActive)
    XCTAssertFalse(session(ActiveActivitySessionData.statusCompleted).isActive)
    XCTAssertFalse(session(ActiveActivitySessionData.statusFailed).isActive)
  }

  func testSessionRequiresLocationMonitoringWhileRecordingOrAutomaticallyPaused() {
    func session(
      _ status: String,
      pausedAutomatically: Bool = false
    ) -> ActiveActivitySessionData {
      ActiveActivitySessionData(
        localSessionId: "activity_1",
        activityType: "run",
        status: status,
        startedAt: "2026-07-15T10:00:00.000Z",
        pausedAutomatically: pausedAutomatically
      )
    }

    XCTAssertTrue(
      session(ActiveActivitySessionData.statusRecording).requiresLocationMonitoring)
    XCTAssertTrue(
      session(
        ActiveActivitySessionData.statusPaused,
        pausedAutomatically: true
      ).requiresLocationMonitoring)
    XCTAssertFalse(
      session(ActiveActivitySessionData.statusPaused).requiresLocationMonitoring)
    XCTAssertFalse(
      session(
        ActiveActivitySessionData.statusCompleted,
        pausedAutomatically: true
      ).requiresLocationMonitoring)
  }

  func testCopyWithOverridesOnlyProvidedFields() {
    let base = ActiveActivitySessionData(
      localSessionId: "activity_1",
      activityType: "run",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: "2026-07-15T10:00:00.000Z",
      elapsedDurationSeconds: 10
    )

    let updated = base.copyWith(
      status: ActiveActivitySessionData.statusPaused,
      elapsedDurationSeconds: 20
    )

    XCTAssertEqual(updated.status, ActiveActivitySessionData.statusPaused)
    XCTAssertEqual(updated.elapsedDurationSeconds, 20)
    XCTAssertEqual(updated.localSessionId, "activity_1")
    XCTAssertEqual(updated.activityType, "run")
    XCTAssertEqual(updated.startedAt, "2026-07-15T10:00:00.000Z")
  }

  func testSessionTimingKeepsPausedElapsedTimeFrozen() {
    let session = ActiveActivitySessionData(
      localSessionId: "activity_1",
      activityType: "run",
      status: ActiveActivitySessionData.statusPaused,
      startedAt: "2026-07-15T10:00:00.000Z",
      resumedAt: "2026-07-15T10:05:00.000Z",
      elapsedDurationSeconds: 300
    )

    let elapsedSeconds = SessionTiming.elapsedSeconds(
      session,
      referenceMillis: IsoTime.toEpochMillis("2026-07-15T11:00:00.000Z")!
    )

    XCTAssertEqual(elapsedSeconds, 300)
  }

  func testSessionTimingAddsOnlyTheCurrentResumedSegment() {
    let session = ActiveActivitySessionData(
      localSessionId: "activity_1",
      activityType: "run",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: "2026-07-15T10:00:00.000Z",
      resumedAt: "2026-07-15T10:10:00.000Z",
      elapsedDurationSeconds: 300
    )

    let elapsedSeconds = SessionTiming.elapsedSeconds(
      session,
      referenceMillis: IsoTime.toEpochMillis("2026-07-15T10:12:00.000Z")!
    )

    XCTAssertEqual(elapsedSeconds, 420)
  }

  func testInterruptedRecoveryKeepsIdentityAndExcludesUnrecordedTime() {
    let session = ActiveActivitySessionData(
      localSessionId: "activity_1",
      activityType: "run",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: "2026-07-15T10:00:00.000Z",
      connectionOrigin: "https://example.test",
      connectionProfileId: "profile_1",
      resumedAt: "2026-07-15T10:10:00.000Z",
      elapsedDurationSeconds: 300,
      currentSegmentIndex: 3
    )
    let nowMillis = IsoTime.toEpochMillis("2026-07-15T10:20:00.000Z")!
    let recovered = SessionTiming.afterInterruption(
      session,
      lastPointMillis: IsoTime.toEpochMillis("2026-07-15T10:12:00.000Z"),
      nowMillis: nowMillis
    )

    XCTAssertEqual(recovered.localSessionId, session.localSessionId)
    XCTAssertEqual(recovered.connectionOrigin, session.connectionOrigin)
    XCTAssertEqual(recovered.connectionProfileId, session.connectionProfileId)
    XCTAssertEqual(recovered.currentSegmentIndex, 3)
    XCTAssertEqual(recovered.resumedAt, "2026-07-15T10:20:00.000Z")
    XCTAssertEqual(recovered.elapsedDurationSeconds, 420)
    XCTAssertEqual(SessionTiming.elapsedSeconds(recovered, referenceMillis: nowMillis + 10_000), 430)
  }

  func testInterruptedRecoveryWithoutPointsDoesNotInventElapsedTime() {
    let session = ActiveActivitySessionData(
      localSessionId: "activity_1",
      activityType: "run",
      status: ActiveActivitySessionData.statusRecording,
      startedAt: "2026-07-15T10:00:00.000Z"
    )
    let recovered = SessionTiming.afterInterruption(
      session,
      lastPointMillis: nil,
      nowMillis: IsoTime.toEpochMillis("2026-07-15T11:00:00.000Z")!
    )

    XCTAssertEqual(recovered.elapsedDurationSeconds, 0)
    XCTAssertEqual(recovered.status, ActiveActivitySessionData.statusRecording)
  }

  func testRecoveryDoesNotResumePausedFailedOrCompletedSessions() {
    let nowMillis = IsoTime.toEpochMillis("2026-07-15T11:00:00.000Z")!
    for status in [
      ActiveActivitySessionData.statusPaused,
      ActiveActivitySessionData.statusFailed,
      ActiveActivitySessionData.statusCompleted,
    ] {
      let session = ActiveActivitySessionData(
        localSessionId: "activity_1",
        activityType: "run",
        status: status,
        startedAt: "2026-07-15T10:00:00.000Z",
        elapsedDurationSeconds: 120
      )
      let recovered = SessionTiming.afterInterruption(
        session,
        lastPointMillis: nil,
        nowMillis: nowMillis
      )
      XCTAssertEqual(recovered.status, status)
      XCTAssertEqual(recovered.elapsedDurationSeconds, 120)
      XCTAssertEqual(SessionTiming.elapsedSeconds(session, referenceMillis: nowMillis), 120)
    }
  }

  // MARK: - RecordedActivityPointData

  func testPointRoundTripsThroughMapPreservingEveryField() {
    let point = RecordedActivityPointData(
      timestamp: "2026-07-15T10:00:01.000Z",
      latitude: 38.7223,
      longitude: -9.1393,
      segmentIndex: 2,
      elevationMeters: 100.5,
      horizontalAccuracyMeters: 4,
      verticalAccuracyMeters: 6,
      headingDegrees: 180,
      headingAccuracyDegrees: 5,
      speedMetersPerSecond: 3.2,
      speedAccuracyMetersPerSecond: 0.5
    )

    let decoded = RecordedActivityPointData.fromJson(point.toMap())

    XCTAssertEqual(decoded?.timestamp, "2026-07-15T10:00:01.000Z")
    XCTAssertEqual(decoded?.latitude, 38.7223)
    XCTAssertEqual(decoded?.longitude, -9.1393)
    XCTAssertEqual(decoded?.segmentIndex, 2)
    XCTAssertEqual(decoded?.elevationMeters, 100.5)
    XCTAssertEqual(decoded?.horizontalAccuracyMeters, 4)
    XCTAssertEqual(decoded?.speedMetersPerSecond, 3.2)
    XCTAssertEqual(decoded?.speedAccuracyMetersPerSecond, 0.5)
  }

  func testPointUsesShortKeysMatchingTheDartParser() {
    let point = RecordedActivityPointData(
      timestamp: "2026-07-15T10:00:01.000Z",
      latitude: 1,
      longitude: 2,
      segmentIndex: 0,
      elevationMeters: 3
    )

    let map = point.toMap()

    XCTAssertEqual(map["t"] as? String, "2026-07-15T10:00:01.000Z")
    XCTAssertEqual(map["lat"] as? Double, 1)
    XCTAssertEqual(map["lon"] as? Double, 2)
    XCTAssertEqual(map["seg"] as? Int, 0)
    XCTAssertEqual(map["ele"] as? Double, 3)
    XCTAssertNil(map["spd"])
  }

  func testPointFromJsonReturnsNilWhenCoordinatesMissing() {
    XCTAssertNil(
      RecordedActivityPointData.fromJson(["t": "2026-07-15T10:00:01.000Z"]))
  }

  func testPointFromJsonReturnsNilForOutOfRangeCoordinates() {
    XCTAssertNil(
      RecordedActivityPointData.fromJson([
        "t": "2026-07-15T10:00:01.000Z", "lat": 91.0, "lon": 0.0,
      ]))
    XCTAssertNil(
      RecordedActivityPointData.fromJson([
        "t": "2026-07-15T10:00:01.000Z", "lat": 0.0, "lon": -181.0,
      ]))
  }

  func testTryParseLineSkipsBlankAndMalformedLines() {
    XCTAssertNil(RecordedActivityPointData.tryParseLine(""))
    XCTAssertNil(RecordedActivityPointData.tryParseLine("   "))
    XCTAssertNil(RecordedActivityPointData.tryParseLine("not json"))
    XCTAssertNil(RecordedActivityPointData.tryParseLine("{\"t\":\"x\"}"))
  }

  func testTryParseLineParsesAValidStoredLine() {
    guard
      let line = RecordedActivityPointData(
        timestamp: "2026-07-15T10:00:01.000Z",
        latitude: 10,
        longitude: 20,
        segmentIndex: 1
      ).toJsonLine()
    else {
      return XCTFail("point did not serialize to a JSON line")
    }

    let parsed = RecordedActivityPointData.tryParseLine(line)

    XCTAssertEqual(parsed?.latitude, 10)
    XCTAssertEqual(parsed?.longitude, 20)
    XCTAssertEqual(parsed?.segmentIndex, 1)
  }

  // MARK: - IsoTime

  func testIsoTimeFormatsUtcWithTrailingZ() {
    // 2026-07-15T10:00:00Z == 1_784_109_600 seconds since epoch.
    let formatted = IsoTime.format(Date(timeIntervalSince1970: 1_784_109_600))

    XCTAssertEqual(formatted, "2026-07-15T10:00:00.000Z")
  }

  func testIsoTimeParsesUtcToEpochMillisAtSecondPrecision() {
    XCTAssertEqual(
      IsoTime.toEpochMillis("2026-07-15T10:00:00.000Z"), 1_784_109_600_000)
  }

  func testIsoTimeRoundTripsAtSecondPrecision() {
    let original = "2026-07-15T10:00:00.000Z"

    guard let millis = IsoTime.toEpochMillis(original) else {
      return XCTFail("timestamp did not parse")
    }
    let formatted = IsoTime.format(
      Date(timeIntervalSince1970: Double(millis) / 1000.0))

    XCTAssertEqual(formatted, original)
  }

  func testIsoTimeReturnsNilForNilOrMalformedInput() {
    XCTAssertNil(IsoTime.toEpochMillis(nil))
    XCTAssertNil(IsoTime.toEpochMillis(""))
    XCTAssertNil(IsoTime.toEpochMillis("not-a-timestamp"))
  }

  // MARK: - JsonScalar

  func testJsonScalarParsesIntsAndDoublesLeniently() {
    XCTAssertEqual(JsonScalar.int(5), 5)
    XCTAssertEqual(JsonScalar.int(NSNumber(value: 7)), 7)
    XCTAssertEqual(JsonScalar.int(3.9), 3)
    XCTAssertNil(JsonScalar.int("x"))

    XCTAssertEqual(JsonScalar.double(2.5), 2.5)
    XCTAssertEqual(JsonScalar.double(4), 4.0)
    XCTAssertNil(JsonScalar.double("x"))
  }
}
