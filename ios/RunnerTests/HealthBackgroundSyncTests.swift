@preconcurrency import Flutter
import HealthKit
import XCTest

@testable import Runner

/// Unit tests for automatic health import on iOS: the changes token's wire
/// form, how HealthKit deliveries and recheck tasks group into runs, and the
/// recheck task's scheduling and completion, with `BGTaskScheduler` and the
/// task replaced by fakes.
@MainActor
final class HealthBackgroundSyncTests: XCTestCase {

  // MARK: - HealthWorkoutChangesToken

  func testTokenKeepsBothAnchorsThroughTheWire() throws {
    let token = HealthWorkoutChangesToken(
      workouts: try HealthWorkoutChangesToken.archive(HKQueryAnchor(fromValue: 42)),
      routes: try HealthWorkoutChangesToken.archive(HKQueryAnchor(fromValue: 7))
    )

    let decoded = try XCTUnwrap(HealthWorkoutChangesToken.decode(try token.encoded()))

    XCTAssertEqual(decoded, token)
    XCTAssertEqual(
      try HealthWorkoutChangesToken.anchor(from: decoded.workouts),
      HKQueryAnchor(fromValue: 42)
    )
  }

  func testTokenWithoutAnchorsReadsFromTheStart() throws {
    let decoded = try XCTUnwrap(
      HealthWorkoutChangesToken.decode(try HealthWorkoutChangesToken().encoded())
    )

    XCTAssertNil(try HealthWorkoutChangesToken.anchor(from: decoded.workouts))
    XCTAssertNil(try HealthWorkoutChangesToken.anchor(from: decoded.routes))
  }

  func testUnreadableTokensAreRejected() throws {
    XCTAssertNil(HealthWorkoutChangesToken.decode("not base64!"))
    XCTAssertNil(HealthWorkoutChangesToken.decode(Data("{}x".utf8).base64EncodedString()))
    let notAnAnchor = HealthWorkoutChangesToken(workouts: Data("anchor".utf8), routes: nil)
    XCTAssertNil(HealthWorkoutChangesToken.decode(try notAnAnchor.encoded()))
  }

  // MARK: - HealthBackgroundRuns

  /// iOS 27 limited history: the later limit of workouts and routes bounds
  /// the import, and no limit leaves it unbounded.
  @MainActor
  func testTheReadableHistoryStartIsTheLaterOfWorkoutsAndRoutes() {
    let workouts = Date(timeIntervalSince1970: 1_000)
    let routes = Date(timeIntervalSince1970: 2_000)

    XCTAssertEqual(
      HealthWorkoutChangesChannel.readableHistoryStart([
        HKObjectType.workoutType(): workouts,
        HKSeriesType.workoutRoute(): routes,
        HKQuantityType(.heartRate): Date(timeIntervalSince1970: 3_000),
      ]),
      routes
    )
    XCTAssertEqual(
      HealthWorkoutChangesChannel.readableHistoryStart([HKObjectType.workoutType(): workouts]),
      workouts
    )
    XCTAssertNil(HealthWorkoutChangesChannel.readableHistoryStart([:]))
  }

  func testTheFirstDeliveryStartsARun() {
    var runs = HealthBackgroundRuns()
    var outcomes: [Bool] = []

    XCTAssertTrue(runs.request { outcomes.append($0) })
    let (completions, startFollowUp) = runs.finish()
    completions.forEach { $0(true) }

    XCTAssertEqual(outcomes, [true])
    XCTAssertFalse(startFollowUp)
    XCTAssertFalse(runs.isRunning)
  }

  func testDeliveriesDuringARunWaitForOneFollowUpRun() {
    var runs = HealthBackgroundRuns()
    var completed: [String] = []
    _ = runs.request { _ in completed.append("first") }

    XCTAssertFalse(runs.request { _ in completed.append("second") })
    XCTAssertFalse(runs.request { _ in completed.append("third") })
    let first = runs.finish()
    first.completions.forEach { $0(true) }

    XCTAssertEqual(completed, ["first"])
    XCTAssertTrue(first.startFollowUp)
    XCTAssertTrue(runs.isRunning)

    let followUp = runs.finish()
    followUp.completions.forEach { $0(true) }

    XCTAssertEqual(completed, ["first", "second", "third"])
    XCTAssertFalse(followUp.startFollowUp)
    XCTAssertFalse(runs.isRunning)
  }

  // MARK: - Recheck task

