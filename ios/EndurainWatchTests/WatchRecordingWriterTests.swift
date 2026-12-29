import CoreLocation
import HealthKit
import XCTest

@testable import EndurainWatch

/// The serial writer the workout manager hands its disk work to: operations
/// run in the order they were requested, points whose write failed are
/// saved ahead of the next batch, and a handoff forgets the workout it sent.
final class WatchRecordingWriterTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private var directory: URL!
    private var store: WatchRecordingStore!
    private var writer: WatchRecordingWriter!

    override func setUp() {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("WatchRecordingWriterTests-\(UUID().uuidString)", isDirectory: true)
        store = WatchRecordingStore(directory: directory)
        writer = WatchRecordingWriter(store: store)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: directory)
    }

    private var recording: WatchRecording {
        return WatchRecording(sessionId: "session-1", activityType: .run, startedAt: start)
    }

    private func point(_ second: TimeInterval) -> WatchRecordedPoint {
        return WatchRecordedPoint(
            timestamp: start.addingTimeInterval(second),
            latitude: 41,
            longitude: -8.6,
            segmentIndex: 0
        )
    }

    func testOperationsRunInTheOrderTheyWereRequested() async throws {
        try await writer.begin(recording)
        writer.postPoints([point(0)])
        writer.postClear()
        let next = WatchRecording(sessionId: "session-2", activityType: .ride, startedAt: start)
        try await writer.begin(next)
        writer.postPoints([point(1)])

        let saved = await writer.load()
        XCTAssertEqual(saved?.recording.sessionId, "session-2")
        XCTAssertEqual(saved?.points, [point(1)])
    }

    func testPointsWhoseWriteFailedAreSavedAheadOfTheNextBatch() async throws {
        // Nothing on disk yet, so this append fails.
        writer.postPoints([point(0)])
        _ = await writer.load()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try store.update(recording)

        writer.postPoints([point(1)])

        let saved = await writer.load()
        XCTAssertEqual(saved?.points, [point(0), point(1)])
    }

    func testANewRecordingDropsPointsOfTheOldOneThatFailedToSave() async throws {
        writer.postPoints([point(0)])
        try await writer.begin(recording)

        writer.postPoints([point(5)])

        let saved = await writer.load()
        XCTAssertEqual(saved?.points, [point(5)])
    }

    private func reading(_ second: TimeInterval) -> WatchHeartRateReading {
        return WatchHeartRateReading(timestamp: start.addingTimeInterval(second), bpm: 120 + Int(second))
    }

    func testHeartRateReadingsWhoseWriteFailedAreSavedAheadOfTheNextBatch() async throws {
        // Nothing on disk yet, so this append fails.
        writer.postHeartRates([reading(0)])
        _ = await writer.load()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try store.update(recording)

        writer.postHeartRates([reading(1)])

        let saved = await writer.load()
        XCTAssertEqual(saved?.heartRates, [reading(0), reading(1)])
    }

    func testAHandOffAndAClearForgetTheHeartRateReadings() async throws {
        try await writer.begin(recording)
        writer.postHeartRates([reading(0)])
        let handedOff = expectation(description: "handed off")
        writer.postHandOff({}, completion: { _ in handedOff.fulfill() })
        await fulfillment(of: [handedOff], timeout: 5)
        let afterHandOff = await writer.load()
        XCTAssertNil(afterHandOff)

        try await writer.begin(recording)
        writer.postHeartRates([reading(1)])
        writer.postClear()
        let afterClear = await writer.load()
        XCTAssertNil(afterClear)
    }

    private struct HandOffFailure: Error {}

    func testAHandOffRunsOffTheMainThreadAndForgetsOnlyTheWorkoutItSent() async throws {
        try await writer.begin(recording)
        writer.postPoints([point(0)])
        let handedOff = expectation(description: "handed off")
        writer.postHandOff({
            XCTAssertFalse(Thread.isMainThread)
        }, completion: { result in
            if case .success = result { handedOff.fulfill() }
        })
        // Started while the handoff waits its turn, as a workout begun right
        // after a restore.
        let next = WatchRecording(sessionId: "session-2", activityType: .ride, startedAt: start)
        try await writer.begin(next)

        await fulfillment(of: [handedOff], timeout: 5)
        let saved = await writer.load()
        XCTAssertEqual(saved?.recording.sessionId, "session-2")
        XCTAssertEqual(saved?.points, [])
    }

    func testAFailedHandOffKeepsTheWorkoutForTheNextLaunch() async throws {
        try await writer.begin(recording)
        writer.postPoints([point(0)])
        let failed = expectation(description: "failed")
        writer.postHandOff({ throw HandOffFailure() }, completion: { result in
            if case .failure = result { failed.fulfill() }
        })

        await fulfillment(of: [failed], timeout: 5)
        let saved = await writer.load()
        XCTAssertEqual(saved?.recording.sessionId, "session-1")
        XCTAssertEqual(saved?.points, [point(0)])
    }
}

