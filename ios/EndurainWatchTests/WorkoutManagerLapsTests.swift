import HealthKit
import XCTest

@testable import EndurainWatch

/// The Lap press on the watch: a mark in the running workout's recording,
/// saved at once and shown as a card; nothing while the workout is not
/// running or when the press rule ignores it. Checked against a real
/// `HKWorkoutSession` that was never started and a private recording store.
@MainActor
final class WorkoutManagerLapsTests: XCTestCase {
    private var directory: URL!
    private var defaults: UserDefaults!
    private var suiteName: String!
    private var manager: WorkoutManager!
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUp() async throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("WorkoutManagerLapsTests-\(UUID().uuidString)", isDirectory: true)
        suiteName = "WorkoutManagerLapsTests-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        let glance = WorkoutGlanceStore(defaults: defaults, directory: directory.appendingPathComponent("glance")) {}
        manager = WorkoutManager(
            store: WatchRecordingStore(directory: directory.appendingPathComponent("recording", isDirectory: true)),
            glance: glance,
            phoneLink: PhoneLink(
                outbox: HandoffFileStore(directory: directory.appendingPathComponent("outbox", isDirectory: true)),
                defaults: defaults,
                glance: glance
            ),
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

    private func attach(_ recording: WatchRecording, phase: WorkoutManager.Phase) throws {
        let session = try HKWorkoutSession(
            healthStore: manager.healthStore,
            configuration: WorkoutHealthKit.configuration(for: .run)
        )
        manager.attach(
            session: session,
            builder: session.associatedWorkoutBuilder(),
            recording: recording,
            points: [],
            heartRates: []
        )
        manager.phase = phase
    }

    func testARunningWorkoutMarksTheLapSavesItAndShowsItsCard() async throws {
        let recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: start)
        try await manager.writer.begin(recording)
        try attach(recording, phase: .running)

        manager.distanceMeters = 410.5
        manager.lap(at: start.addingTimeInterval(125))
        manager.distanceMeters = 1002.25
        manager.lap(at: start.addingTimeInterval(300))

        let expected = [
            LapMarkData(at: "2027-01-15T08:02:05.000Z", elapsedSeconds: 125, distanceMeters: 410.5),
            LapMarkData(at: "2027-01-15T08:05:00.000Z", elapsedSeconds: 300, distanceMeters: 1002.25),
        ]
        XCTAssertEqual(manager.recording?.laps, expected)
        XCTAssertEqual(
            manager.splitAlerts.shown,
            .lap(WorkoutLap(number: 2, seconds: 175, distanceMeters: 1002.25 - 410.5))
        )
        // Saved at once, so a relaunch keeps the marks.
        let saved = await manager.writer.load()
        XCTAssertEqual(saved?.recording.laps, expected)
    }

    func testTheLapsRunToTheMetricsOfTheMoment() throws {
        try attach(WatchRecording(sessionId: "s", activityType: .run, startedAt: start), phase: .running)
        manager.distanceMeters = 400
        manager.lap(at: start.addingTimeInterval(125))
        manager.distanceMeters = 700

        XCTAssertEqual(manager.laps(at: start.addingTimeInterval(200)), [
            WorkoutLap(number: 1, seconds: 125, distanceMeters: 400),
            WorkoutLap(number: 2, seconds: 75, distanceMeters: 300),
        ])
    }

    func testADoublePressMarksOneLap() throws {
        try attach(WatchRecording(sessionId: "s", activityType: .run, startedAt: start), phase: .running)

        manager.lap(at: start.addingTimeInterval(125))
        manager.lap(at: start.addingTimeInterval(125.4))

        XCTAssertEqual(manager.recording?.laps.count, 1)
    }

    func testAnIgnoredPressKeepsTheCardOfTheLapBefore() throws {
        try attach(WatchRecording(sessionId: "s", activityType: .run, startedAt: start), phase: .running)
        manager.lap(at: start.addingTimeInterval(125))
        let shown = manager.splitAlerts.shown

        manager.lap(at: start.addingTimeInterval(125.4))

        XCTAssertEqual(manager.splitAlerts.shown, shown)
    }

    func testAPausedWorkoutMarksNoLap() throws {
        var recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: start)
        recording.pause(at: start.addingTimeInterval(100))
        try attach(recording, phase: .paused)

        manager.lap(at: start.addingTimeInterval(200))

        XCTAssertEqual(manager.recording?.laps, [])
        XCTAssertNil(manager.splitAlerts.shown)
    }

    func testAWorkoutThatIsEndingMarksNoLap() throws {
        try attach(WatchRecording(sessionId: "s", activityType: .run, startedAt: start), phase: .ending)

        manager.lap(at: start.addingTimeInterval(200))

        XCTAssertEqual(manager.recording?.laps, [])
    }

    func testALapCardReplacesAShownSplitCard() throws {
        try attach(WatchRecording(sessionId: "s", activityType: .run, startedAt: start), phase: .running)
        manager.splitAlerts.present(.split(WorkoutSplitAlert(splitIndex: 1, unit: .distance, value: 300)))

        manager.lap(at: start.addingTimeInterval(125))

        guard case .lap? = manager.splitAlerts.shown else {
            return XCTFail("the lap card did not replace the split card")
        }
    }
}
