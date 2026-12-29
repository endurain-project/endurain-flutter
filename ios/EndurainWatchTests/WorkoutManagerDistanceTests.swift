import CoreLocation
import HealthKit
import XCTest

@testable import EndurainWatch

/// The distance of a workout HealthKit collects none for, which the watch
/// measures along the track.
@MainActor
final class WorkoutManagerDistanceTests: XCTestCase {
    private var directory: URL!
    private var manager: WorkoutManager!
    private let start = Date().addingTimeInterval(-3_600)

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        manager = WorkoutManager(
            store: WatchRecordingStore(directory: directory),
            recoverSession: { nil },
            heartRateSamples: { _ in AsyncThrowingStream { _ in } }
        )
    }

    override func tearDownWithError() throws {
        manager.detach()
        try? FileManager.default.removeItem(at: directory)
    }

    private func at(_ seconds: TimeInterval) -> Date {
        return start.addingTimeInterval(seconds)
    }

    /// A fix every ten seconds, about 11.1 m apart.
    private func fix(_ index: Int) -> CLLocation {
        return CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: 46 + Double(index) * 0.0001, longitude: 8),
            altitude: 1_500,
            horizontalAccuracy: 5,
            verticalAccuracy: 5,
            course: 0,
            speed: 1.11,
            timestamp: at(Double(index) * 10)
        )
    }

    private func attach(_ recording: WatchRecording, points: [WatchRecordedPoint] = []) throws {
        let configuration = WorkoutHealthKit.configuration(for: recording.activityType)
        let session = try HKWorkoutSession(healthStore: manager.healthStore, configuration: configuration)
        let builder = session.associatedWorkoutBuilder()
        builder.dataSource = HKLiveWorkoutDataSource(
            healthStore: manager.healthStore, workoutConfiguration: configuration)
        manager.attach(session: session, builder: builder, recording: recording, points: points, heartRates: [])
        manager.phase = recording.isPaused ? .paused : .running
    }

    private func recording(_ type: WatchActivityType, splitInterval: WatchSplitInterval? = nil) -> WatchRecording {
        return WatchRecording(sessionId: "s", activityType: type, startedAt: start, splitInterval: splitInterval)
    }

    func testAWorkoutWithoutAHealthKitDistanceIsMeasuredAlongItsTrack() throws {
        for type in [WatchActivityType.snowShoeing, .sailing, .surf, .windsurf, .other] {
            try attach(recording(type))
            XCTAssertNil(manager.distanceMeters, type.rawValue)

            manager.record((0...10).map(fix))

            XCTAssertEqual(try XCTUnwrap(manager.distanceMeters, type.rawValue), 111.2, accuracy: 0.5, type.rawValue)
            // Kept with the recording, for a recovery.
            XCTAssertEqual(manager.recording?.distanceMeters, manager.distanceMeters, type.rawValue)
            manager.detach()
        }
    }

    func testAWorkoutHealthKitMeasuresKeepsItsDistance() throws {
        try attach(recording(.run))

        manager.record((0...10).map(fix))

        XCTAssertNil(manager.distanceMeters)
    }

    func testTheWayMovedDuringAPauseIsNoDistance() throws {
        var snowshoeing = recording(.snowShoeing)
        snowshoeing.pause(at: at(55))
        snowshoeing.resume(at: at(95))
        try attach(snowshoeing)

        // Fixes 6 to 9 were taken during the pause.
        manager.record((0...15).map(fix))

        XCTAssertEqual(try XCTUnwrap(manager.distanceMeters), 111.2, accuracy: 0.5)
    }

    func testARecoveredWorkoutGoesOnFromTheTrackItSaved() throws {
        let saved = (0...10).map { WorkoutRouteRecorder.point(from: fix($0), segmentIndex: 0, heartRateBpm: nil) }

        try attach(recording(.sailing), points: saved)

        XCTAssertEqual(try XCTUnwrap(manager.distanceMeters), 111.2, accuracy: 0.5)

        manager.record((11...20).map(fix))

        XCTAssertEqual(try XCTUnwrap(manager.distanceMeters), 222.4, accuracy: 1)
    }

    func testAFixTheActivityCannotReachIsNoDistance() throws {
        try attach(recording(.snowShoeing))
        let jump = CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: 46.1, longitude: 8),
            altitude: 1_500, horizontalAccuracy: 5, verticalAccuracy: 5, timestamp: at(55))

        manager.record((0...5).map(fix) + [jump] + (6...10).map(fix))

        XCTAssertEqual(try XCTUnwrap(manager.distanceMeters), 111.2, accuracy: 0.5)
    }

    func testTheMeasuredDistanceClosesASplit() throws {
        let interval = WatchSplitInterval(unit: .distance, distanceMeters: 100, timeSeconds: 300)
        try attach(recording(.snowShoeing, splitInterval: interval))

        manager.record((0...10).map(fix))
        manager.updateSplits(at: at(100))

        XCTAssertEqual(manager.recording?.splitState.splitIndex, 1)
    }
}
