import HealthKit
import XCTest

@testable import EndurainWatch

final class WatchHealthKitTests: XCTestCase {
    func testEveryWatchActivityTypeMapsToItsHealthKitType() {
        XCTAssertEqual(WatchActivityType.run.healthKitActivityType, .running)
        XCTAssertEqual(WatchActivityType.ride.healthKitActivityType, .cycling)
        XCTAssertEqual(WatchActivityType.walk.healthKitActivityType, .walking)
        XCTAssertEqual(WatchActivityType.hike.healthKitActivityType, .hiking)
    }

    func testTheMappingRoundTrips() {
        for type in WatchActivityType.allCases {
            XCTAssertEqual(WatchActivityType(healthKit: type.healthKitActivityType), type)
        }
    }

    func testAnUnmappedHealthKitTypeHasNoWatchType() {
        XCTAssertNil(WatchActivityType(healthKit: .swimming))
        XCTAssertNil(WatchActivityType(healthKit: .other))
    }

    func testApiValuesMapAndUnknownOnesDoNot() {
        XCTAssertEqual(WatchActivityType.healthKitActivityType(forApiValue: "ride"), .cycling)
        XCTAssertNil(WatchActivityType.healthKitActivityType(forApiValue: "swim"))
        XCTAssertNil(WatchActivityType.healthKitActivityType(forApiValue: ""))
    }

    /// test/fixtures/activity_type_vectors.json: the phone (Dart) and Wear OS
    /// (Kotlin) read the same values.
    func testEveryWireValueMapsAsTheOtherSidesDo() throws {
        let healthKitTypes: [String: HKWorkoutActivityType] = [
            "running": .running, "cycling": .cycling, "walking": .walking, "hiking": .hiking,
        ]
        for vector in try sharedCases(try sharedFixture("activity_type_vectors.json"), "types") {
            // A missing value (JSON null) names no type.
            guard let apiValue = vector["apiValue"] as? String else {
                XCTAssertNil(vector["watch"] as? String)
                continue
            }
            var expectedHealthKit: HKWorkoutActivityType?
            if let name = vector["healthKit"] as? String {
                expectedHealthKit = try XCTUnwrap(healthKitTypes[name], name)
            }
            XCTAssertEqual(WatchActivityType(rawValue: apiValue)?.rawValue, vector["watch"] as? String, apiValue)
            XCTAssertEqual(WatchActivityType.healthKitActivityType(forApiValue: apiValue), expectedHealthKit, apiValue)
        }
    }

    func testTheVectorsCoverEveryTypeTheWatchRecords() throws {
        let covered = try sharedCases(try sharedFixture("activity_type_vectors.json"), "types")
            .compactMap { $0["watch"] as? String }
        XCTAssertEqual(Set(covered), Set(WatchActivityType.allCases.map(\.rawValue)))
    }

    func testTheWorkoutReadsTheEnergyItShowsAsCalories() {
        XCTAssertTrue(WorkoutHealthKit.readTypes.contains(HKQuantityType(.activeEnergyBurned)))
        XCTAssertTrue(WorkoutHealthKit.readTypes.contains(HKQuantityType(.basalEnergyBurned)))
    }

    func testTheWorkoutConfigurationIsOutdoorOfTheRightType() {
        for type in WatchActivityType.allCases {
            let configuration = WorkoutHealthKit.configuration(for: type)
            XCTAssertEqual(configuration.activityType, type.healthKitActivityType)
            XCTAssertEqual(configuration.locationType, .outdoor)
        }
    }

    func testARecoveredWorkoutOfAnotherTypeIsRecordedAsARun() {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .swimming
        XCTAssertEqual(WorkoutHealthKit.activityType(for: configuration), .run)
    }

    func testARecoveredWorkoutKeepsItsType() {
        for type in WatchActivityType.allCases {
            let configuration = WorkoutHealthKit.configuration(for: type)
            XCTAssertEqual(WorkoutHealthKit.activityType(for: configuration), type)
        }
    }

    // MARK: - Recovered pause history

    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func event(_ type: HKWorkoutEventType, at second: TimeInterval) -> HKWorkoutEvent {
        return HKWorkoutEvent(
            type: type,
            dateInterval: DateInterval(start: start.addingTimeInterval(second), duration: 0),
            metadata: nil
        )
    }

    func testARecoveredPauseStartsAtTheNewestPauseEvent() {
        let events = [
            event(.pause, at: 100), event(.resume, at: 200),
            event(.motionPaused, at: 600), event(.lap, at: 650),
        ]

        XCTAssertEqual(WorkoutHealthKit.lastTransition(in: events, pausing: true), start.addingTimeInterval(600))
        XCTAssertEqual(WorkoutHealthKit.lastTransition(in: events, pausing: false), start.addingTimeInterval(200))
    }

    func testNoPauseHistoryGivesNoDate() {
        XCTAssertNil(WorkoutHealthKit.lastTransition(in: [], pausing: true))
        XCTAssertNil(WorkoutHealthKit.lastTransition(in: [event(.pause, at: 5)], pausing: false))
    }
}
