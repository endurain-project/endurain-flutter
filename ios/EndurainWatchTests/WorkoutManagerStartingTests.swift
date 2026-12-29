import CoreLocation
import HealthKit
import XCTest

@testable import EndurainWatch

/// Answers for the location access the simulator has, and asks for nothing.
final class FakeLocationManager: CLLocationManager {
    var status = CLAuthorizationStatus.authorizedWhenInUse
    var accuracy = CLAccuracyAuthorization.fullAccuracy

    override var authorizationStatus: CLAuthorizationStatus { status }
    override var accuracyAuthorization: CLAccuracyAuthorization { accuracy }
    override func requestWhenInUseAuthorization() {}
    override func requestTemporaryFullAccuracyAuthorization(withPurposeKey purposeKey: String) {}
}

/// How a workout starts, with and without the countdown, checked against real
/// HealthKit sessions in a private store.
@MainActor
final class WorkoutManagerStartingTests: XCTestCase {
    private struct AccessFailure: Error {}

    private var directory: URL!
    private var defaults: UserDefaults!
    private var suiteName: String!
    private var manager: WorkoutManager!
    private var accessError: Error?
    /// The countdown choice is kept in the standard defaults.
    private var savedCountdown = 0

    override func setUp() async throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("WorkoutManagerStartingTests-\(UUID().uuidString)", isDirectory: true)
        suiteName = "WorkoutManagerStartingTests-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        let glance = WorkoutGlanceStore(defaults: defaults, directory: directory.appendingPathComponent("glance")) {}
        let outbox = HandoffFileStore(directory: directory.appendingPathComponent("outbox", isDirectory: true))
        manager = WorkoutManager(
            store: WatchRecordingStore(directory: directory.appendingPathComponent("recording", isDirectory: true)),
            glance: glance,
            phoneLink: PhoneLink(outbox: outbox, defaults: defaults, glance: glance),
            location: WorkoutLocationSource(manager: FakeLocationManager()),
            heartRateSamples: { _ in AsyncThrowingStream { _ in } },
            requestAccess: { [unowned self] in
                if let error = self.accessError { throw error }
            }
        )
        savedCountdown = manager.countdownSeconds
        manager.countdownSeconds = 60
    }

    override func tearDown() async throws {
        manager.cancelCountdown()
        manager.countdownSeconds = savedCountdown
        manager = nil
        try? FileManager.default.removeItem(at: directory)
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func isCountingDown() -> Bool {
        if case .countingDown = manager.phase { return true }
        return false
    }

    private func storedRecording() async -> WatchRecording? {
        return await manager.writer.load()?.recording
    }

    /// Starts a countdown and returns its session with the delegate HealthKit
    /// reports to. A simulator without Health access fails the session by
    /// itself soon after, so only the test reports to that delegate.
    @discardableResult
    private func startCountdown(
        _ type: WatchActivityType
    ) async throws -> (session: HKWorkoutSession, delegate: HKWorkoutSessionDelegate) {
        await manager.start(type)
        XCTAssertTrue(isCountingDown())
        let session = try XCTUnwrap(manager.preparation.current?.session)
        let delegate = try XCTUnwrap(session.delegate, "nothing hears the session stop")
        session.delegate = nil
        return (session, delegate)
    }

    /// Waits until the start is over, recording or failed: without Health
    /// access HealthKit refuses to collect in the simulator.
    private func waitForStart(timeout: TimeInterval = 10) async {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline, isCountingDown() || manager.phase == .starting {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    /// Whether HealthKit then collects depends on the Health access of the
    /// simulator: the workout records, or the user is told it could not start.
    private func assertStartWasTried(
        _ type: WatchActivityType,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertNil(manager.preparation.current, file: file, line: line)
        switch manager.phase {
        case .running:
            XCTAssertEqual(manager.recording?.activityType, type, file: file, line: line)
        case .idle:
            XCTAssertEqual(
                manager.errorMessage,
                String(localized: "The workout could not be started."),
                file: file,
                line: line
            )
        default:
            XCTFail("the start did not end: \(manager.phase)", file: file, line: line)
        }
    }

    func testACountdownPreparesTheWorkoutWithoutRecording() async throws {
        await manager.start(.ride)

        guard case .countingDown(let endsAt) = manager.phase else {
            return XCTFail("expected a countdown, got \(manager.phase)")
        }
        XCTAssertEqual(endsAt.timeIntervalSinceNow, 60, accuracy: 5)
        XCTAssertEqual(manager.activityType, .ride)
        XCTAssertNil(manager.session)
        let prepared = try XCTUnwrap(manager.preparation.current)
        XCTAssertEqual(prepared.type, .ride)
        XCTAssertTrue(manager.isCurrent(ObjectIdentifier(prepared.session)))
        let stored = await storedRecording()
        XCTAssertNil(stored)
    }

    func testCancellingTheCountdownForgetsTheWorkout() async throws {
        let (session, _) = try await startCountdown(.ride)

        manager.cancelCountdown()

        XCTAssertEqual(manager.phase, .idle)
        XCTAssertNil(manager.activityType)
        XCTAssertNil(manager.preparation.current)
        XCTAssertFalse(manager.isCurrent(ObjectIdentifier(session)))
        XCTAssertNil(manager.errorMessage)
    }

    func testSkippingTheCountdownStartsAtOnce() async throws {
        try await startCountdown(.ride)

        manager.skipCountdown()
        await waitForStart()

        assertStartWasTried(.ride)
    }

    func testTheWorkoutStartsWhenTheCountdownEnds() async throws {
        manager.countdownSeconds = 1
        try await startCountdown(.ride)

        await waitForStart()

        assertStartWasTried(.ride)
    }

    func testASkipOfACancelledCountdownDoesNotStartTheNextOne() async throws {
        try await startCountdown(.ride)
        manager.skipCountdown()
        manager.cancelCountdown()

        try await startCountdown(.run)
        try await Task.sleep(for: .milliseconds(100))

        XCTAssertTrue(isCountingDown())
        XCTAssertEqual(manager.preparation.current?.type, .run)
        let stored = await storedRecording()
        XCTAssertNil(stored)
    }

    func testAStartWithoutAccessTellsTheUser() async {
        accessError = AccessFailure()

        await manager.start(.ride)

        XCTAssertEqual(manager.phase, .idle)
        XCTAssertNil(manager.preparation.current)
        XCTAssertEqual(manager.errorMessage, String(localized: "The workout could not be started."))
    }

    // MARK: - A session that stops before it records

    private func waitUntil(_ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(5)
        while Date() < deadline, !condition() {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    private func assertNothingIsBeingStarted(
        _ message: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        XCTAssertEqual(manager.phase, .idle, file: file, line: line)
        XCTAssertNil(manager.preparation.current, file: file, line: line)
        XCTAssertNil(manager.session, file: file, line: line)
        XCTAssertEqual(manager.errorMessage, message, file: file, line: line)
        manager.dismissError()
        XCTAssertNil(manager.errorMessage, "told more than once", file: file, line: line)
        let stored = await storedRecording()
        XCTAssertNil(stored, file: file, line: line)
    }

    func testASessionThatFailsDuringTheCountdownCancelsItAndSaysWhy() async throws {
        let (session, delegate) = try await startCountdown(.ride)

        delegate.workoutSession(session, didFailWithError: AccessFailure())
        await waitUntil { !isCountingDown() }

        await assertNothingIsBeingStarted(String(localized: "The workout session stopped unexpectedly."))
        XCTAssertNil(manager.activityType)
    }

    func testASessionThatEndsDuringTheCountdownCancelsItAndSaysWhy() async throws {
        let (session, delegate) = try await startCountdown(.ride)

        delegate.workoutSession(session, didChangeTo: .ended, from: .prepared, date: Date())
        await waitUntil { !isCountingDown() }

        await assertNothingIsBeingStarted(String(localized: "The workout session stopped unexpectedly."))
        XCTAssertNil(manager.activityType)
    }

    func testASessionThatFailsWhileTheRecordingIsSavedDoesNotStart() async throws {
        let (session, delegate) = try await startCountdown(.ride)
        // Holds the start where it waits for the disk.
        let disk = DispatchSemaphore(value: 0)
        manager.writer.post("hold the disk") { _ in disk.wait() }
        manager.skipCountdown()
        await waitUntil { manager.phase == .starting }

        delegate.workoutSession(session, didFailWithError: AccessFailure())
        await waitUntil { manager.phase == .idle }
        disk.signal()
        _ = await storedRecording()
        try await Task.sleep(for: .milliseconds(300))

        await assertNothingIsBeingStarted(String(localized: "The workout could not be started."))
    }
}
