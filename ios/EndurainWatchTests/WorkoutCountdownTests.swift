import XCTest

@testable import EndurainWatch

@MainActor
final class WorkoutCountdownTests: XCTestCase {
    func testOptionsStartWithNoCountdown() {
        XCTAssertEqual(WorkoutCountdown.options, [0, 3, 5, 10])
        XCTAssertEqual(WorkoutCountdown.options.first, 0)
    }

    func testEveryCountdownLongerThanTheCuesHasASilentLeadIn() {
        XCTAssertEqual(WorkoutCountdown.cueSeconds, 3)
        XCTAssertTrue(WorkoutCountdown.options.contains(WorkoutCountdown.cueSeconds))
        XCTAssertTrue(WorkoutCountdown.options.allSatisfy { $0 >= 0 })
    }

    // MARK: - Shared vectors (test/fixtures/start_countdown_vectors.json)

    /// The vectors the Wear OS (Kotlin) tests also read; the phone (Dart)
    /// shares the rounding and the cues.
    private func vectors() throws -> [String: Any] {
        return try sharedFixture("start_countdown_vectors.json")
    }

    func testOffersTheSharedChoicesAndCues() throws {
        let vectors = try vectors()
        XCTAssertEqual(WorkoutCountdown.options, vectors["options"] as? [Int])
        XCTAssertEqual(WorkoutCountdown.cueSeconds, vectors["cueSeconds"] as? Int)
    }

    func testSanitizesAsTheSharedVectorsSay() throws {
        for vector in try sharedCases(try vectors(), "sanitize") {
            let stored = try XCTUnwrap(vector["stored"] as? Int)
            XCTAssertEqual(WorkoutCountdown.sanitize(stored), vector["expected"] as? Int, "\(stored)")
        }
    }

    func testRoundsTheSecondsLeftAsTheSharedVectorsSay() throws {
        let end = Date(timeIntervalSince1970: 1_800_000_000)
        for vector in try sharedCases(try vectors(), "remainingSeconds") {
            let millisLeft = try XCTUnwrap(vector["millisLeft"] as? Int)
            XCTAssertEqual(
                WorkoutCountdown.remainingSeconds(
                    until: end,
                    now: end.addingTimeInterval(-TimeInterval(millisLeft) / 1000)
                ),
                vector["expected"] as? Int,
                vector["name"] as? String ?? ""
            )
        }
    }

    func testReturnsAtOnceWhenTheEndHasPassed() async {
        let started = Date()
        await WorkoutCountdown.run(until: started.addingTimeInterval(-5))
        XCTAssertLessThan(Date().timeIntervalSince(started), 0.5)
    }

    func testWaitsUntilTheEnd() async {
        let started = Date()
        await WorkoutCountdown.run(until: started.addingTimeInterval(0.5))
        XCTAssertGreaterThanOrEqual(Date().timeIntervalSince(started), 0.45)
    }

    func testReturnsEarlyWhenCancelled() async {
        let started = Date()
        let task = Task { @MainActor in
            await WorkoutCountdown.run(until: started.addingTimeInterval(30))
        }
        try? await Task.sleep(for: .milliseconds(300))
        task.cancel()
        await task.value
        XCTAssertLessThan(Date().timeIntervalSince(started), 5)
    }
}