  private var defaults: UserDefaults!
  private var scheduler: FakeRecheckScheduler!
  private var sync: HealthBackgroundSync!

  override func setUp() async throws {
    try await super.setUp()
    defaults = UserDefaults(suiteName: "HealthBackgroundSyncTests")
    defaults.removePersistentDomain(forName: "HealthBackgroundSyncTests")
    scheduler = FakeRecheckScheduler()
    sync = HealthBackgroundSync(defaults: defaults, recheck: scheduler)
  }

  override func tearDown() async throws {
    defaults.removePersistentDomain(forName: "HealthBackgroundSyncTests")
    try await super.tearDown()
  }

  func testARecheckIsSubmittedOnlyWhileBackgroundImportIsOn() throws {
    let first = Date(timeIntervalSince1970: 1_748_777_400)
    let second = first.addingTimeInterval(600)

    try sync.scheduleRecheck(at: first)
    XCTAssertEqual(scheduler.submitted, [])

    defaults.set(true, forKey: HealthBackgroundSync.scheduledKey)
    try sync.scheduleRecheck(at: first)
    try sync.scheduleRecheck(at: second)

    XCTAssertEqual(scheduler.submitted, [first, second])
  }

  func testTurningBackgroundImportOffCancelsThePendingRecheck() async throws {
    try await sync.setScheduled(HealthBackgroundImports(workouts: false, dailyData: false))

    XCTAssertEqual(scheduler.cancelled, 1)
  }

  func testOnlyTheImportsThatAreOnWakeTheApp() {
    let workouts: Set<HKSampleType> = [HKObjectType.workoutType(), HKSeriesType.workoutRoute()]
    let daily: Set<HKSampleType> = [HKCategoryType(.sleepAnalysis), HKQuantityType(.bodyMass)]

    XCTAssertEqual(HealthBackgroundImports(workouts: true, dailyData: false).types, workouts)
    XCTAssertEqual(HealthBackgroundImports(workouts: false, dailyData: true).types, daily)
    XCTAssertEqual(
      HealthBackgroundImports(workouts: true, dailyData: true).types, workouts.union(daily))
    XCTAssertEqual(HealthBackgroundImports(workouts: false, dailyData: false).types, [])
  }

  /// The choice is kept for the next launch, where the observers are set up
  /// again; one stored before daily data could be imported is for workouts.
  func testTheScheduledImportsAreKept() {
    XCTAssertEqual(sync.scheduledImports, HealthBackgroundImports(workouts: false, dailyData: false))

    defaults.set(true, forKey: HealthBackgroundSync.scheduledKey)
    XCTAssertEqual(sync.scheduledImports, HealthBackgroundImports(workouts: true, dailyData: false))

    defaults.set(true, forKey: HealthBackgroundSync.dailyDataScheduledKey)
    XCTAssertEqual(sync.scheduledImports, HealthBackgroundImports(workouts: true, dailyData: true))
  }

  func testTheChannelNeedsBothImports() {
    var imports: [HealthBackgroundImports] = []
    var replies: [Any?] = []
    let received = expectation(description: "scheduled")
    let channel = HealthBackgroundSyncChannel(
      setScheduled: {
        imports.append($0)
        received.fulfill()
      },
      scheduleRecheck: { _ in },
      onListen: { _ in },
      onFinished: { _ in }
    )

    channel.handle(
      FlutterMethodCall(methodName: "setScheduled", arguments: ["workouts": true])
    ) { replies.append($0) }
    channel.handle(
      FlutterMethodCall(
        methodName: "setScheduled", arguments: ["workouts": false, "dailyData": true])
    ) { _ in }

    wait(for: [received], timeout: 2)
    XCTAssertEqual((replies.first as? FlutterError)?.code, "invalid_arguments")
    XCTAssertEqual(imports, [HealthBackgroundImports(workouts: false, dailyData: true)])
  }

  func testTheChannelPassesTheRecheckTimeOn() {
    var dates: [Date] = []
    let channel = HealthBackgroundSyncChannel(
      setScheduled: { _ in },
      scheduleRecheck: { dates.append($0) },
      onListen: { _ in },
      onFinished: { _ in }
    )
    var replies: [Any?] = []

    channel.handle(FlutterMethodCall(
      methodName: HealthBackgroundSyncChannel.scheduleRecheckMethod,
      arguments: [HealthBackgroundSyncChannel.atArgument: 1_748_777_400_000]
    )) { replies.append($0) }
    channel.handle(FlutterMethodCall(
      methodName: HealthBackgroundSyncChannel.scheduleRecheckMethod,
      arguments: [HealthBackgroundSyncChannel.atArgument: "soon"]
    )) { replies.append($0) }

    XCTAssertEqual(dates, [Date(timeIntervalSince1970: 1_748_777_400)])
    XCTAssertEqual(replies.count, 2)
    XCTAssertNil(replies[0] ?? nil)
    XCTAssertEqual(
      (replies[1] as? FlutterError)?.code,
      HealthBackgroundSyncChannel.invalidArgumentsError
    )
  }

