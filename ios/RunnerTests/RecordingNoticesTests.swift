import CoreLocation
import Flutter
import XCTest

@testable import Runner

/// When the user is told that a recording was interrupted, and when that
/// alert goes away.
@MainActor
final class RecordingNoticesTests: XCTestCase {
  private var directory: URL!
  private var manager: RecoveryLocationManager!
  private var source: FakeLiveLocationSource!
  private var interruptions = 0

  override func setUp() async throws {
    directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    manager = RecoveryLocationManager()
    source = FakeLiveLocationSource()
    interruptions = 0
  }

  override func tearDown() async throws {
    try? FileManager.default.removeItem(at: directory)
  }

  private func session(
    _ status: String = ActiveActivitySessionData.statusRecording
  ) -> ActiveActivitySessionData {
    ActiveActivitySessionData(
      localSessionId: "notice_session",
      activityType: "run",
      status: status,
      startedAt: IsoTime.format(Date().addingTimeInterval(-60))
    )
  }

  private func fix(_ timestamp: Date, latitude: Double) -> CLLocation {
    CLLocation(
      coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: -8),
      altitude: 100,
      horizontalAccuracy: 5,
      verticalAccuracy: 5,
      timestamp: timestamp
    )
  }

  /// A recorder of a stored session in [status], counting its interruptions.
  private func makeRecorder(
    store: ActiveActivityStore? = nil,
    status: String = ActiveActivitySessionData.statusRecording
  ) async throws -> CoreLocationActivityRecorder {
    let store = store ?? ActiveActivityStore(activeDirectory: directory)
    try await store.saveSession(session(status))
    let recorder = CoreLocationActivityRecorder(store: store, manager: manager, locationSource: source)
    recorder.onInterrupted = { [weak self] in self?.interruptions += 1 }
    addTeardownBlock { await recorder.stopCollection() }
    return recorder
  }

  func testLosingLocationAccessInterruptsTheRecording() async throws {
    let recorder = try await makeRecorder()
    await recorder.startCollection()

    manager.permission = .denied
    recorder.locationManagerDidChangeAuthorization(manager)
    await recorder.pipeline.settle()

    XCTAssertEqual(interruptions, 1)
  }

  func testAnEndedLocationStreamInterruptsTheRecording() async throws {
    let recorder = try await makeRecorder()
    await recorder.startCollection()

    source.end()
    await recorder.pipeline.settle()

    XCTAssertEqual(interruptions, 1)
  }

  func testAFailedSegmentSaveInterruptsTheRecordingAndFailsTheSession() async throws {
    let failNextWrite = TestSwitch(isOn: false)
    let store = ActiveActivityStore(activeDirectory: directory, sessionWriter: { data, url in
      if failNextWrite.isOn {
        failNextWrite.isOn = false
        throw CocoaError(.fileWriteOutOfSpace)
      }
      try data.write(to: url, options: .atomic)
    })
    let recorder = try await makeRecorder(store: store)
    await recorder.startCollection()
    let now = Date()
    await source.deliver([fix(now, latitude: 41.1)], to: recorder)
    failNextWrite.isOn = true

    // The gap opens a new segment, whose index is saved before its point.
    await source.deliver([fix(now.addingTimeInterval(31), latitude: 41.2)], to: recorder)

    XCTAssertEqual(interruptions, 1)
    XCTAssertFalse(source.isRunning)
    let status = await store.loadSession()?.status
    XCTAssertEqual(status, ActiveActivitySessionData.statusFailed)
  }

  func testARelaunchThatCannotResumeTheRecordingInterruptsIt() async throws {
    manager.permission = .denied
    let recorder = try await makeRecorder()

    await recorder.resumeAfterRelaunch().value

    XCTAssertEqual(interruptions, 1)
  }

  func testARelaunchThatResumesOrFindsAPausedRecordingInterruptsNothing() async throws {
    for status in [
      ActiveActivitySessionData.statusRecording, ActiveActivitySessionData.statusPaused,
    ] {
      let recorder = try await makeRecorder(status: status)

      await recorder.resumeAfterRelaunch().value

      XCTAssertEqual(interruptions, 0, status)
      await recorder.stopCollection()
    }
  }

  func testAResumeRefusedToTheUserInterruptsNothing() async throws {
    manager.permission = .denied
    let recorder = try await makeRecorder(status: ActiveActivitySessionData.statusPaused)

    _ = await recorder.resumeCollection(nowMillis: LocationFixPolicy.nowMillis())

    XCTAssertEqual(interruptions, 0)
  }

  func testTheAlertStaysUntilTheRecordingRunsAgainOrIsGone() {
    XCTAssertTrue(RecordingNotices.isInterruptionOver(session()))
    XCTAssertTrue(
      RecordingNotices.isInterruptionOver(session(ActiveActivitySessionData.statusCompleted)))
    XCTAssertTrue(RecordingNotices.isInterruptionOver(nil))
    XCTAssertFalse(
      RecordingNotices.isInterruptionOver(session(ActiveActivitySessionData.statusFailed)))
    XCTAssertFalse(
      RecordingNotices.isInterruptionOver(session(ActiveActivitySessionData.statusPaused)))
  }

  func testTheChannelRepliesWithTheNotificationAnswer() async {
    for granted in [true, false] {
      let channel = ActivityRecorderChannel(
        store: ActiveActivityStore(activeDirectory: directory),
        requestNotificationPermission: { granted }
      )
      let replied = expectation(description: "replied")
      var reply: Any?

      channel.handle(FlutterMethodCall(
        methodName: ActivityRecorderChannel.methodRequestNotificationPermission, arguments: nil
      )) {
        reply = $0
        replied.fulfill()
      }
      await fulfillment(of: [replied], timeout: 5)

      XCTAssertEqual(reply as? Bool, granted)
    }
  }

  func testTheAlertIsTranslatedIntoEveryLanguageOfTheApp() throws {
    let languages = Bundle.main.localizations.filter { $0 != "en" && $0 != "Base" }
    XCTAssertGreaterThanOrEqual(languages.count, 29)
    for language in languages {
      let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
      let bundle = try XCTUnwrap(Bundle(path: path), language)
      for key in ["Recording interrupted", "Tap to resume"] {
        let text = bundle.localizedString(forKey: key, value: nil, table: nil)
        XCTAssertNotEqual(text, key, "\(language): \(key)")
      }
    }
  }
}
