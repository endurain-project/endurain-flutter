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