/// test/fixtures/watch_segment_vectors.json: the Wear OS tests read the same
/// cases, so both watches put a late fix in the same segment.
final class WatchSegmentVectorsTests: XCTestCase {
    func testTheSegmentIsTheOneTheClockWasInThen() throws {
        let vectors = try sharedFixture("watch_segment_vectors.json")
        let startedAt = try XCTUnwrap(
            WatchProtocol.date(fromTimestamp: try XCTUnwrap(vectors["startedAt"] as? String)))
        func at(_ seconds: Int) -> Date { startedAt.addingTimeInterval(TimeInterval(seconds)) }
        for vector in try sharedCases(vectors, "cases") {
            var recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: startedAt)
            for pause in try XCTUnwrap(vector["pauses"] as? [[String: Int]]) {
                recording.pause(at: at(try XCTUnwrap(pause["startSeconds"])))
                recording.resume(at: at(try XCTUnwrap(pause["endSeconds"])))
            }
            if let pausedAt = vector["pausedAtSeconds"] as? Int {
                recording.pause(at: at(pausedAt))
            }
            for fix in try sharedCases(vector, "fixes") {
                let seconds = try XCTUnwrap(fix["atSeconds"] as? Int)
                XCTAssertEqual(
                    recording.segmentIndex(at: at(seconds)),
                    fix["expectedSegment"] as? Int,
                    "\(vector["name"] as? String ?? ""), at \(seconds)"
                )
            }
        }
    }
}

