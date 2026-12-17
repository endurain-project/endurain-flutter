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
        XCTAssertEqual(WatchActivityType.healthKitActivityType(forApiValue: "sailing"), .sailing)
        XCTAssertNil(WatchActivityType.healthKitActivityType(forApiValue: "swim"))
        XCTAssertNil(WatchActivityType.healthKitActivityType(forApiValue: ""))
    }

    /// test/fixtures/activity_type_vectors.json: the phone (Dart) and Wear OS
    /// (Kotlin) read the same values.
    func testEveryWireValueMapsAsTheOtherSidesDo() throws {
        let healthKitTypes: [String: HKWorkoutActivityType] = [
            "running": .running, "cycling": .cycling, "walking": .walking, "hiking": .hiking,
            "snowSports": .snowSports, "sailing": .sailing, "rowing": .rowing,
            "paddleSports": .paddleSports, "surfingSports": .surfingSports,
            "swimming": .swimming, "downhillSkiing": .downhillSkiing,
            "crossCountrySkiing": .crossCountrySkiing, "snowboarding": .snowboarding,
            "skatingSports": .skatingSports,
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
            if let expectedHealthKit {
                // The distance saved with the workout is a type the app may write.
                let distance = HealthWorkoutWriter.distanceType(for: expectedHealthKit)
                XCTAssertTrue(HealthAccessTypes.share.contains(distance), apiValue)
            }
            XCTAssertEqual(WatchActivityType(rawValue: apiValue)?.rawValue, vector["watch"] as? String, apiValue)
            XCTAssertEqual(WatchActivityType.healthKitActivityType(forApiValue: apiValue), expectedHealthKit, apiValue)
        }
    }

    func testEachSportSavesItsOwnDistanceType() {
        var expected: [HKWorkoutActivityType: HKQuantityTypeIdentifier] = [
            .running: .distanceWalkingRunning, .walking: .distanceWalkingRunning,
            .hiking: .distanceWalkingRunning, .sailing: .distanceWalkingRunning,
            .surfingSports: .distanceWalkingRunning, .other: .distanceWalkingRunning,
            .cycling: .distanceCycling, .swimming: .distanceSwimming,
            .downhillSkiing: .distanceDownhillSnowSports,
            .snowboarding: .distanceDownhillSnowSports,
        ]
        if #available(iOS 18.0, watchOS 11.0, *) {
            expected[.rowing] = .distanceRowing
            expected[.paddleSports] = .distancePaddleSports
            expected[.crossCountrySkiing] = .distanceCrossCountrySkiing
            expected[.skatingSports] = .distanceSkatingSports
        }
        for (workout, identifier) in expected {
            XCTAssertEqual(
                HealthWorkoutWriter.distanceType(for: workout), HKQuantityType(identifier), "\(workout.rawValue)")
        }
    }

    func testTheVectorsCoverEveryTypeTheWatchRecords() throws {
        let covered = try sharedCases(try sharedFixture("activity_type_vectors.json"), "types")
            .compactMap { $0["watch"] as? String }
        XCTAssertEqual(Set(covered), Set(WatchActivityType.allCases.map(\.rawValue)))
    }

    func testTheWorkoutReadsTheEnergyItShowsAsCalories() {
        XCTAssertTrue(HealthAccessTypes.read.contains(HKQuantityType(.activeEnergyBurned)))
        XCTAssertTrue(HealthAccessTypes.read.contains(HKQuantityType(.basalEnergyBurned)))
    }

    /// test/fixtures/health_access.json: Flutter and the iPhone monitor ask for the
    /// same sets, so neither app's request narrows the access they share.
    func testTheRequestAsksForTheAppsWholeHealthAccess() throws {
        let healthKit = try XCTUnwrap(try sharedFixture("health_access.json")["healthKit"] as? [String: Any])
        let read = try XCTUnwrap(healthKit["read"] as? [String])
        let share = try XCTUnwrap(healthKit["share"] as? [String])

        XCTAssertEqual(Set(HealthAccessTypes.read.map(\.identifier)), Set(read))
        XCTAssertEqual(Set(HealthAccessTypes.share.map(\.identifier)), Set(share))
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
