import CoreLocation
import Flutter
import XCTest

@testable import Runner

/// How long the start countdown's warm-up keeps location running.
@MainActor
final class StartCountdownWarmUpTests: XCTestCase {
  private var manager: WarmUpLocationManager!
  private var clock: ManualSleep!
  private var backgroundActivity: RecordingBackgroundActivity!
  private var warmUp: StartCountdownWarmUp!
  /// How many background activity sessions began and ended.
  private var sessionsBegun = 0
  private var sessionsEnded = 0

  override func setUp() async throws {
    manager = WarmUpLocationManager()
    clock = ManualSleep()
    backgroundActivity = RecordingBackgroundActivity { [unowned self] in
      self.sessionsBegun += 1
      return { self.sessionsEnded += 1 }
    }
    warmUp = StartCountdownWarmUp(
      manager: manager, backgroundActivity: backgroundActivity, sleep: clock.sleep)
  }

  override func tearDown() async throws {
    warmUp.end()
    clock.elapseAll()
  }

  func testAWarmUpNobodyEndsTimesOut() async {
    warmUp.begin(countdownSeconds: 30)
    await clock.waitForSleeps(1)
    XCTAssertTrue(manager.isUpdating)
    XCTAssertEqual(clock.durations, [.seconds(90)])

    let stopped = expectation(description: "location stopped")
    manager.onStop = { stopped.fulfill() }
    clock.elapse(0)
    await fulfillment(of: [stopped], timeout: 5)

    XCTAssertFalse(manager.isUpdating)
    XCTAssertFalse(manager.allowsBackgroundLocationUpdates)
  }

  func testTheTimeoutOfAnEndedWarmUpLeavesTheNextOneRunning() async {
    warmUp.begin(countdownSeconds: 5)
    await clock.waitForSleeps(1)
    warmUp.end()
    XCTAssertFalse(manager.isUpdating)
    warmUp.begin(countdownSeconds: 60)
    await clock.waitForSleeps(2)

    clock.elapse(0)
    await clock.waitForWakes(1)

    XCTAssertTrue(manager.isUpdating)
  }

  func testANewCountdownReplacesTheTimeoutOfAWarmUpStillRunning() async {
    warmUp.begin(countdownSeconds: 5)
    await clock.waitForSleeps(1)
    warmUp.begin(countdownSeconds: 60)
    await clock.waitForSleeps(2)
    XCTAssertEqual(clock.durations, [.seconds(65), .seconds(120)])

    clock.elapse(0)
    await clock.waitForWakes(1)
    XCTAssertTrue(manager.isUpdating)

    let stopped = expectation(description: "location stopped")
    manager.onStop = { stopped.fulfill() }
    clock.elapse(1)
    await fulfillment(of: [stopped], timeout: 5)
  }

  /// A session begun when the countdown ends would not become active on a
  /// locked phone.
  func testTheRecordingGoesOnWithTheSessionOfTheWarmUp() {
    warmUp.begin(countdownSeconds: 10)
    XCTAssertEqual(sessionsBegun, 1)

    backgroundActivity.hold(for: .recording)
    warmUp.end()

    XCTAssertEqual(sessionsBegun, 1)
    XCTAssertEqual(sessionsEnded, 0)

    backgroundActivity.release(for: .recording)
    XCTAssertEqual(sessionsEnded, 1)
  }

  func testACancelledCountdownEndsItsSession() {
    warmUp.begin(countdownSeconds: 10)

    warmUp.end()
    warmUp.end()

    XCTAssertEqual(sessionsBegun, 1)
    XCTAssertEqual(sessionsEnded, 1)
  }

  func testAWarmUpWithoutLocationAccessHoldsNoSession() {
    manager.status = .notDetermined

    warmUp.begin(countdownSeconds: 10)

    XCTAssertFalse(manager.isUpdating)
    XCTAssertEqual(sessionsBegun, 0)
  }

  func testARecordingWithoutACountdownBeginsItsOwnSession() {
    backgroundActivity.hold(for: .recording)
    XCTAssertEqual(sessionsBegun, 1)

    backgroundActivity.release(for: .recording)
    backgroundActivity.hold(for: .recording)

    XCTAssertEqual(sessionsBegun, 2)
    XCTAssertEqual(sessionsEnded, 1)
  }

  func testTheChannelPassesTheCountdownLength() async {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    let channel = ActivityRecorderChannel(
      store: ActiveActivityStore(activeDirectory: directory), startWarmUp: warmUp)
    var replies: [Any?] = []

    channel.handle(FlutterMethodCall(
      methodName: ActivityRecorderChannel.methodBeginStartWarmUp,
      arguments: ["countdownSeconds": 10]
    )) { replies.append($0) }
    await clock.waitForSleeps(1)

    XCTAssertEqual(clock.durations, [.seconds(70)])
    XCTAssertEqual(replies.count, 1)
    XCTAssertTrue(replies.allSatisfy { $0 == nil })
  }
}

/// Records whether location updates run, without starting any.
private final class WarmUpLocationManager: CLLocationManager {
  private(set) var isUpdating = false
  var status = CLAuthorizationStatus.authorizedWhenInUse
  var onStop: (() -> Void)?

  override var authorizationStatus: CLAuthorizationStatus { status }
  override func startUpdatingLocation() { isUpdating = true }
  override func stopUpdatingLocation() {
    isUpdating = false
    onStop?()
  }
}

/// A sleep the tests end by hand. Cancelling does not end it, so a timeout
/// that was cancelled still wakes up, as one does that elapsed just before.
@MainActor
private final class ManualSleep {
  private(set) var durations: [Duration] = []
  private var sleepers: [CheckedContinuation<Void, Never>?] = []
  private var wakes = 0

  func sleep(_ duration: Duration) async {
    durations.append(duration)
    await withCheckedContinuation { sleepers.append($0) }
    wakes += 1
  }

  /// Ends the sleep that started [index]th.
  func elapse(_ index: Int) {
    sleepers[index]?.resume()
    sleepers[index] = nil
  }

  func elapseAll() {
    for index in sleepers.indices { elapse(index) }
  }

  func waitForSleeps(_ count: Int) async {
    await wait { self.sleepers.count >= count }
  }

  /// Waits until [count] sleepers woke, and what follows their sleep ran.
  func waitForWakes(_ count: Int) async {
    await wait { self.wakes >= count }
    for _ in 0..<10 { await Task.yield() }
  }

  private func wait(until condition: () -> Bool) async {
    let deadline = ContinuousClock.now + .seconds(5)
    while !condition(), ContinuousClock.now < deadline {
      await Task.yield()
    }
    XCTAssertTrue(condition())
  }
}
