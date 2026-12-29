import CoreLocation
import Flutter
import XCTest
import os

@testable import Runner

/// The ordering and threading guarantees of the recorder pipeline: every
/// recorder operation runs one at a time, in the order it was issued, and the
/// store's file work stays off the main thread.
@MainActor
final class ActivityRecorderPipelineTests: XCTestCase {
  private func makeDirectory() -> URL {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    return directory
  }

  private func recordingSession(
    status: String = ActiveActivitySessionData.statusRecording
  ) -> ActiveActivitySessionData {
    ActiveActivitySessionData(
      localSessionId: "pipeline_session",
      activityType: "run",
      status: status,
      startedAt: IsoTime.format(Date().addingTimeInterval(-60))
    )
  }

  private func fix(_ timestamp: Date, latitude: Double, speed: Double = -1) -> CLLocation {
    CLLocation(
      coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: -8),
      altitude: 100,
      horizontalAccuracy: 5,
      verticalAccuracy: 5,
      course: -1,
      speed: speed,
      timestamp: timestamp
    )
  }

  /// A recorder on [store] fed by [source], and its channel, whose events
  /// go to [onEvent].
  private func makeRecorder(
    _ store: ActiveActivityStore,
    source: FakeLiveLocationSource,
    heartRateMonitor: HealthKitHeartRateMonitor? = nil,
    onEvent: @escaping ([String: Any]) -> Void
  ) -> (CoreLocationActivityRecorder, ActivityRecorderChannel) {
    let recorder = CoreLocationActivityRecorder(
      store: store, manager: RecoveryLocationManager(), locationSource: source,
      heartRateMonitor: heartRateMonitor
    )
    let channel = ActivityRecorderChannel(store: store, recorder: recorder)
    _ = channel.onListen(withArguments: nil) { payload in
      if let event = payload as? [String: Any] {
        onEvent(event)
      }
    }
    addTeardownBlock { @MainActor in
      await recorder.stopCollection()
      _ = channel.onCancel(withArguments: nil)
    }
    return (recorder, channel)
  }

  func testPauseIssuedWhileAFixIsStoredTakesEffectAfterThatFix() async throws {
    let store = ActiveActivityStore(activeDirectory: makeDirectory())
    try await store.saveSession(recordingSession())
    let source = FakeLiveLocationSource()
    var events: [String] = []
    let (recorder, channel) = makeRecorder(store, source: source) { event in
      events.append(event["type"] as? String ?? "")
    }
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    let firstTime = Date()
    await source.deliver([fix(firstTime, latitude: 41.1)], to: recorder)
    var pauseReply: Any? = "pending"
    // The gap below opens segment 1, whose index is saved before its point
    // is appended: Dart pauses right then, while the fix is being stored.
    recorder.pipeline.onSessionChange = { session in
      guard session?.status == ActiveActivitySessionData.statusRecording,
            session?.currentSegmentIndex == 1 else {
        return
      }
      channel.handle(FlutterMethodCall(
        methodName: ActivityRecorderChannel.methodPause, arguments: nil
      )) { pauseReply = $0 }
    }

    await source.deliver([fix(firstTime.addingTimeInterval(31), latitude: 41.2)], to: recorder)
    // The fix has been handled, so the pause it enqueued is now queued too.
    await recorder.pipeline.settle()

    XCTAssertNil(pauseReply)
    XCTAssertEqual(events, [
      ActivityRecorderCoordinator.eventPointBatchAvailable,
      ActivityRecorderCoordinator.eventPointBatchAvailable,
      ActivityRecorderCoordinator.eventPaused,
    ])
    let pointCount = await store.pointCount()
    XCTAssertEqual(pointCount, 2)
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusPaused)
  }

  func testPointEventIsEmittedOnlyOnceThePointIsStored() async throws {
    let directory = makeDirectory()
    let store = ActiveActivityStore(activeDirectory: directory)
    try await store.saveSession(recordingSession())
    let source = FakeLiveLocationSource()
    let pointsFile = directory.appendingPathComponent("points.jsonl")
    var storedLinesAtEvent: [Int] = []
    var offsets: [Int] = []
    let (recorder, _) = makeRecorder(store, source: source) { event in
      guard event["type"] as? String == ActivityRecorderCoordinator.eventPointBatchAvailable else {
        return
      }
      offsets.append(event["pointOffset"] as? Int ?? -1)
      let content = (try? String(contentsOf: pointsFile, encoding: .utf8)) ?? ""
      storedLinesAtEvent.append(content.split(separator: "\n").count)
    }
    var storedLinesAtPoint: [Int] = []
    recorder.pipeline.onPointStored = { _ in
      let content = (try? String(contentsOf: pointsFile, encoding: .utf8)) ?? ""
      storedLinesAtPoint.append(content.split(separator: "\n").count)
    }
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    let now = Date()

    await source.deliver([
      fix(now, latitude: 41.1),
      fix(now.addingTimeInterval(1), latitude: 41.2),
      fix(now.addingTimeInterval(2), latitude: 41.3),
    ], to: recorder)

    XCTAssertEqual(offsets, [0, 1, 2])
    XCTAssertEqual(storedLinesAtEvent, [1, 2, 3])
    XCTAssertEqual(storedLinesAtPoint, [1, 2, 3])
  }

  func testAHealthKitReadingIsReportedOnceStoredAndOnlyWhileRecording() async throws {
    let store = ActiveActivityStore(activeDirectory: makeDirectory())
    let session = recordingSession()
    try await store.saveSession(session)
    let monitor = HealthKitHeartRateMonitor()
    var events: [[String: Any]] = []
    let (recorder, _) = makeRecorder(
      store, source: FakeLiveLocationSource(), heartRateMonitor: monitor
    ) { events.append($0) }
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    let date = Date(timeIntervalSince1970: 1_800_000_000)

    monitor.onSample?(142, date)
    await recorder.pipeline.settle()

    let stored = try await store.readSensorSamples(localSessionId: session.localSessionId)
    XCTAssertEqual(stored.count, 1)
    XCTAssertEqual(events.count, 1)
    let event = try XCTUnwrap(events.first)
    XCTAssertEqual(event["type"] as? String, "sensorReading")
    XCTAssertEqual(event["localSessionId"] as? String, session.localSessionId)
    XCTAssertEqual(
      RecordedSensorSampleData.fromJson(try XCTUnwrap(event["sample"] as? [String: Any])),
      RecordedSensorSampleData(kind: "heartRate", timestamp: IsoTime.format(date), value: 142)
    )

    try await store.saveSession(
      recordingSession(status: ActiveActivitySessionData.statusPaused))
    monitor.onSample?(150, date)
    await recorder.pipeline.settle()
    XCTAssertEqual(events.count, 1)
  }

  /// The choice is stored, so a pause or a relaunch does not take the
  /// workout session back from the other app.
  func testAnotherAppsWorkoutTurnsHealthHeartRateOffForTheRecording() async throws {
    let store = ActiveActivityStore(activeDirectory: makeDirectory())
    try await store.saveSession(recordingSession().copyWith(healthHeartRateEnabled: true))
    let monitor = HealthKitHeartRateMonitor()
    let (recorder, _) = makeRecorder(
      store, source: FakeLiveLocationSource(), heartRateMonitor: monitor
    ) { _ in }
    let started = await recorder.startCollection()
    XCTAssertTrue(started)

    monitor.onTakenOver?()
    await recorder.pipeline.settle()

    let session = await store.loadSession()
    XCTAssertEqual(session?.healthHeartRateEnabled, false)
    XCTAssertEqual(session?.status, ActiveActivitySessionData.statusRecording)
    XCTAssertTrue(recorder.isCollecting)
  }

  private func updateAutoPause(
    enabled: Bool,
    delaySeconds: Int = 1,
    version: Int = ActivityRecorderChannel.payloadVersion,
    on channel: ActivityRecorderChannel,
    of recorder: CoreLocationActivityRecorder
  ) async -> Any? {
    var reply: Any?
    channel.handle(FlutterMethodCall(
      methodName: ActivityRecorderChannel.methodUpdateAutoPause,
      arguments: [
        "version": version,
        "autoPauseEnabled": enabled,
        "autoPauseDelaySeconds": delaySeconds,
      ])) { reply = $0 }
    await recorder.pipeline.settle()
    return reply
  }

  func testAutoPauseTurnedOnAndOffAppliesToTheRunningRecording() async throws {
    let store = ActiveActivityStore(activeDirectory: makeDirectory())
    try await store.saveSession(recordingSession().copyWith(pauses: []))
    let source = FakeLiveLocationSource()
    var events: [String] = []
    let (recorder, channel) = makeRecorder(store, source: source) { event in
      events.append(event["type"] as? String ?? "")
    }
    let started = await recorder.startCollection()
    XCTAssertTrue(started)

    var reply = await updateAutoPause(enabled: true, on: channel, of: recorder)
    XCTAssertNil(reply)
    let now = Date()
    await source.deliver(
      (0...4).map { fix(now.addingTimeInterval(Double($0)), latitude: 41.1, speed: 0) }, to: recorder)
    let paused = await store.loadSession()
    XCTAssertEqual(paused?.pausedAutomatically, true)

    reply = await updateAutoPause(enabled: false, on: channel, of: recorder)
    XCTAssertNil(reply)
    let stored = await store.loadSession()
    let resumed = try XCTUnwrap(stored)
    XCTAssertEqual(resumed.status, ActiveActivitySessionData.statusRecording)
    XCTAssertFalse(resumed.autoPauseEnabled)
    XCTAssertFalse(resumed.pausedAutomatically)
    XCTAssertEqual(resumed.pauses?.count, 1)
    XCTAssertEqual(events.last, ActivityRecorderCoordinator.eventAutoResumed)

    await source.deliver(
      (5...9).map { fix(now.addingTimeInterval(Double($0)), latitude: 41.1, speed: 0) }, to: recorder)
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusRecording)
  }

  func testAutoPauseChangeLeavesAManualPauseAloneAndNeedsASession() async throws {
    let store = ActiveActivityStore(activeDirectory: makeDirectory())
    let (recorder, channel) = makeRecorder(store, source: FakeLiveLocationSource()) { _ in }
    let missing = await updateAutoPause(enabled: false, on: channel, of: recorder)
    XCTAssertEqual((missing as? FlutterError)?.code, ActivityRecorderChannel.errorState)

    try await store.saveSession(recordingSession(status: ActiveActivitySessionData.statusPaused))
    let outdated = await updateAutoPause(
      enabled: false, version: ActivityRecorderChannel.payloadVersion - 1, on: channel, of: recorder)
    XCTAssertEqual((outdated as? FlutterError)?.code, ActivityRecorderChannel.errorVersion)
    let reply = await updateAutoPause(enabled: false, on: channel, of: recorder)
    XCTAssertNil(reply)
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusPaused)
    XCTAssertFalse(recorder.isCollecting)
  }

  /// A full disk refuses the failed session too, so the session still reads
  /// as recording when the reading queued behind the failed one runs.
  func testAHealthKitReadingThatCannotBeStoredFailsTheRecordingOnce() async throws {
    for sessionIsWritable in [true, false] {
      let directory = makeDirectory()
      let refusesSession = TestSwitch(isOn: false)
      let store = ActiveActivityStore(activeDirectory: directory, sessionWriter: { data, url in
        if refusesSession.isOn {
          throw CocoaError(.fileWriteOutOfSpace)
        }
        try data.write(to: url, options: .atomic)
      })
      try await store.saveSession(recordingSession())
      let source = FakeLiveLocationSource()
      let monitor = HealthKitHeartRateMonitor()
      var events: [String] = []
      let (recorder, _) = makeRecorder(store, source: source, heartRateMonitor: monitor) { event in
        events.append(event["type"] as? String ?? "")
      }
      var interruptions = 0
      recorder.onInterrupted = { interruptions += 1 }
      let started = await recorder.startCollection()
      XCTAssertTrue(started)
      try FileManager.default.createDirectory(
        at: directory.appendingPathComponent("sensors.jsonl"), withIntermediateDirectories: false)
      refusesSession.isOn = !sessionIsWritable

      monitor.onSample?(142, Date())
      monitor.onSample?(143, Date())
      await recorder.pipeline.settle()

      XCTAssertEqual(interruptions, 1, "session writable: \(sessionIsWritable)")
      XCTAssertFalse(source.isRunning)
      XCTAssertFalse(events.isEmpty)
      XCTAssertTrue(events.allSatisfy { $0 == ActivityRecorderCoordinator.eventFailed })
      let status = await store.loadSession()?.status
      XCTAssertEqual(
        status,
        sessionIsWritable
          ? ActiveActivitySessionData.statusFailed : ActiveActivitySessionData.statusRecording)
    }
  }

  func testFailedAppendDropsTheFixesQueuedBehindIt() async throws {
    let directory = makeDirectory()
    let store = ActiveActivityStore(activeDirectory: directory)
    try await store.saveSession(recordingSession())
    let source = FakeLiveLocationSource()
    let pointsFile = directory.appendingPathComponent("points.jsonl")
    var events: [String] = []
    let (recorder, _) = makeRecorder(store, source: source) { event in
      let type = event["type"] as? String ?? ""
      events.append(type)
      if type == ActivityRecorderCoordinator.eventFailed {
        // Writable again: a queued fix that was not dropped would be stored.
        try? FileManager.default.removeItem(at: pointsFile)
      }
    }
    let started = await recorder.startCollection()
    XCTAssertTrue(started)
    let now = Date()
    await source.deliver([fix(now, latitude: 41.1)], to: recorder)
    try FileManager.default.removeItem(at: pointsFile)
    try FileManager.default.createDirectory(at: pointsFile, withIntermediateDirectories: false)

    await source.deliver([
      fix(now.addingTimeInterval(1), latitude: 41.2),
      fix(now.addingTimeInterval(2), latitude: 41.3),
      fix(now.addingTimeInterval(3), latitude: 41.4),
    ], to: recorder)

    XCTAssertEqual(events, [
      ActivityRecorderCoordinator.eventPointBatchAvailable,
      ActivityRecorderCoordinator.eventFailed,
    ])
    XCTAssertFalse(source.isRunning)
    XCTAssertFalse(FileManager.default.fileExists(atPath: pointsFile.path))
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusFailed)
  }

  func testLiveActivitySeesEverySessionChangeInTheOrderDartIssuedIt() async throws {
    let store = ActiveActivityStore(activeDirectory: makeDirectory())
    let source = FakeLiveLocationSource()
    let (recorder, channel) = makeRecorder(store, source: source) { _ in }
    var changes: [String?] = []
    recorder.pipeline.onSessionChange = { changes.append($0?.status) }
    var replies: [Any?] = []

    // Issued back to back, as Dart can: each waits for the one before.
    for method in [
      ActivityRecorderChannel.methodStart,
      ActivityRecorderChannel.methodPause,
      ActivityRecorderChannel.methodResume,
      ActivityRecorderChannel.methodStop,
      ActivityRecorderChannel.methodDiscard,
    ] {
      channel.handle(FlutterMethodCall(methodName: method, arguments: [
        "version": ActivityRecorderChannel.payloadVersion,
        "localSessionId": "pipeline_session",
        "activityType": "run",
      ])) { replies.append($0) }
    }
    await recorder.pipeline.settle()

    XCTAssertEqual(replies.count, 5)
    // Only the stop has something to tell: the session it completed.
    XCTAssertEqual(
      replies.map { ($0 as? [String: Any])?["status"] as? String },
      [nil, nil, nil, ActiveActivitySessionData.statusCompleted, nil])
    XCTAssertEqual(changes, [
      ActiveActivitySessionData.statusRecording,
      ActiveActivitySessionData.statusPaused,
      ActiveActivitySessionData.statusRecording,
      ActiveActivitySessionData.statusCompleted,
      nil,
    ])
  }

  func testManualPausesAreStoredWhenTheyEnd() async throws {
    let store = ActiveActivityStore(activeDirectory: makeDirectory())
    let (recorder, channel) = makeRecorder(store, source: FakeLiveLocationSource()) { _ in }
    func call(_ method: String) async -> Any? {
      var reply: Any?
      channel.handle(FlutterMethodCall(methodName: method, arguments: [
        "version": ActivityRecorderChannel.payloadVersion,
        "localSessionId": "pipeline_session",
        "activityType": "run",
      ])) { reply = $0 }
      await recorder.pipeline.settle()
      return reply
    }
    func stored() async throws -> ActiveActivitySessionData {
      let session = await store.loadSession()
      return try XCTUnwrap(session)
    }
    _ = await call(ActivityRecorderChannel.methodStart)
    let started = try await stored()
    XCTAssertEqual(started.pauses, [])

    // Paused by auto-pause half a minute ago, then by hand: one pause, from
    // its first start.
    let pausedAt = IsoTime.format(Date().addingTimeInterval(-30))
    try await store.saveSession(started.copyWith(
      status: ActiveActivitySessionData.statusPaused,
      pausedAt: .some(pausedAt),
      pausedAutomatically: true
    ))
    _ = await call(ActivityRecorderChannel.methodPause)
    let paused = try await stored()
    XCTAssertEqual(paused.pausedAt, pausedAt)
    _ = await call(ActivityRecorderChannel.methodResume)
    let resumed = try await stored()
    let first = RecordingPauseData(start: pausedAt, end: try XCTUnwrap(resumed.resumedAt))
    XCTAssertEqual(resumed.pauses, [first])

    // Stopping ends the pause the recording is in.
    let pausedAgainAt = IsoTime.format(Date().addingTimeInterval(-5))
    try await store.saveSession(resumed.copyWith(
      status: ActiveActivitySessionData.statusPaused,
      pausedAt: .some(pausedAgainAt)
    ))
    let reply = await call(ActivityRecorderChannel.methodStop)
    let stopped = try await stored()
    XCTAssertEqual(stopped.pauses, [
      first, RecordingPauseData(start: pausedAgainAt, end: try XCTUnwrap(stopped.endedAt)),
    ])
    XCTAssertEqual(reply as? NSDictionary, stopped.toMap() as NSDictionary)
  }

  func testStoreFileWorkRunsOffTheMainThread() async throws {
    let writesOnMainThread = OSAllocatedUnfairLock(initialState: [Bool]())
    let store = ActiveActivityStore(
      activeDirectory: makeDirectory(),
      directoryRemover: { url in
        writesOnMainThread.withLock { $0.append(Thread.isMainThread) }
        try FileManager.default.removeItem(at: url)
      },
      sessionWriter: { data, url in
        writesOnMainThread.withLock { $0.append(Thread.isMainThread) }
        try data.write(to: url, options: .atomic)
      }
    )
    let session = recordingSession()
    let point = RecordedActivityPointData(
      timestamp: IsoTime.nowUtc(), latitude: 41.1, longitude: -8, segmentIndex: 0
    )
    let sample = RecordedSensorSampleData(kind: "heartRate", timestamp: IsoTime.nowUtc(), value: 142)
    let announcementState = try XCTUnwrap(AnnouncementStateData.fromStartArguments([
      "languageTag": "en-US", "enabled": true,
    ]))

    // Every file path of the store, called from the main actor; each one
    // checks in debug builds that it runs off the main thread.
    try await store.saveSession(session)
    try await store.appendPoints([point])
    try await store.appendSensorSample(sample, localSessionId: session.localSessionId)
    _ = await store.saveAnnouncementState(announcementState)
    let snapshot = await store.collectionSnapshot()
    let points = try await store.readPoints()
    let samples = try await store.readSensorSamples(localSessionId: session.localSessionId)
    let recoverable = await store.hasRecoverableData()
    try await store.clear()

    XCTAssertEqual(snapshot.session?.localSessionId, session.localSessionId)
    XCTAssertEqual(snapshot.pointCount, 1)
    XCTAssertEqual(snapshot.announcementState, announcementState)
    XCTAssertEqual(points.count, 1)
    XCTAssertEqual(samples, [sample])
    XCTAssertTrue(recoverable)
    XCTAssertEqual(writesOnMainThread.withLock { $0 }, [false, false])
  }
}
