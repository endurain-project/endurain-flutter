import HealthKit
import XCTest

@testable import EndurainWatch

/// What a workout whose HealthKit session is gone is saved to Health with:
/// the pauses and the distance, worked out from what the watch stored.
final class InterruptedWorkoutTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func at(_ second: TimeInterval) -> Date {
        return start.addingTimeInterval(second)
    }

    private func makeRecording(_ type: WatchActivityType = .run) -> WatchRecording {
        return WatchRecording(sessionId: "session-1", activityType: type, startedAt: start)
    }

    private func point(at second: TimeInterval, latitude: Double, segment: Int = 0) -> WatchRecordedPoint {
        return WatchRecordedPoint(
            timestamp: at(second),
            latitude: latitude,
            longitude: -8.6,
            segmentIndex: segment
        )
    }

    // MARK: - Pause history

    func testARecordingKeepsWhenItWasPaused() {
        var recording = makeRecording()
        recording.pause(at: at(60))
        recording.resume(at: at(90))
        recording.pause(at: at(200), automatically: true)

        XCTAssertEqual(recording.pauses, [DateInterval(start: at(60), end: at(90))])
        XCTAssertEqual(recording.pausedAt, at(200))
    }

    func testAResumeDatedBeforeThePauseGivesAnEmptyPause() {
        var recording = makeRecording()
        recording.pause(at: at(60))
        recording.resume(at: at(50))

        XCTAssertEqual(recording.pauses, [DateInterval(start: at(60), duration: 0)])
    }

    func testThePauseHistorySurvivesSaving() throws {
        var recording = makeRecording()
        recording.pause(at: at(60))
        recording.resume(at: at(90))
        recording.pause(at: at(200))

        let decoded = try JSONDecoder().decode(
            WatchRecording.self,
            from: JSONEncoder().encode(recording)
        )

        XCTAssertEqual(decoded, recording)
    }

    func testARecordingSavedWithoutAPauseHistoryStillLoads() throws {
        let encoded = try JSONEncoder().encode(makeRecording())
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        json["pauses"] = nil
        json["pausedAt"] = nil

        let decoded = try JSONDecoder().decode(
            WatchRecording.self,
            from: JSONSerialization.data(withJSONObject: json)
        )

        XCTAssertEqual(decoded.pauses, [])
        XCTAssertNil(decoded.pausedAt)
    }

    // MARK: - Account

    func testTheAccountTheWorkoutStartedWithSurvivesSaving() throws {
        let account = WatchAccount(
            origin: "https://endurain.example.test",
            profileId: "https://endurain.example.test#profile-1"
        )
        let recording = WatchRecording(sessionId: "session-1", activityType: .run, startedAt: start, account: account)

        let decoded = try JSONDecoder().decode(
            WatchRecording.self,
            from: JSONEncoder().encode(recording)
        )

        XCTAssertEqual(decoded.account, account)
        XCTAssertEqual(decoded, recording)
    }

    func testARecordingSavedBeforeWorkoutsKeptAnAccountLoadsWithoutOne() throws {
        let encoded = try JSONEncoder().encode(makeRecording())
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        XCTAssertNil(json["account"])

        let decoded = try JSONDecoder().decode(
            WatchRecording.self,
            from: JSONSerialization.data(withJSONObject: json)
        )

        XCTAssertNil(decoded.account)
    }

    // MARK: - Events

    func testEveryPauseIsAPauseAndAResumeEvent() {
        var recording = makeRecording()
        recording.pause(at: at(60))
        recording.resume(at: at(90))

        let events = InterruptedWorkout.events(of: recording, endedAt: at(300))

        XCTAssertEqual(events.map(\.type), [.pause, .resume])
        XCTAssertEqual(events.map(\.dateInterval.start), [at(60), at(90)])
    }

    func testAPauseStillOpenAtTheEndHasNoResume() {
        var recording = makeRecording()
        recording.pause(at: at(60))

        let events = InterruptedWorkout.events(of: recording, endedAt: at(100))

        XCTAssertEqual(events.map(\.type), [.pause])
    }

    func testEventsAfterTheLastPointAreLeftOut() {
        // The workout ends at its last point, which can be before the pause.
        var recording = makeRecording()
        recording.pause(at: at(60))
        recording.resume(at: at(90))
        recording.pause(at: at(200))

        let events = InterruptedWorkout.events(of: recording, endedAt: at(80))

        XCTAssertEqual(events.map(\.type), [.pause])
        XCTAssertEqual(events.map(\.dateInterval.start), [at(60)])
    }

    // MARK: - Distance

    func testEachSegmentIsOneDistanceSample() {
        // 0.001 degrees of latitude is about 111 m. The gap between the two
        // segments, covered while paused, does not count.
        let points = [
            point(at: 0, latitude: 41.000), point(at: 30, latitude: 41.001), point(at: 60, latitude: 41.002),
            point(at: 120, latitude: 41.010, segment: 1), point(at: 150, latitude: 41.011, segment: 1),
        ]

        let samples = InterruptedWorkout.distanceSamples(of: makeRecording(), points: points)

        XCTAssertEqual(samples.map(\.startDate), [at(0), at(120)])
        XCTAssertEqual(samples.map(\.endDate), [at(60), at(150)])
        let meters = samples.map { $0.quantity.doubleValue(for: .meter()) }
        XCTAssertEqual(meters[0], 222, accuracy: 2)
        XCTAssertEqual(meters[1], 111, accuracy: 1)
    }

    func testFixesInsideAPauseAreNoDistance() {
        // Auto-pause dates the pause back to when movement stopped, so fixes
        // up to the pause being noticed still carry the running segment.
        var recording = makeRecording()
        recording.pause(at: at(20), automatically: true)
        recording.resume(at: at(60))
        let points = [
            point(at: 0, latitude: 41.0),
            point(at: 20, latitude: 41.001),
            point(at: 30, latitude: 41.0012),
            point(at: 40, latitude: 41.0009),
            point(at: 60, latitude: 41.002, segment: 1),
            point(at: 80, latitude: 41.003, segment: 1),
        ]

        let samples = InterruptedWorkout.distanceSamples(of: recording, points: points)

        XCTAssertEqual(samples.map(\.endDate), [at(20), at(80)])
        XCTAssertEqual(samples[0].quantity.doubleValue(for: .meter()), 111, accuracy: 1)
    }

    func testFixesAfterAnOpenPauseAreNoDistance() {
        var recording = makeRecording()
        recording.pause(at: at(20), automatically: true)
        let points = [
            point(at: 0, latitude: 41.0),
            point(at: 20, latitude: 41.001),
            point(at: 40, latitude: 41.0015),
        ]

        let samples = InterruptedWorkout.distanceSamples(of: recording, points: points)

        XCTAssertEqual(samples.map(\.endDate), [at(20)])
    }

    func testASegmentThatCoversNoDistanceHasNoSample() {
        let points = [
            point(at: 0, latitude: 41),
            point(at: 60, latitude: 41.1, segment: 1), point(at: 90, latitude: 41.1, segment: 1),
        ]

        XCTAssertEqual(InterruptedWorkout.distanceSamples(of: makeRecording(), points: points), [])
    }

    func testARideIsCyclingDistance() {
        let points = [point(at: 0, latitude: 41), point(at: 30, latitude: 41.001)]

        let ride = InterruptedWorkout.distanceSamples(of: makeRecording(.ride), points: points)
        let mountainBike = InterruptedWorkout.distanceSamples(of: makeRecording(.mtbRide), points: points)
        let walk = InterruptedWorkout.distanceSamples(of: makeRecording(.walk), points: points)
        let swim = InterruptedWorkout.distanceSamples(of: makeRecording(.openWaterSwimming), points: points)

        XCTAssertEqual(ride.map(\.quantityType), [HKQuantityType(.distanceCycling)])
        XCTAssertEqual(mountainBike.map(\.quantityType), [HKQuantityType(.distanceCycling)])
        XCTAssertEqual(walk.map(\.quantityType), [HKQuantityType(.distanceWalkingRunning)])
        XCTAssertEqual(swim.map(\.quantityType), [HKQuantityType(.distanceSwimming)])
    }
}
