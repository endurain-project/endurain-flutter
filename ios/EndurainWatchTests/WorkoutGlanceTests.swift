import XCTest

@testable import EndurainWatch

/// The last workout and waiting count the complications read, and that the
/// widget is reloaded only when they change.
final class WorkoutGlanceTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("WorkoutGlanceTests-\(UUID().uuidString)", isDirectory: true)
        suiteName = "WorkoutGlanceTests-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        try? FileManager.default.removeItem(at: directory)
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
        let store = WorkoutGlanceStore(defaults: defaults, directory: directory) {}

        XCTAssertEqual(store.load(), WorkoutGlance())
    }

    func testKeepsTheLastWorkoutAndTheWaitingCount() {
        let reloads = Reloads()
        let store = WorkoutGlanceStore(defaults: defaults, directory: directory) { reloads.count += 1 }

        store.saveLastWorkout(lastWorkout)
        store.saveWaitingCount(2)

        let reopened = WorkoutGlanceStore(defaults: defaults, directory: directory) {}
        XCTAssertEqual(reopened.load(), WorkoutGlance(lastWorkout: lastWorkout, waitingCount: 2))
        XCTAssertEqual(reloads.count, 2)
    }

    func testAnUnchangedGlanceDoesNotReloadTheWidget() {
        let reloads = Reloads()
        let store = WorkoutGlanceStore(defaults: defaults, directory: directory) { reloads.count += 1 }

        store.saveWaitingCount(0)
        store.saveWaitingCount(1)
        store.saveWaitingCount(1)

        XCTAssertEqual(reloads.count, 1)
    }

    func testAGlanceThatCannotBeReadIsEmpty() {
        defaults.set(Data("not json".utf8), forKey: "workoutGlance")

        XCTAssertEqual(WorkoutGlanceStore(defaults: defaults, directory: directory) {}.load(), WorkoutGlance())
    }

    func testTheLastWorkoutIsKeptOutOfBackups() throws {
        let store = WorkoutGlanceStore(defaults: defaults, directory: directory) {}

        store.saveLastWorkout(lastWorkout)
        store.saveUsesMiles(true)

        let values = try directory.resourceValues(forKeys: [.isExcludedFromBackupKey])
        XCTAssertEqual(values.isExcludedFromBackup, true)
        // The settings are backed up, whatever they hold.
        let settings = try XCTUnwrap(defaults.data(forKey: "workoutGlance"))
        XCTAssertNil(try JSONDecoder().decode(WorkoutGlance.self, from: settings).lastWorkout)
        XCTAssertEqual(store.usesMiles, true)
    }

    func testAnUnchangedLastWorkoutDoesNotReloadTheWidget() {
        let reloads = Reloads()
        let store = WorkoutGlanceStore(defaults: defaults, directory: directory) { reloads.count += 1 }

        store.saveLastWorkout(lastWorkout)
        store.saveLastWorkout(lastWorkout)

        XCTAssertEqual(reloads.count, 1)
    }

    /// Earlier versions kept the last workout in the settings.
    private func saveInSettings(_ glance: WorkoutGlance) throws {
        defaults.set(try JSONEncoder().encode(glance), forKey: "workoutGlance")
    }

    func testMovesTheLastWorkoutOfAnEarlierVersionOutOfTheSettings() throws {
        let saved = WorkoutGlance(lastWorkout: lastWorkout, waitingCount: 1, usesMiles: true)
        try saveInSettings(saved)
        let store = WorkoutGlanceStore(defaults: defaults, directory: directory) {}
        // The widget can run before the updated app does.
        XCTAssertEqual(store.load(), saved)

        store.moveLastWorkoutOutOfSettings()

        XCTAssertEqual(store.load(), saved)
        let settings = try XCTUnwrap(defaults.data(forKey: "workoutGlance"))
        XCTAssertNil(try JSONDecoder().decode(WorkoutGlance.self, from: settings).lastWorkout)
    }

    func testALastWorkoutThatCannotBeMovedStays() throws {
        try saveInSettings(WorkoutGlance(lastWorkout: lastWorkout))
        // A file where the directory should go.
        try Data().write(to: directory)
        let store = WorkoutGlanceStore(defaults: defaults, directory: directory) {}

        store.moveLastWorkoutOutOfSettings()

        XCTAssertEqual(store.load().lastWorkout, lastWorkout)
    }

    func testMovingLeavesANewerLastWorkoutInPlace() throws {
        try saveInSettings(WorkoutGlance(lastWorkout: lastWorkout))
        let store = WorkoutGlanceStore(defaults: defaults, directory: directory) {}
        let newer = WorkoutGlance.LastWorkout(
            activityType: .run,
            endedAt: Date(timeIntervalSince1970: 1_800_100_000),
            elapsedSeconds: 600,
            distanceMeters: nil
        )
        // The move failed at the launch before this workout.
        store.saveLastWorkout(newer)

        store.moveLastWorkoutOutOfSettings()

        XCTAssertEqual(store.load().lastWorkout, newer)
    }
}
