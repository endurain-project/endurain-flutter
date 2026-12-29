import CoreLocation
import HealthKit
import XCTest

@testable import EndurainWatch

/// How the watch finishes a workout when HealthKit fails the session or never
/// reports its end, restores one, and keeps its heart-rate log and distance,
/// checked against a real `HKWorkoutSession` that was never started, a fed
/// heart-rate query and a private outbox.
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
    /// The heart-rate queries the manager started, newest last.
    private var heartRateFeeds: [(
        start: Date,
        continuation: AsyncThrowingStream<[HKQuantitySample], Error>.Continuation
    )] = []
    /// How many times the user was told a workout ended early.
    private var endedEarlyNotices = 0

    private var locationManager = FakeLocationManager()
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
        let glance = WorkoutGlanceStore(defaults: defaults, directory: directory.appendingPathComponent("glance")) {}
        store = WatchRecordingStore(directory: directory.appendingPathComponent("recording", isDirectory: true))
        return WorkoutManager(
            store: store,
            glance: glance,
            phoneLink: PhoneLink(outbox: outbox, defaults: defaults, glance: glance),
            location: WorkoutLocationSource(manager: locationManager),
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
            notifyEndedEarly: { [unowned self] in self.endedEarlyNotices += 1 },
            heartRateSamples: { [unowned self] start in
                let (stream, continuation) = AsyncThrowingStream<[HKQuantitySample], Error>.makeStream()
                self.heartRateFeeds.append((start, continuation))
                return stream
            }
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

    private func fix(at date: Date, speed: CLLocationSpeed = 3) -> CLLocation {
        return CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: 41, longitude: -8.6),
            altitude: 0,
            horizontalAccuracy: 5,
            verticalAccuracy: -1,
            course: 0,
            speed: speed,
            timestamp: date
        )
    }

    // As on Wear OS (`aFixCountsByWhenItWasTakenNotWhenItArrived`).
    func testAFixFromBeforeAPauseIsKeptWhenItArrivesDuringThePause() throws {
        try attachSession(phase: .running)
        let start = try XCTUnwrap(manager.recording).startedAt
        func at(_ second: TimeInterval) -> Date { start.addingTimeInterval(second) }

        manager.record([fix(at: at(10))])
        manager.handle(state: .paused, date: at(20), from: sessionId)
        manager.record([fix(at: at(15)), fix(at: at(25))])
        manager.handle(state: .running, date: at(30), from: sessionId)
        manager.record([fix(at: at(28)), fix(at: at(35))])

        XCTAssertEqual(manager.route.points.map { $0.timestamp }, [at(10), at(15), at(35)])
        XCTAssertEqual(manager.route.points.map { $0.segmentIndex }, [0, 0, 1])
    }

    /// HealthKit reports the resume a moment after the fix that caused it.
    func testAnAutomaticResumeStartsAtTheFixThatShowedTheMovement() throws {
        try attachSession(phase: .running)
        let start = try XCTUnwrap(manager.recording).startedAt
        func at(_ second: TimeInterval) -> Date { start.addingTimeInterval(second) }
        manager.autoPause = WorkoutAutoPause(
            settings: WatchAutoPauseSettings(enabled: true, delaySeconds: 5),
            now: start
        )
        manager.record([fix(at: at(10))])
        manager.awaitingAutomaticTransition = true
        manager.handle(state: .paused, date: at(20), from: sessionId)
        XCTAssertEqual(manager.recording?.pausedAutomatically, true)

        manager.record([fix(at: at(30)), fix(at: at(31)), fix(at: at(32))])
        XCTAssertTrue(manager.awaitingAutomaticTransition)
        manager.handle(state: .running, date: at(32.6), from: sessionId)

        XCTAssertEqual(manager.route.points.map { $0.timestamp }, [at(10), at(32)])
        XCTAssertEqual(manager.route.points.map { $0.segmentIndex }, [0, 1])
        let pause = try XCTUnwrap(manager.recording?.pauses.first)
        // The detector times stillness in whole milliseconds.
        XCTAssertEqual(pause.start.timeIntervalSince(at(10)), 0, accuracy: 0.001)
        XCTAssertEqual(pause.end, at(32))
    }

    func testAPauseReportedWhileEndingDoesNotReopenTheWorkout() async throws {
        try attachSession(phase: .ending)

        manager.handle(state: .paused, date: Date(), from: sessionId)

        XCTAssertEqual(manager.phase, .ending)
        // The clock still stops where HealthKit paused it.
        XCTAssertEqual(manager.recording?.isPaused, true)

        manager.handle(state: .ended, date: Date(), from: sessionId)
        await waitForFinished()

        XCTAssertEqual(queuedCount(), 1)
        XCTAssertNil(manager.errorMessage)
        XCTAssertEqual(endedEarlyNotices, 0)
    }

    func testAPauseOrEndWhileCollectionBeginsStands() throws {
        for (phase, expected) in [
            (WorkoutManager.Phase.starting, WorkoutManager.Phase.running),
            (.paused, .paused),
            (.ending, .ending)
        ] {
            try attachSession(phase: phase)

            manager.collectionBegan(at: Date())

            XCTAssertEqual(manager.phase, expected)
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

    private func signIn(_ account: WatchAccount?) {
        var settings = WatchSettings(autoPause: .disabled, measurementSystem: nil)
        settings.account = account
        manager.phoneLink.receive(applicationContext: WatchProtocol.settingsContext(settings))
    }

    private func queuedSession() throws -> [String: Any] {
        let entry = try XCTUnwrap(try outbox.entries().first)
        let envelope = try XCTUnwrap(
            JSONSerialization.jsonObject(with: Data(contentsOf: entry.url)) as? [String: Any]
        )
        return try XCTUnwrap(envelope["session"] as? [String: Any])
    }

    func testAWorkoutBelongsToTheAccountSignedInWhenItStartedRecording() async throws {
        let first = WatchAccount(origin: "https://a.example.test", profileId: "https://a.example.test#1")
        signIn(first)
        let session = try makeSession()
        manager.adopt(session, in: .running, saved: nil)
        // The phone switches account before the workout ends.
        signIn(WatchAccount(origin: "https://b.example.test", profileId: "https://b.example.test#2"))

        await manager.handleSessionFailure(SessionFailure(), from: ObjectIdentifier(session))

        let queued = try queuedSession()
        XCTAssertEqual(queued["connectionOrigin"] as? String, first.origin)
        XCTAssertEqual(queued["connectionProfileId"] as? String, first.profileId)
    }

    func testARecoveredWorkoutKeepsItsAccountAfterThePhoneSignsOut() async throws {
        let account = WatchAccount(origin: "https://a.example.test", profileId: "https://a.example.test#1")
        let recording = WatchRecording(
            sessionId: "session-1",
            activityType: .run,
            startedAt: Date().addingTimeInterval(-60),
            account: account
        )
        signIn(nil)
        let session = try makeSession()
        manager.adopt(session, in: .running, saved: (recording, [], []))

        await manager.handleSessionFailure(SessionFailure(), from: ObjectIdentifier(session))

        XCTAssertEqual(try queuedSession()["connectionProfileId"] as? String, account.profileId)
    }

    func testAWorkoutStartedWithoutAnAccountNamesNone() async throws {
        signIn(nil)
        let session = try makeSession()
        manager.adopt(session, in: .running, saved: nil)

        await manager.handleSessionFailure(SessionFailure(), from: ObjectIdentifier(session))

        let queued = try queuedSession()
        XCTAssertNil(queued["connectionOrigin"])
        XCTAssertNil(queued["connectionProfileId"])
    }

    func testAPausedWorkoutIsFinishedToo() async throws {
        try attachSession(phase: .paused)

        await manager.handleSessionFailure(SessionFailure(), from: sessionId)

        guard case .finished = manager.phase else {
            return XCTFail("expected a finished workout, got \(manager.phase)")
        }
        XCTAssertEqual(queuedCount(), 1)
    }

    private static let stopped = String(localized: "The workout session stopped unexpectedly.")
    private static let endedByAnotherApp = String(localized: "Another app started a workout, which ended this one.")

    func testAWorkoutAnotherAppEndsSaysSoAndNotifies() async throws {
        try attachSession(phase: .running)

        await manager.handleSessionFailure(HKError(.errorAnotherWorkoutSessionStarted), from: sessionId)

        guard case .finished = manager.phase else {
            return XCTFail("expected a finished workout, got \(manager.phase)")
        }
        XCTAssertEqual(manager.errorMessage, Self.endedByAnotherApp)
        XCTAssertEqual(queuedCount(), 1)
        XCTAssertEqual(endedEarlyNotices, 1)
    }

    func testAnotherAppsWorkoutDuringTheCountdownSaysSo() async throws {
        let session = try manager.preparation.prepare(.run).session
        manager.phase = .countingDown(endsAt: Date().addingTimeInterval(10))

        await manager.handleSessionFailure(
            HKError(.errorAnotherWorkoutSessionStarted),
            from: ObjectIdentifier(session)
        )

        XCTAssertEqual(manager.phase, .idle)
        XCTAssertEqual(manager.errorMessage, Self.endedByAnotherApp)
        // Nothing was saved.
        XCTAssertEqual(endedEarlyNotices, 0)
    }

    func testAFailedSessionNotifiesOnceItsEndIsReportedToo() async throws {
        try attachSession(phase: .running)

        // HealthKit reports the failure first and then the end.
        let manager = try XCTUnwrap(manager)
        let id = try XCTUnwrap(sessionId)
        let failure = Task { await manager.handleSessionFailure(SessionFailure(), from: id) }
        let end = Task { manager.handle(state: .ended, date: Date(), from: id) }
        await failure.value
        await end.value
        await waitForFinished()

        XCTAssertEqual(manager.errorMessage, Self.stopped)
        manager.dismissError()
        XCTAssertNil(manager.errorMessage, "told more than once")
        XCTAssertEqual(queuedCount(), 1)
        XCTAssertEqual(endedEarlyNotices, 1)
    }

    func testASessionThatEndsWithoutAnErrorIsAnnounced() async throws {
        try attachSession(phase: .paused)

        manager.handle(state: .ended, date: Date(), from: sessionId)
        await waitForFinished()

        XCTAssertEqual(manager.errorMessage, Self.stopped)
        XCTAssertEqual(queuedCount(), 1)
        XCTAssertEqual(endedEarlyNotices, 1)
    }

    func testAWorkoutTheUserEndsIsNotAnnounced() async throws {
        try attachSession(phase: .ending)

        manager.handle(state: .ended, date: Date(), from: sessionId)
        await waitForFinished()

        XCTAssertNil(manager.errorMessage)
        XCTAssertEqual(queuedCount(), 1)
        XCTAssertEqual(endedEarlyNotices, 0)
    }

    func testAFailedSessionThatCannotBeQueuedIsNotAnnouncedAsSaved() async throws {
        try attachSession(phase: .running)
        try blockOutbox()

        await manager.handleSessionFailure(SessionFailure(), from: sessionId)

        XCTAssertEqual(endedEarlyNotices, 0)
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

    func testAFinishedWorkoutIsTheLastOneTheWidgetsShow() async throws {
        try attachSession(phase: .running)
        XCTAssertNil(manager.glance.load().lastWorkout)

        await manager.finish(at: Date())

        XCTAssertEqual(manager.glance.load().lastWorkout?.activityType, .run)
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
        let session = try manager.preparation.prepare(.run).session
        manager.phase = .countingDown(endsAt: Date().addingTimeInterval(10))

        await manager.handleSessionFailure(SessionFailure(), from: ObjectIdentifier(session))

        XCTAssertEqual(manager.phase, .idle)
        XCTAssertNil(manager.preparation.current)
        XCTAssertNil(manager.activityType)
        XCTAssertNotNil(manager.errorMessage)
        XCTAssertEqual(queuedCount(), 0)
    }

    func testAFailureOfTheSessionBeingStartedCleansUp() async throws {
        let session = try manager.preparation.prepare(.run).session
        manager.phase = .starting

        await manager.handleSessionFailure(SessionFailure(), from: ObjectIdentifier(session))

        XCTAssertEqual(manager.phase, .idle)
        XCTAssertNil(manager.preparation.current)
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
            WatchHeartRateReading(timestamp: start.addingTimeInterval(30), bpm: 140),
            WatchHeartRateReading(timestamp: start.addingTimeInterval(60), bpm: 150),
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
        try blockOutbox()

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

    // MARK: - A workout that could not be queued

    /// Puts a file where the outbox folder goes, which makes every save fail.
    private func blockOutbox() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data().write(to: directory.appendingPathComponent("outbox"))
    }

    private func unblockOutbox() throws {
        try FileManager.default.removeItem(at: directory.appendingPathComponent("outbox"))
    }

    func testAWorkoutThatStillCannotBeQueuedKeepsTheNextOneFromReplacingIt() async throws {
        try attachSession(phase: .running)
        try blockOutbox()
        await manager.finish(at: Date())
        manager.dismissError()
        manager.dismissSummary()

        // In a task: a start that is not held back waits for Health access.
        let start = Task { await manager.start(.ride) }
        await waitUntil { self.manager.errorMessage != nil }

        XCTAssertEqual(
            manager.errorMessage,
            String(localized: "The workout could not be queued for your iPhone. It will be retried.")
        )
        XCTAssertEqual(manager.phase, .idle)
        let kept = await manager.writer.load()
        XCTAssertEqual(kept?.recording.sessionId, "session-1")
        start.cancel()
    }

    func testAKeptWorkoutIsQueuedAsItEnded() async throws {
        try attachSession(phase: .running)
        let endedAt = Date()
        try blockOutbox()
        await manager.finish(at: endedAt)
        XCTAssertEqual(queuedCount(), 0)

        try unblockOutbox()
        let isQueued = await manager.queueKeptWorkout()

        XCTAssertTrue(isQueued)
        XCTAssertNil(manager.keptHandoff)
        XCTAssertEqual(try queuedSession()["endedAt"] as? String, WatchProtocol.timestamp(endedAt))
        // The user ended it, so nothing tells them it ended early.
        XCTAssertEqual(endedEarlyNotices, 0)
        XCTAssertEqual(savedInterrupted, [])
        let left = await manager.writer.load()
        XCTAssertNil(left)
    }

    func testAKeptInterruptedWorkoutIsAnnouncedAndSavedToHealthOnceQueued() async throws {
        _ = try interruptedWorkout()
        recoveryAnswers = [.success(nil)]
        try blockOutbox()
        manager.restoreUnfinishedRecording()
        await waitUntil { self.manager.errorMessage != nil && self.manager.phase == .idle }
        XCTAssertEqual(manager.phase, .idle)
        XCTAssertEqual(endedEarlyNotices, 0)

        try unblockOutbox()
        let isQueued = await manager.queueKeptWorkout()
        await waitUntil { self.savedInterrupted == ["session-1"] }

        XCTAssertTrue(isQueued)
        XCTAssertEqual(queuedCount(), 1)
        XCTAssertEqual(savedInterrupted, ["session-1"])
        XCTAssertEqual(endedEarlyNotices, 1)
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

    /// The Action button and Siri start a workout without the start screen,
    /// which the notice of the failed restore covers.
    func testAStartKeepsTheRecordingOfAFailedRestore() async throws {
        _ = try interruptedWorkout()
        recoveryAnswers = []
        manager.restoreUnfinishedRecording()
        await waitUntil { self.manager.errorMessage != nil }

        var hasReturned = false
        // In a task: a start that is not held back waits for Health access.
        let start = Task {
            await manager.start(.ride)
            hasReturned = true
        }
        await waitUntil { hasReturned }

        XCTAssertTrue(hasReturned)
        XCTAssertEqual(manager.phase, .idle)
        let kept = await manager.writer.load()
        XCTAssertEqual(kept?.recording.sessionId, "session-1")
        // The notice still offers another try.
        XCTAssertTrue(manager.restoreFailed)
        XCTAssertEqual(manager.errorMessage, WorkoutManager.restoreFailedMessage)
        start.cancel()
    }

    func testAnEmptyInterruptedWorkoutIsDropped() async throws {
        let recording = WatchRecording(sessionId: "session-1", activityType: .run, startedAt: Date())

        await manager.finishInterrupted(recording, points: [], heartRates: [])

        XCTAssertEqual(queuedCount(), 0)
        XCTAssertEqual(savedInterrupted, [])
        XCTAssertEqual(endedEarlyNotices, 0)
    }

    // MARK: - Heart-rate log

    private func heartRateSample(_ bpm: Double, at date: Date) -> HKQuantitySample {
        return HKQuantitySample(
            type: HKQuantityType(.heartRate),
            quantity: HKQuantity(unit: HKUnit.count().unitDivided(by: .minute()), doubleValue: bpm),
            start: date,
            end: date
        )
    }

    private func loggedBpm() -> [Int] {
        return manager.route.heartRates.map { $0.bpm }
    }

    func testEverySampleOfADeliveryIsLoggedInTimeOrder() async throws {
        try attachSession(phase: .running)
        let start = try XCTUnwrap(manager.recording?.startedAt)
        let feed = try XCTUnwrap(heartRateFeeds.last)
        XCTAssertEqual(feed.start, start, "the query starts at the workout start")

        feed.continuation.yield([
            heartRateSample(131, at: start.addingTimeInterval(20)),
            heartRateSample(120.4, at: start.addingTimeInterval(10)),
            heartRateSample(125, at: start.addingTimeInterval(15)),
        ])
        await waitUntil { self.loggedBpm().count == 3 }

        XCTAssertEqual(loggedBpm(), [120, 125, 131])
    }

    func testARecoveredWorkoutKeepsItsLogAndSkipsSamplesAlreadyLogged() async throws {
        let session = try makeSession()
        let start = Date().addingTimeInterval(-600)
        let recording = WatchRecording(sessionId: "session-1", activityType: .run, startedAt: start)
        let saved = [
            WatchHeartRateReading(timestamp: start.addingTimeInterval(30), bpm: 140),
            WatchHeartRateReading(timestamp: start.addingTimeInterval(60), bpm: 150),
        ]

        manager.adopt(session, in: .paused, saved: (recording, [], saved))
        XCTAssertEqual(manager.route.heartRates, saved)

        // A recovered query delivers the whole workout again; the pause the
        // workout was recovered in started after these samples.
        let feed = try XCTUnwrap(heartRateFeeds.last)
        XCTAssertEqual(feed.start, start)
        feed.continuation.yield([
            heartRateSample(140, at: start.addingTimeInterval(30)),
            heartRateSample(145, at: start.addingTimeInterval(45)),
            heartRateSample(150, at: start.addingTimeInterval(60)),
            heartRateSample(160, at: start.addingTimeInterval(80)),
        ])
        await waitUntil { self.loggedBpm().count == 3 }

        XCTAssertEqual(loggedBpm(), [140, 150, 160])
    }

    func testFinishingTheWorkoutStopsTheHeartRateQuery() async throws {
        try attachSession(phase: .running)
        let feed = try XCTUnwrap(heartRateFeeds.last)

        await manager.finish(at: Date())
        await waitUntil {
            if case .terminated = feed.continuation.yield([]) { return true }
            return false
        }

        guard case .terminated = feed.continuation.yield([]) else {
            return XCTFail("the query still runs")
        }
    }

    // MARK: - Distance

    func testAttachRestoresTheLastDistance() throws {
        let session = try makeSession()
        var recording = WatchRecording(sessionId: "session-1", activityType: .run, startedAt: Date())
        recording.noteDistance(1234.5)

        manager.attach(
            session: session,
            builder: session.associatedWorkoutBuilder(),
            recording: recording,
            points: [],
            heartRates: []
        )

        XCTAssertEqual(manager.distanceMeters, 1234.5)
    }

    func testTheDistanceIsSavedEachTimeItPassesAnotherHundredMeters() async throws {
        try attachSession(phase: .running)

        manager.keepDistance(99)
        let below = await manager.writer.load()
        XCTAssertNil(below?.recording.distanceMeters)

        manager.keepDistance(100)
        let crossed = await manager.writer.load()
        XCTAssertEqual(crossed?.recording.distanceMeters, 100)

        manager.keepDistance(199)
        let within = await manager.writer.load()
        XCTAssertEqual(within?.recording.distanceMeters, 100)
        XCTAssertEqual(manager.recording?.distanceMeters, 199)

        manager.keepDistance(250)
        let next = await manager.writer.load()
        XCTAssertEqual(next?.recording.distanceMeters, 250)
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
        for (access, status, accuracy) in [
            (WorkoutLocationAccess.notAsked, CLAuthorizationStatus.notDetermined, CLAccuracyAuthorization.fullAccuracy),
            (.denied, .denied, .fullAccuracy),
            (.approximate, .authorizedWhenInUse, .reducedAccuracy)
        ] {
            locationManager = FakeLocationManager()
            locationManager.status = status
            locationManager.accuracy = accuracy
            manager = makeManager(endTimeout: .seconds(60))
            XCTAssertEqual(manager.locationAccess, access)

            await manager.start(.run)

            XCTAssertEqual(manager.phase, .idle, "\(access)")
            XCTAssertNil(manager.activityType, "\(access)")
            XCTAssertNil(manager.errorMessage, "\(access)")
        }
    }
}
