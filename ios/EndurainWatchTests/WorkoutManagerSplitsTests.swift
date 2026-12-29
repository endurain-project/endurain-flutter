import HealthKit
import XCTest

@testable import EndurainWatch

/// How the recorder alerts splits: the interval a workout starts with, the
/// displayed distance and moving time it feeds the splits, nothing while
/// paused, and a recovered workout carrying on from its saved splits.
/// Checked against a real `HKWorkoutSession` that was never started and a
/// private recording store.
@MainActor
final class WorkoutManagerSplitsTests: XCTestCase {
    private var directory: URL!
    private var defaults: UserDefaults!
    private var suiteName: String!
    private var glance: WorkoutGlanceStore!
    private var phoneLink: PhoneLink!
    private var manager: WorkoutManager!

    private let kilometer = WatchSplitInterval(unit: .distance, distanceMeters: 1000, timeSeconds: 300)

    override func setUp() async throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("WorkoutManagerSplitsTests-\(UUID().uuidString)", isDirectory: true)
        suiteName = "WorkoutManagerSplitsTests-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        glance = WorkoutGlanceStore(defaults: defaults, directory: directory.appendingPathComponent("glance")) {}
        phoneLink = PhoneLink(
            outbox: HandoffFileStore(directory: directory.appendingPathComponent("outbox", isDirectory: true)),
            defaults: defaults,
            glance: glance
        )
        manager = WorkoutManager(
            store: WatchRecordingStore(directory: directory.appendingPathComponent("recording", isDirectory: true)),
            glance: glance,
            phoneLink: phoneLink,
            recoverSession: { nil },
            heartRateSamples: { _ in AsyncThrowingStream { _ in } }
        )
    }

    override func tearDown() async throws {
        manager.detach()
        manager = nil
        try? FileManager.default.removeItem(at: directory)
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func makeSession() throws -> HKWorkoutSession {
        return try HKWorkoutSession(
            healthStore: manager.healthStore,
            configuration: WorkoutHealthKit.configuration(for: .run)
        )
    }

    private func attach(_ recording: WatchRecording, phase: WorkoutManager.Phase) throws {
        let session = try makeSession()
        manager.attach(
            session: session,
            builder: session.associatedWorkoutBuilder(),
            recording: recording,
            points: [],
            heartRates: []
        )
        manager.phase = phase
    }

    private func receiveSplits(_ payload: String) {
        var settings = WatchSettings(autoPause: .disabled, measurementSystem: nil)
        settings.splitIntervals = payload
        phoneLink.receive(applicationContext: WatchProtocol.settingsContext(settings))
    }

    func testANewWorkoutTakesThePhonesSplitInTheUnitsOfTheScreens() {
        XCTAssertEqual(
            manager.splitInterval(for: .ride),
            WatchSplitInterval(unit: .distance, distanceMeters: WorkoutFormat.usesMiles(phoneChoice: nil) ? 8046.72 : 5000, timeSeconds: 300)
        )

        receiveSplits(#"{"run":{"unit":"time","distanceMeters":1000.0,"timeSeconds":600}}"#)
        glance.saveUsesMiles(true)

        XCTAssertEqual(
            manager.splitInterval(for: .run),
            WatchSplitInterval(unit: .time, distanceMeters: 1000, timeSeconds: 600)
        )
        XCTAssertEqual(manager.splitInterval(for: .walk).distanceMeters, 1609.344, accuracy: 1e-9)
    }

    func testTheRunningWorkoutsDistanceAndMovingTimeAlertASplit() async throws {
        let start = Date().addingTimeInterval(-600)
        let recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: start, splitInterval: kilometer)
        try await manager.writer.begin(recording)
        try attach(recording, phase: .running)

        manager.distanceMeters = 800
        manager.updateSplits(at: start.addingTimeInterval(240))
        XCTAssertNil(manager.splitAlerts.shown)

        manager.distanceMeters = 1100
        manager.updateSplits(at: start.addingTimeInterval(330))

        XCTAssertEqual(manager.splitAlerts.shown, .split(WorkoutSplitAlert(splitIndex: 1, unit: .distance, value: 300)))
        XCTAssertEqual(manager.recording?.splitState.splitIndex, 1)
        // Saved at once, so a relaunch does not alert it again.
        let saved = await manager.writer.load()
        XCTAssertEqual(saved?.recording.splitState, manager.recording?.splitState)
        XCTAssertEqual(saved?.recording.splitInterval, kilometer)
    }

    func testAPausedWorkoutAlertsNoSplit() throws {
        let start = Date().addingTimeInterval(-600)
        var recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: start, splitInterval: kilometer)
        recording.pause(at: start.addingTimeInterval(300))
        try attach(recording, phase: .paused)

        manager.distanceMeters = 1500
        manager.updateSplits(at: start.addingTimeInterval(500))

        XCTAssertNil(manager.splitAlerts.shown)
        XCTAssertEqual(manager.recording?.splitState, WatchSplitState())
    }

    func testAWorkoutRecoveredWithoutItsSavedRecordingStartsItsOwnSplits() throws {
        receiveSplits(#"{"run":{"unit":"time","distanceMeters":1000.0,"timeSeconds":600}}"#)

        manager.adopt(try makeSession(), in: .running, saved: nil)

        XCTAssertEqual(manager.recording?.splitInterval, manager.splitInterval(for: .run))
    }

    func testARecoveredWorkoutKeepsItsSplitsAndDoesNotAlertOneTwice() throws {
        let start = Date().addingTimeInterval(-900)
        var recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: start, splitInterval: kilometer)
        let progress = WatchSplitState(
            splitIndex: 2,
            boundaryDistanceMeters: 2000,
            boundarySeconds: 600,
            lastDistanceMeters: 2500,
            lastSeconds: 750
        )
        recording.noteDistance(2500)
        recording.noteSplitState(progress)
        // The phone changed its split meanwhile: the workout keeps its own.
        receiveSplits(#"{"run":{"unit":"distance","distanceMeters":400.0,"timeSeconds":300}}"#)

        manager.adopt(try makeSession(), in: .running, saved: (recording, [], []))
        manager.updateSplits(at: Date())

        XCTAssertEqual(manager.recording?.splitInterval, kilometer)
        XCTAssertEqual(manager.recording?.splitState.splitIndex, 2)
        XCTAssertNil(manager.splitAlerts.shown)

        manager.distanceMeters = 3100
        manager.updateSplits(at: Date())

        guard case .split(let alert)? = manager.splitAlerts.shown else {
            return XCTFail("no split card shown")
        }
        XCTAssertEqual(alert.splitIndex, 3)
    }

    func testARecoveredWorkoutSavedBeforeSplitAlertsAlertsNone() throws {
        let start = Date().addingTimeInterval(-900)
        let recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: start)

        manager.adopt(try makeSession(), in: .running, saved: (recording, [], []))
        manager.distanceMeters = 5000
        manager.updateSplits(at: Date())

        XCTAssertNil(manager.recording?.splitInterval)
        XCTAssertNil(manager.splitAlerts.shown)
    }

    func testTheCardGoesAfterAFewSecondsAndWithTheWorkout() {
        XCTAssertEqual(WorkoutSplitAlerts.cardDuration, .seconds(5))
        let alerts = WorkoutSplitAlerts()

        alerts.present(.split(WorkoutSplitAlert(splitIndex: 1, unit: .distance, value: 300)))
        XCTAssertNotNil(alerts.shown)

        alerts.stop()
        XCTAssertNil(alerts.shown)
    }
}
