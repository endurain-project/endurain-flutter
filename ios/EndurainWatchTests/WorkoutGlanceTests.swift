import XCTest

@testable import EndurainWatch

/// The last workout and waiting count the complications read, and that the
/// widget is reloaded only when they change.
final class WorkoutGlanceTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUpWithError() throws {
        suiteName = "WorkoutGlanceTests-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private final class Reloads: @unchecked Sendable {
        var count = 0
    }

    private let lastWorkout = WorkoutGlance.LastWorkout(
        activityType: .hike,
        endedAt: Date(timeIntervalSince1970: 1_800_000_000),
        elapsedSeconds: 1_930,
        distanceMeters: 5_200
    )

    func testIsEmptyBeforeTheFirstWorkout() {
        let store = WorkoutGlanceStore(defaults: defaults) {}

        XCTAssertEqual(store.load(), WorkoutGlance())
    }

    func testKeepsTheLastWorkoutAndTheWaitingCount() {
        let reloads = Reloads()
        let store = WorkoutGlanceStore(defaults: defaults) { reloads.count += 1 }

        store.saveLastWorkout(lastWorkout)
        store.saveWaitingCount(2)

        let reopened = WorkoutGlanceStore(defaults: defaults) {}
        XCTAssertEqual(reopened.load(), WorkoutGlance(lastWorkout: lastWorkout, waitingCount: 2))
        XCTAssertEqual(reloads.count, 2)
    }

    func testAnUnchangedGlanceDoesNotReloadTheWidget() {
        let reloads = Reloads()
        let store = WorkoutGlanceStore(defaults: defaults) { reloads.count += 1 }

        store.saveWaitingCount(0)
        store.saveWaitingCount(1)
        store.saveWaitingCount(1)

        XCTAssertEqual(reloads.count, 1)
    }

    func testAGlanceThatCannotBeReadIsEmpty() {
        defaults.set(Data("not json".utf8), forKey: "workoutGlance")

        XCTAssertEqual(WorkoutGlanceStore(defaults: defaults) {}.load(), WorkoutGlance())
    }
}