  func testARecheckTaskCompletesWithTheOutcomeOfItsRun() {
    let messenger = FakeMessenger()
    let channel = listeningChannel(on: messenger)
    let task = FakeRecheckTask()

    sync.runRecheck(task)

    XCTAssertEqual(messenger.pendingReplies, 1, "the run is sent to Dart")
    XCTAssertNotNil(task.expirationHandler)
    XCTAssertEqual(task.completions, [])

    messenger.reply(true)

    XCTAssertEqual(task.completions, [true])
    withExtendedLifetime(channel) {}
  }

  func testAnExpiredRecheckTaskEndsItsRunAndCompletesOnce() async throws {
    let messenger = FakeMessenger()
    let channel = listeningChannel(on: messenger)
    let task = FakeRecheckTask()
    let completed = expectation(description: "the task completes")
    task.onCompleted = { completed.fulfill() }
    sync.runRecheck(task)

    try XCTUnwrap(task.expirationHandler)()
    await fulfillment(of: [completed], timeout: 1)

    XCTAssertEqual(task.completions, [false])

    // The expired run is over: the next request starts a run of its own, and
    // the late reply of the expired run is ignored.
    let next = FakeRecheckTask()
    sync.runRecheck(next)
    XCTAssertEqual(messenger.pendingReplies, 2)
    messenger.reply(true)
    XCTAssertEqual(next.completions, [])
    messenger.reply(true)
    XCTAssertEqual(next.completions, [true])
    XCTAssertEqual(task.completions, [false])
    withExtendedLifetime(channel) {}
  }

  func testInfoPlistPermitsTheRecheckTask() {
    let identifiers = Bundle.main.object(
      forInfoDictionaryKey: "BGTaskSchedulerPermittedIdentifiers"
    ) as? [String]
    let modes = Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String]

    XCTAssertEqual(identifiers, [BackgroundRefreshRecheckScheduler.identifier])
    XCTAssertTrue(modes?.contains("fetch") == true)
  }

  /// A channel on `messenger` that the sync hands its runs to.
  private func listeningChannel(on messenger: FakeMessenger) -> HealthBackgroundSyncChannel {
    let channel = HealthBackgroundSyncChannel(
      setScheduled: { _ in },
      scheduleRecheck: { _ in },
      onListen: { _ in },
      onFinished: { _ in }
    )
    channel.register(with: messenger)
    sync.listen(channel)
    return channel
  }
}

private final class FakeRecheckScheduler: HealthRecheckScheduling {
  var submitted: [Date] = []
  var cancelled = 0

  func submit(at date: Date) throws {
    submitted.append(date)
  }

  func cancel() {
    cancelled += 1
  }
}

private final class FakeRecheckTask: HealthRecheckTask {
  var expirationHandler: (() -> Void)?
  var completions: [Bool] = []
  var onCompleted: (() -> Void)?

  func setTaskCompleted(success: Bool) {
    completions.append(success)
    onCompleted?()
  }
}

/// Holds the replies to what the channel sends, so a test answers a run when
/// it chooses.
private final class FakeMessenger: NSObject, FlutterBinaryMessenger {
  private var replies: [FlutterBinaryReply] = []

  var pendingReplies: Int { replies.count }

  func reply(_ value: Any?) {
    let reply = replies.removeFirst()
    reply(FlutterStandardMethodCodec.sharedInstance().encodeSuccessEnvelope(value))
  }

  func send(onChannel channel: String, message: Data?) {}

  func send(onChannel channel: String, message: Data?, binaryReply callback: FlutterBinaryReply?) {
    if let callback {
      replies.append(callback)
    }
  }

  func setMessageHandlerOnChannel(
    _ channel: String,
    binaryMessageHandler handler: FlutterBinaryMessageHandler?
  ) -> FlutterBinaryMessengerConnection {
    0
  }

  func cleanUpConnection(_ connection: FlutterBinaryMessengerConnection) {}
}
