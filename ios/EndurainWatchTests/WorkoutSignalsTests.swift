import CoreLocation
import XCTest

@testable import EndurainWatch

/// When the screens say GPS or heart rate is acquiring, lost or missing,
/// and how the shown speed is smoothed.
final class WorkoutSignalsTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func at(_ second: TimeInterval) -> Date {
        return start.addingTimeInterval(second)
    }

    private func fix(_ second: TimeInterval, speed: CLLocationSpeed = 3, accuracy: CLLocationAccuracy = 5) -> CLLocation {
        return CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: 38.7, longitude: -9.1),
            altitude: 0,
            horizontalAccuracy: accuracy,
            verticalAccuracy: -1,
            course: -1,
            speed: speed,
            timestamp: at(second)
        )
    }

    // MARK: - Shared vectors (test/fixtures/watch_fix_accuracy_vectors.json)

    /// The cases the Wear OS (Kotlin) tests also read, so both watches keep
    /// the same fixes.
    func testKeepsTheFixesWearOSKeeps() throws {
        let vectors = try sharedFixture("watch_fix_accuracy_vectors.json")
        for vector in try sharedCases(vectors, "cases") {
            let accuracy = try XCTUnwrap((vector["horizontalAccuracyMeters"] as? NSNumber)?.doubleValue)
            XCTAssertEqual(
                WorkoutRouteRecorder.isUsable(fix(0, accuracy: accuracy)),
                try XCTUnwrap(vector["usable"] as? Bool),
                vector["name"] as? String ?? ""
            )
        }
        XCTAssertFalse(WorkoutRouteRecorder.isUsable(fix(0, accuracy: .nan)))
        XCTAssertFalse(WorkoutRouteRecorder.isUsable(fix(0, accuracy: .infinity)))
    }

    // MARK: - GPS

    func testGpsIsAcquiringUntilAnAccurateFixArrives() {
        var signals = WorkoutSignals()
        XCTAssertEqual(signals.gps(at: at(0)), .acquiring)

        signals.noteFixes([fix(1, accuracy: 200), fix(2, accuracy: -1)])
        XCTAssertEqual(signals.gps(at: at(2)), .acquiring, "fixes the route would drop do not count")

        signals.noteFixes([fix(3)])
        XCTAssertEqual(signals.gps(at: at(3)), .available)
    }

    func testGpsIsLostWhenFixesStopArriving() {
        var signals = WorkoutSignals()
        signals.noteFixes([fix(5)])

        XCTAssertEqual(signals.gps(at: at(5 + WorkoutSignals.gpsTimeout)), .available)
        XCTAssertEqual(signals.gps(at: at(5 + WorkoutSignals.gpsTimeout + 1)), .lost)

        signals.noteFixes([fix(30)])
        XCTAssertEqual(signals.gps(at: at(30)), .available)
    }

    // MARK: - Heart rate

    func testHeartRateIsAcquiringBeforeTheWorkoutCollectsIt() {
        XCTAssertEqual(WorkoutSignals().heartRate(at: at(600)), .acquiring)
    }

    func testHeartRateIsMissingWhenNoReadingEverArrives() {
        var signals = WorkoutSignals()
        signals.expectHeartRate(from: start)

        XCTAssertEqual(signals.heartRate(at: at(WorkoutSignals.heartRateMissingAfter)), .acquiring)
        XCTAssertEqual(signals.heartRate(at: at(WorkoutSignals.heartRateMissingAfter + 1)), .missing)
    }

    func testAResumeDoesNotRestartTheWaitForTheFirstReading() {
        var signals = WorkoutSignals()
        signals.expectHeartRate(from: start)
        signals.expectHeartRate(from: at(50))

        XCTAssertEqual(signals.heartRate(at: at(61)), .missing)
    }

    func testHeartRateIsUnavailableWhenReadingsStop() {
        var signals = WorkoutSignals()
        signals.expectHeartRate(from: start)
        signals.noteHeartRate(at: at(10))

        XCTAssertEqual(signals.heartRate(at: at(10 + WorkoutSignals.heartRateTimeout)), .available)
        XCTAssertEqual(signals.heartRate(at: at(10 + WorkoutSignals.heartRateTimeout + 1)), .lost)
    }

    func testAResumeGivesTheSensorTimeBeforeItCountsAsLost() {
        var signals = WorkoutSignals()
        signals.expectHeartRate(from: start)
        signals.noteHeartRate(at: at(10))
        // Paused from 20 s to 200 s: no readings meanwhile.
        signals.expectHeartRate(from: at(200))

        XCTAssertEqual(signals.heartRate(at: at(220)), .available)
        XCTAssertEqual(signals.heartRate(at: at(231)), .lost)
    }

    // MARK: - Speed

    func testSpeedIsTheMeanOfTheLastFewSeconds() throws {
        var speed = WorkoutSpeed()
        speed.add([fix(0, speed: 10), fix(1, speed: 2), fix(5, speed: 3), fix(6, speed: 4)])

        // The fix at 0 s is more than the window older than the newest.
        let mean = try XCTUnwrap(speed.metersPerSecond(at: at(6)))
        XCTAssertEqual(mean, 3, accuracy: 0.0001)
    }

    func testSpeedIgnoresFixesWithoutASpeedOrTooInaccurate() throws {
        var speed = WorkoutSpeed()
        speed.add([fix(1, speed: -1), fix(2, speed: 9, accuracy: 200), fix(3, speed: 2)])

        XCTAssertEqual(try XCTUnwrap(speed.metersPerSecond(at: at(3))), 2, accuracy: 0.0001)
    }

    func testSpeedTimesOutAsOnWearOS() throws {
        var speed = WorkoutSpeed()
        speed.add([fix(0, speed: 3)])
        for vector in try sharedCases(try sharedFixture("watch_note_vectors.json"), "speedFreshness") {
            let age = try XCTUnwrap(vector["ageMillis"] as? NSNumber).doubleValue / 1000
            XCTAssertEqual(
                speed.metersPerSecond(at: at(age)) != nil,
                try XCTUnwrap(vector["shown"] as? Bool),
                vector["name"] as? String ?? "")
        }
    }

    func testSpeedIsUnknownOnceTheGpsIsLost() {
        var speed = WorkoutSpeed()
        XCTAssertNil(speed.metersPerSecond(at: at(0)))

        speed.add([fix(1, speed: 3)])
        XCTAssertNotNil(speed.metersPerSecond(at: at(1)))

        speed.reset()
        XCTAssertNil(speed.metersPerSecond(at: at(1)))
    }
}