/// The heart-rate log of the route recorder: independent of GPS fixes,
/// kept to the running time of the workout, saved in batches and restored on
/// a relaunch.
@MainActor
final class WorkoutRouteRecorderHeartRateTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private var directory: URL!
    private var store: WatchRecordingStore!
    private var writer: WatchRecordingWriter!
    private var recorder: WorkoutRouteRecorder!
    private var recording: WatchRecording!

    override func setUp() async throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("WorkoutRouteRecorderHeartRateTests-\(UUID().uuidString)", isDirectory: true)
        store = WatchRecordingStore(directory: directory)
        writer = WatchRecordingWriter(store: store)
        recorder = WorkoutRouteRecorder(healthStore: HKHealthStore(), writer: writer)
        recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: start)
        try await writer.begin(recording)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: directory)
    }

    private func note(_ bpm: Int, at second: TimeInterval) {
        recorder.noteHeartRate(bpm, at: start.addingTimeInterval(second), for: recording)
    }

    func testKeepsEveryReadingWithoutAnyGpsFix() {
        note(120, at: 1)
        recording.pause(at: start.addingTimeInterval(2))
        recording.resume(at: start.addingTimeInterval(3))
        note(130, at: 4)

        XCTAssertEqual(recorder.heartRates.map { $0.bpm }, [120, 130])
        XCTAssertTrue(recorder.points.isEmpty)
    }

    func testLogsNoReadingFromBeforeTheStartOrFromAPause() {
        note(100, at: -5)
        note(120, at: 1)
        recording.pause(at: start.addingTimeInterval(2))
        note(125, at: 3)
        recording.resume(at: start.addingTimeInterval(4))
        note(130, at: 5)

        XCTAssertEqual(recorder.heartRates.map { $0.bpm }, [120, 130])
    }

    func testAReadingCountsByWhenItWasTakenNotWhenItArrived() {
        recording.pause(at: start.addingTimeInterval(10))
        note(120, at: 8)
        recording.resume(at: start.addingTimeInterval(20))
        note(125, at: 15)

        XCTAssertEqual(recorder.heartRates.map { $0.bpm }, [120])
    }

    func testAPausedReadingStillStampsTheNextPoint() {
        recording.pause(at: start.addingTimeInterval(2))
        note(125, at: 3)
        recording.resume(at: start.addingTimeInterval(4))
        recorder.record([
            CLLocation(
                coordinate: CLLocationCoordinate2D(latitude: 41, longitude: -8.6),
                altitude: 0,
                horizontalAccuracy: 5,
                verticalAccuracy: -1,
                timestamp: start.addingTimeInterval(5)
            ),
        ], for: recording)

        XCTAssertTrue(recorder.heartRates.isEmpty)
        XCTAssertEqual(recorder.points.map { $0.heartRateBpm }, [125])
    }

    private func fixes(_ seconds: TimeInterval...) -> [CLLocation] {
        return seconds.map { second in
            CLLocation(
                coordinate: CLLocationCoordinate2D(latitude: 41, longitude: -8.6),
                altitude: 0,
                horizontalAccuracy: 5,
                verticalAccuracy: -1,
                timestamp: start.addingTimeInterval(second)
            )
        }
    }

    // As on Wear OS (`aFixCountsByWhenItWasTakenNotWhenItArrived`).
    func testAFixCountsByWhenItWasTakenNotWhenItArrived() {
        recording.pause(at: start.addingTimeInterval(10))
        recorder.record(fixes(6, 12), for: recording)
        recording.resume(at: start.addingTimeInterval(20))
        recorder.record(fixes(-1, 7, 15, 25), for: recording)

        XCTAssertEqual(recorder.points.map { $0.timestamp.timeIntervalSince(start) }, [6, 7, 25])
        XCTAssertEqual(recorder.points.map { $0.segmentIndex }, [0, 0, 1])
    }

    func testIgnoresNonPositiveReadingsAndARepeatedSample() {
        note(0, at: 1)
        note(-5, at: 2)
        note(120, at: 3)
        note(120, at: 3)

        XCTAssertEqual(recorder.heartRates.count, 1)
    }

    func testSavesReadingsInBatchesAndOnFlush() async {
        for second in 1..<WorkoutRouteRecorder.pointFlushThreshold {
            note(100 + second, at: TimeInterval(second))
        }
        let before = await writer.load()
        XCTAssertEqual(before?.heartRates.count, 0)

        note(200, at: 50)
        let afterBatch = await writer.load()
        XCTAssertEqual(afterBatch?.heartRates.count, WorkoutRouteRecorder.pointFlushThreshold)

        note(201, at: 51)
        recorder.flush()
        let afterFlush = await writer.load()
        XCTAssertEqual(afterFlush?.heartRates.last?.bpm, 201)
    }

    func testAResumedRecorderKeepsTheEarlierReadings() {
        let earlier = [WatchHeartRateReading(timestamp: start.addingTimeInterval(1), bpm: 110)]
        recorder.begin(with: [], heartRates: earlier, workoutBuilder: HKWorkoutBuilder(
            healthStore: HKHealthStore(),
            configuration: HKWorkoutConfiguration(),
            device: nil
        ))
        note(120, at: 2)

        XCTAssertEqual(recorder.heartRates.map { $0.bpm }, [110, 120])
    }
}
