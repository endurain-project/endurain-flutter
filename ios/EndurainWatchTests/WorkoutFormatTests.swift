import XCTest

@testable import EndurainWatch

/// Reads test/fixtures/[name], the cross-platform vectors the Dart and Kotlin
/// tests also read. Located relative to this source file, so they need no
/// resource wiring.
func sharedFixture(_ name: String) throws -> [String: Any] {
    let url = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()  // EndurainWatchTests
        .deletingLastPathComponent()  // ios
        .deletingLastPathComponent()  // repo root
        .appendingPathComponent("test/fixtures/\(name)")
    return try XCTUnwrap(
        JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
}

/// The non-empty array of objects at [key] in [json].
func sharedCases(_ json: [String: Any], _ key: String) throws -> [[String: Any]] {
    let items = try XCTUnwrap(json[key] as? [[String: Any]])
    XCTAssertFalse(items.isEmpty)
    return items
}

final class WorkoutFormatTests: XCTestCase {
    func testDurationUnderAnHourShowsMinutesAndSeconds() {
        XCTAssertEqual(WorkoutFormat.duration(0), "00:00")
        XCTAssertEqual(WorkoutFormat.duration(65), "01:05")
        XCTAssertEqual(WorkoutFormat.duration(3_599), "59:59")
    }

    func testDurationOfAnHourOrMoreShowsHours() {
        XCTAssertEqual(WorkoutFormat.duration(3_600), "1:00:00")
        XCTAssertEqual(WorkoutFormat.duration(3_725), "1:02:05")
    }

    func testDurationNeverShowsANegativeTime() {
        XCTAssertEqual(WorkoutFormat.duration(-30), "00:00")
    }

    func testDurationDropsFractionsOfASecond() {
        XCTAssertEqual(WorkoutFormat.duration(59.9), "00:59")
    }

    // MARK: - Shared vectors (test/fixtures/pace_speed_vectors.json)

    /// The vectors the phone (Dart) and Wear OS (Kotlin) tests also read.
    private func vectors() throws -> [String: Any] {
        return try sharedFixture("pace_speed_vectors.json")
    }

    private func cases(_ key: String) throws -> [[String: Any]] {
        return try sharedCases(try vectors(), key)
    }

    private let posix = Locale(identifier: "en_US_POSIX")

    func testPaceMatchesTheSharedVectors() throws {
        for vector in try cases("pace") {
            let speed = (vector["metersPerSecond"] as? NSNumber)?.doubleValue
            let imperial = try XCTUnwrap(vector["imperial"] as? Bool)
            XCTAssertEqual(
                WorkoutFormat.pace(speed, imperial: imperial),
                vector["expected"] as? String,
                vector["name"] as? String ?? ""
            )
        }
    }

    func testSpeedMatchesTheSharedVectors() throws {
        for vector in try cases("speed") {
            let speed = try XCTUnwrap((vector["metersPerSecond"] as? NSNumber)?.doubleValue)
            let imperial = try XCTUnwrap(vector["imperial"] as? Bool)
            XCTAssertEqual(
                WorkoutFormat.speed(speed, imperial: imperial, locale: posix),
                vector["expected"] as? String,
                vector["name"] as? String ?? ""
            )
        }
    }

    func testNoPaceBelowTheSharedThreshold() throws {
        let threshold = try XCTUnwrap(try vectors()["minPaceMetersPerSecond"] as? NSNumber)
        XCTAssertEqual(WorkoutFormat.minPaceMetersPerSecond, threshold.doubleValue)
    }

    func testActivitiesThatShowPaceMatchTheSharedVectors() throws {
        let showsPace = try XCTUnwrap(try vectors()["showsPace"] as? [String: Bool])
        XCTAssertEqual(Set(showsPace.keys), Set(WatchActivityType.allCases.map(\.rawValue)))
        for type in WatchActivityType.allCases {
            XCTAssertEqual(type.showsPace, showsPace[type.rawValue], type.rawValue)
        }
    }

    func testDistanceValueHasTwoDecimalsWithoutAUnit() {
        XCTAssertEqual(WorkoutFormat.distanceValue(1500, imperial: false, locale: posix), "1.50")
        XCTAssertEqual(WorkoutFormat.distanceValue(1609.344, imperial: true, locale: posix), "1.00")
        XCTAssertEqual(WorkoutFormat.distanceValue(nil, imperial: false, locale: posix), "0.00")
        XCTAssertEqual(WorkoutFormat.distanceValue(1500, imperial: false, locale: Locale(identifier: "de_DE")), "1,50")
    }
}
