import CoreLocation
import HealthKit
import XCTest

@testable import EndurainWatch

/// How the watch finishes a workout when HealthKit fails the session or never
/// reports its end, checked against a real `HKWorkoutSession` that was never
/// started and a private outbox.
@MainActor
final class WorkoutManagerFailureTests: XCTestCase {
    private struct SessionFailure: Error {}

    /// The interrupted workouts the manager asked to save to Health.
    private var savedInterrupted: [String] = []
    private var interruptedSaveError: Error?
    /// What each HealthKit recovery query answers, in order; a failure once
    /// they run out.
    private var recoveryAnswers: [Result<HKWorkoutSession?, Error>] = []
    private var recoveryQueries = 0
    /// How many times the user was told a workout ended early.
    private var endedEarlyNotices = 0

    private var directory: URL!
    private var outbox: HandoffFileStore!
    private var defaults: UserDefaults!
    private var suiteName: String!
    private var store: WatchRecordingStore!
    private var manager: WorkoutManager!
    private var sessionId: ObjectIdentifier!

    override func setUp() async throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("WorkoutManagerFailureTests-\(UUID().uuidString)", isDirectory: true)
        outbox = HandoffFileStore(directory: directory.appendingPathComponent("outbox", isDirectory: true))
        suiteName = "WorkoutManagerFailureTests-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        manager = makeManager(endTimeout: .seconds(60))
    }

    override func tearDown() async throws {
        manager = nil
        try? FileManager.default.removeItem(at: directory)
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func makeManager(endTimeout: Duration) -> WorkoutManager {
        let glance = WorkoutGlanceStore(defaults: defaults) {}
        store = WatchRecordingStore(directory: directory.appendingPathComponent("recording", isDirectory: true))
        return WorkoutManager(
            store: store,
            glance: glance,
            phoneLink: PhoneLink(outbox: outbox, defaults: defaults, glance: glance),
            endTimeout: endTimeout,
            saveInterrupted: { [unowned self] recording, _, _ in
                // The iPhone's copy is safe before HealthKit is asked.
                XCTAssertEqual(self.queuedCount(), 1)
                self.savedInterrupted.append(recording.sessionId)
                if let error = self.interruptedSaveError { throw error }
            },
            recoverSession: { [unowned self] in
                self.recoveryQueries += 1
                guard !self.recoveryAnswers.isEmpty else { throw SessionFailure() }
                return try self.recoveryAnswers.removeFirst().get()
            },
            restoreBackoff: [.zero, .zero],
            notifyEndedEarly: { [unowned self] in self.endedEarlyNotices += 1 }
        )
    }

    private func makeSession() throws -> HKWorkoutSession {
        return try HKWorkoutSession(
            healthStore: manager.healthStore,
            configuration: WorkoutHealthKit.configuration(for: .run)
        )
    }

    private func attachSession(phase: WorkoutManager.Phase) throws {
        let session = try makeSession()
        sessionId = ObjectIdentifier(session)
        let recording = WatchRecording(
            sessionId: "session-1",
            activityType: .run,
            startedAt: Date().addingTimeInterval(-60)
        )
        try store.begin(recording)
        manager.attach(
            session: session,
            builder: session.associatedWorkoutBuilder(),
            recording: recording,
            points: [],
            heartRates: []
        )
        manager.phase = phase
    }

    private func queuedCount() -> Int {
        return ((try? outbox.entries()) ?? []).count
    }

    private func waitForFinished(timeout: TimeInterval = 5) async {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if case .finished = manager.phase { return }
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    func testAFailedSessionFinishesTheWorkoutAndQueuesItOnce() async throws {
        try attachSession(phase: .running)
        manager.caloriesKilocalories = 98.6

        await manager.handleSessionFailure(SessionFailure(), from: sessionId)

        guard case .finished(let summary) = manager.phase else {
            return XCTFail("expected a finished workout, got \(manager.phase)")
        }
        XCTAssertEqual(summary.activityType, .run)
        XCTAssertEqual(summary.caloriesKilocalories, 98.6)
        // HealthKit refused to finish a workout it never started.
        XCTAssertFalse(summary.isSavedToHealth)
        XCTAssertNil(manager.session)
        XCTAssertEqual(queuedCount(), 1)
        XCTAssertNotNil(manager.errorMessage)
    }

    func testAPausedWorkoutIsFinishedToo() async throws {
        try attachSession(phase: .paused)

        await manager.handleSessionFailure(SessionFailure(), from: sessionId)

        guard case .finished = manager.phase else {
            return XCTFail("expected a finished workout, got \(manager.phase)")
        }
        XCTAssertEqual(queuedCount(), 1)
    }

    func testALateEndedAfterAFailureChangesNothing() async throws {
        try attachSession(phase: .running)
        await manager.handleSessionFailure(SessionFailure(), from: sessionId)
        let finished = manager.phase

        manager.handle(state: .ended, date: Date(), from: sessionId)
        await manager.finish(at: Date())
        await manager.handleSessionFailure(SessionFailure(), from: sessionId)

        XCTAssertEqual(manager.phase, finished)
        XCTAssertEqual(queuedCount(), 1)
    }

    func testTwoFinishesAtOnceQueueTheWorkoutOnce() async throws {
        try attachSession(phase: .running)

        let manager = try XCTUnwrap(manager)
        let first = Task { await manager.finish(at: Date()) }
        let second = Task { await manager.finish(at: Date()) }
        await first.value
        await second.value

        XCTAssertEqual(queuedCount(), 1)
        guard case .finished = manager.phase else {
            return XCTFail("expected a finished workout, got \(manager.phase)")
        }
    }

    func testEndingFinishesAfterTheTimeoutWhenHealthKitNeverReportsTheEnd() async throws {
        manager = makeManager(endTimeout: .milliseconds(50))
        try attachSession(phase: .running)

        manager.end()
        XCTAssertEqual(manager.phase, .ending)
        await waitForFinished()

        guard case .finished = manager.phase else {
            return XCTFail("expected a finished workout, got \(manager.phase)")
        }
        XCTAssertEqual(queuedCount(), 1)
    }

    func testTheEndedStateCancelsTheTimeout() async throws {
        manager = makeManager(endTimeout: .milliseconds(200))
        try attachSession(phase: .running)

        manager.end()
        manager.handle(state: .ended, date: Date(), from: sessionId)
        await waitForFinished()
        try await Task.sleep(for: .milliseconds(400))

        XCTAssertEqual(queuedCount(), 1)
        XCTAssertNil(manager.endTimeoutTask)
    }

    func testAFailureDuringTheCountdownCleansUp() async throws {
        let session = try makeSession()
        manager.startingSession = session
        manager.phase = .countingDown(endsAt: Date().addingTimeInterval(10))

        await manager.handleSessionFailure(SessionFailure(), from: ObjectIdentifier(session))

        XCTAssertEqual(manager.phase, .idle)
        XCTAssertNil(manager.startingSession)
        XCTAssertNil(manager.activityType)
        XCTAssertNotNil(manager.errorMessage)
        XCTAssertEqual(queuedCount(), 0)
    }

    func testAFailureOfTheSessionBeingStartedCleansUp() async throws {
        let session = try makeSession()
        manager.startingSession = session
        manager.phase = .starting

        await manager.handleSessionFailure(SessionFailure(), from: ObjectIdentifier(session))

        XCTAssertEqual(manager.phase, .idle)
        XCTAssertNil(manager.startingSession)
        XCTAssertNotNil(manager.errorMessage)
    }

    func testEventsOfAPreviousSessionDoNotTouchANewWorkout() async throws {
        // Stands in for the ended session of an earlier workout.
        let previousSession = NSObject()
        let previous = ObjectIdentifier(previousSession)
        try attachSession(phase: .running)
        defer { withExtendedLifetime(previousSession) {} }

        manager.handle(state: .ended, date: Date(), from: previous)
        await manager.handleSessionFailure(SessionFailure(), from: previous)

        XCTAssertEqual(manager.phase, .running)
        XCTAssertNotNil(manager.recording)
        XCTAssertNotNil(manager.session)
        XCTAssertNil(manager.errorMessage)
        XCTAssertEqual(queuedCount(), 0)
    }

    func testAFailureWhileIdleChangesNothing() async throws {
        sessionId = ObjectIdentifier(try makeSession())
        await manager.handleSessionFailure(SessionFailure(), from: sessionId)

        XCTAssertEqual(manager.phase, .idle)
        XCTAssertNil(manager.errorMessage)
    }

    // MARK: - Interrupted workouts

    private func interruptedWorkout() throws -> (recording: WatchRecording, points: [WatchRecordedPoint]) {
        let start = Date().addingTimeInterval(-600)
        let recording = WatchRecording(sessionId: "session-1", activityType: .run, startedAt: start)
        let points = [0.0, 60].map {
            WatchRecordedPoint(
                timestamp: start.addingTimeInterval($0),
                latitude: 41 + $0 / 100_000,
                longitude: -8.6,
                segmentIndex: 0
            )
        }
        try store.begin(recording)
        try store.append(points)
        return (recording, points)
    }

    func testAnInterruptedWorkoutIsQueuedAndSavedToHealth() async throws {
        let workout = try interruptedWorkout()

        await manager.finishInterrupted(workout.recording, points: workout.points, heartRates: [])

        XCTAssertEqual(queuedCount(), 1)
        XCTAssertEqual(savedInterrupted, ["session-1"])
        XCTAssertNil(manager.errorMessage)
        XCTAssertEqual(endedEarlyNotices, 1)
    }

    func testAnInterruptedWorkoutWithoutGpsStillCarriesItsHeartRateAndDistance() async throws {
        let start = Date().addingTimeInterval(-600)
        var recording = WatchRecording(sessionId: "session-1", activityType: .run, startedAt: start)
        recording.noteDistance(2500)
        let readings = [
            WatchHeartRateReading(timestamp: start.addingTimeInterval(30), bpm: 140, segmentIndex: 0),
            WatchHeartRateReading(timestamp: start.addingTimeInterval(60), bpm: 150, segmentIndex: 0),
        ]
        try store.begin(recording)

        await manager.finishInterrupted(recording, points: [], heartRates: readings)

        let entry = try XCTUnwrap(try outbox.entries().first)
        let envelope = try XCTUnwrap(
            JSONSerialization.jsonObject(with: Data(contentsOf: entry.url)) as? [String: Any]
        )
        XCTAssertEqual(envelope["distanceMeters"] as? Double, 2500)
        XCTAssertEqual((envelope["heartRate"] as? [[String: Any]])?.map { $0["bpm"] as? Int }, [140, 150])
        let session = try XCTUnwrap(envelope["session"] as? [String: Any])
        XCTAssertEqual(session["endedAt"] as? String, WatchProtocol.timestamp(start.addingTimeInterval(60)))
    }

    func testAnInterruptedWorkoutHealthRefusesStillReachesTheIPhone() async throws {
        interruptedSaveError = SessionFailure()
        let workout = try interruptedWorkout()

        await manager.finishInterrupted(workout.recording, points: workout.points, heartRates: [])

        XCTAssertEqual(queuedCount(), 1)
        XCTAssertNotNil(manager.errorMessage)
        // The iPhone still gets it, as the notice says.
        XCTAssertEqual(endedEarlyNotices, 1)
    }

    func testAnInterruptedWorkoutThatCannotBeQueuedIsNotAnnouncedAsSaved() async throws {
        let workout = try interruptedWorkout()
        // A file where the outbox folder goes makes the write fail.
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data().write(to: directory.appendingPathComponent("outbox"))

        await manager.finishInterrupted(workout.recording, points: workout.points, heartRates: [])

        XCTAssertEqual(
            manager.errorMessage,
            String(localized: "The workout could not be queued for your iPhone. It will be retried.")
        )
        XCTAssertEqual(savedInterrupted, [])
        XCTAssertEqual(endedEarlyNotices, 0)
        let kept = await manager.writer.load()
        XCTAssertEqual(kept?.recording.sessionId, "session-1")
    }

    func testAnInterruptedWorkoutHealthRefusesKeepsAnEarlierNotice() async throws {
        interruptedSaveError = SessionFailure()
        let workout = try interruptedWorkout()
        manager.showError("Earlier notice")

        await manager.finishInterrupted(workout.recording, points: workout.points, heartRates: [])

        XCTAssertEqual(manager.errorMessage, "Earlier notice")
        manager.dismissError()
        XCTAssertEqual(
            manager.errorMessage,
            String(localized: "The workout could not be saved to Health. Endurain still gets it.")
        )
        manager.dismissError()
        XCTAssertNil(manager.errorMessage)
    }

    // MARK: - Restoring at launch

    private func waitUntil(timeout: TimeInterval = 5, _ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline, !condition() {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    func testARecordingHealthKitNoLongerRunsIsQueuedAndCleared() async throws {
        _ = try interruptedWorkout()
        recoveryAnswers = [.success(nil)]

        manager.restoreUnfinishedRecording()
        await waitUntil { self.savedInterrupted == ["session-1"] }

        XCTAssertEqual(queuedCount(), 1)
        XCTAssertEqual(endedEarlyNotices, 1)
        XCTAssertEqual(manager.phase, .idle)
        let left = await manager.writer.load()
        XCTAssertNil(left)
    }

    func testARestoreThatCannotAskHealthKitKeepsTheRecordingAndRetriesOnDismiss() async throws {
        _ = try interruptedWorkout()
        recoveryAnswers = []

        manager.restoreUnfinishedRecording()
        await waitUntil { self.manager.errorMessage != nil }

        // The first try and one per backoff wait.
        XCTAssertEqual(recoveryQueries, 3)
        XCTAssertEqual(manager.errorMessage, WorkoutManager.restoreFailedMessage)
        XCTAssertEqual(manager.phase, .idle)
        XCTAssertEqual(queuedCount(), 0)
        XCTAssertEqual(endedEarlyNotices, 0)
        let kept = await manager.writer.load()
        XCTAssertEqual(kept?.recording.sessionId, "session-1")

        recoveryAnswers = [.success(nil)]
        manager.dismissError()
        await waitUntil { self.savedInterrupted == ["session-1"] }

        XCTAssertEqual(queuedCount(), 1)
        XCTAssertNil(manager.errorMessage)
    }

    func testAnEmptyInterruptedWorkoutIsDropped() async throws {
        let recording = WatchRecording(sessionId: "session-1", activityType: .run, startedAt: Date())

        await manager.finishInterrupted(recording, points: [], heartRates: [])

        XCTAssertEqual(queuedCount(), 0)
        XCTAssertEqual(savedInterrupted, [])
        XCTAssertEqual(endedEarlyNotices, 0)
    }

    func testLocationAccessFollowsTheAuthorizationAndAccuracy() {
        XCTAssertEqual(WorkoutLocationAccess(status: .notDetermined, accuracy: .fullAccuracy), .notAsked)
        XCTAssertEqual(WorkoutLocationAccess(status: .denied, accuracy: .fullAccuracy), .denied)
        XCTAssertEqual(WorkoutLocationAccess(status: .restricted, accuracy: .reducedAccuracy), .denied)
        XCTAssertEqual(WorkoutLocationAccess(status: .authorizedWhenInUse, accuracy: .reducedAccuracy), .approximate)
        XCTAssertEqual(WorkoutLocationAccess(status: .authorizedAlways, accuracy: .reducedAccuracy), .approximate)
        XCTAssertEqual(WorkoutLocationAccess(status: .authorizedWhenInUse, accuracy: .fullAccuracy), .allowed)
        XCTAssertEqual(WorkoutLocationAccess(status: .authorizedAlways, accuracy: .fullAccuracy), .allowed)
    }

    func testAWorkoutDoesNotStartWithoutPreciseLocation() async {
        for access in [WorkoutLocationAccess.notAsked, .denied, .approximate] {
            manager.locationAccess = access

            await manager.start(.run)

            XCTAssertEqual(manager.phase, .idle, "\(access)")
            XCTAssertNil(manager.activityType, "\(access)")
            XCTAssertNil(manager.errorMessage, "\(access)")
        }
    }
}
