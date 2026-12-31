import HealthKit
import XCTest

@testable import EndurainWatch

final class WatchHealthKitTests: XCTestCase {
    func testEveryWatchActivityTypeMapsToItsHealthKitType() {
        XCTAssertEqual(WatchActivityType.run.healthKitActivityType, .running)
        XCTAssertEqual(WatchActivityType.ride.healthKitActivityType, .cycling)
        XCTAssertEqual(WatchActivityType.walk.healthKitActivityType, .walking)
        XCTAssertEqual(WatchActivityType.hike.healthKitActivityType, .hiking)
        XCTAssertEqual(WatchActivityType.openWaterSwimming.healthKitActivityType, .swimming)
        XCTAssertEqual(WatchActivityType.other.healthKitActivityType, .other)
    }

    func testAHealthKitTypeMapsBackToTheFirstTypeRecordedAsIt() {
        for type in WatchActivityType.allCases {
            let base = WatchActivityType.allCases.first { $0.healthKitActivityType == type.healthKitActivityType }
            XCTAssertEqual(WatchActivityType(healthKit: type.healthKitActivityType), base, type.rawValue)
        }
        XCTAssertEqual(WatchActivityType(healthKit: .running), .run)
        XCTAssertEqual(WatchActivityType(healthKit: .cycling), .ride)
        XCTAssertEqual(WatchActivityType(healthKit: .paddleSports), .kayaking)
    }

    func testAnUnmappedHealthKitTypeHasNoWatchType() {
        XCTAssertNil(WatchActivityType(healthKit: .yoga))
        XCTAssertNil(WatchActivityType(healthKit: .tennis))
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
            "skatingSports": .skatingSports, "other": .other,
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
            let watchType = WatchActivityType(rawValue: apiValue)
            XCTAssertEqual(watchType?.rawValue, vector["watch"] as? String, apiValue)
            XCTAssertEqual(WatchActivityType.healthKitActivityType(forApiValue: apiValue), expectedHealthKit, apiValue)
            if let watchType {
                XCTAssertEqual(watchType.group.rawValue, vector["group"] as? String, apiValue)
                XCTAssertEqual(
                    watchType.maxSpeedMetersPerSecond, vector["maxSpeedMetersPerSecond"] as? Double, apiValue)
            }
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

    /// HealthKit collects the sport's own distance where it has one; the watch
    /// measures the others along the track.
    func testHealthKitCollectsNoDistanceForTheSportsWithoutTheirOwn() {
        guard #available(watchOS 11.0, *) else { return }
        for type in WatchActivityType.allCases {
            let source = HKLiveWorkoutDataSource(
                healthStore: HKHealthStore(), workoutConfiguration: WorkoutHealthKit.configuration(for: type))
            let isMeasured = [.snowShoeing, .sailing, .surf, .windsurf, .other].contains(type)
            XCTAssertEqual(WorkoutTrackDistance.isCollected(by: source, for: type), !isMeasured, type.rawValue)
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

    /// The workout screens show the distance of the sport's own type, so the
    /// app must be able to read it for every activity the watch records.
    func testTheWorkoutReadsTheDistanceOfEveryActivity() {
        for type in WatchActivityType.allCases {
            let distance = HealthWorkoutWriter.distanceType(for: type.healthKitActivityType)
            XCTAssertTrue(HealthAccessTypes.read.contains(distance), type.rawValue)
        }
    }

    /// test/fixtures/health_access.json: Flutter and the iPhone monitor ask for the
    /// same sets, so neither app's request narrows the access they share.
    func testTheRequestAsksForTheAppsWholeHealthAccess() throws {
        let healthKit = try XCTUnwrap(try sharedFixture("health_access.json")["healthKit"] as? [String: Any])
        let read = try XCTUnwrap(healthKit["read"] as? [String])
        let share = try XCTUnwrap(healthKit["share"] as? [String])

        XCTAssertEqual(Set(HealthAccessTypes.read.map(\.identifier)), Set(read))
        XCTAssertEqual(Set(HealthAccessTypes.share.map(\.identifier)), Set(share))

        let dailyRead = try XCTUnwrap(healthKit["dailyRead"] as? [String])
        XCTAssertEqual(Set(HealthAccessTypes.dailyRead.map(\.identifier)), Set(dailyRead))
    }

    func testTheWorkoutConfigurationIsOutdoorOfTheRightType() {
        for type in WatchActivityType.allCases {
            let configuration = WorkoutHealthKit.configuration(for: type)
            XCTAssertEqual(configuration.activityType, type.healthKitActivityType)
            XCTAssertEqual(configuration.locationType, .outdoor)
            XCTAssertEqual(
                configuration.swimmingLocationType, type == .openWaterSwimming ? .openWater : .unknown, type.rawValue)
        }
    }

    func testARecoveredWorkoutOfAnotherTypeIsRecordedAsOther() {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .yoga
        XCTAssertEqual(WorkoutHealthKit.activityType(for: configuration), .other)
    }

    func testARecoveredWorkoutKeepsItsTypeOrItsBaseType() {
        XCTAssertEqual(WorkoutHealthKit.activityType(for: WorkoutHealthKit.configuration(for: .hike)), .hike)
        XCTAssertEqual(WorkoutHealthKit.activityType(for: WorkoutHealthKit.configuration(for: .sailing)), .sailing)
        XCTAssertEqual(WorkoutHealthKit.activityType(for: WorkoutHealthKit.configuration(for: .trailRun)), .run)
        XCTAssertEqual(WorkoutHealthKit.activityType(for: WorkoutHealthKit.configuration(for: .mtbRide)), .ride)
        XCTAssertEqual(WorkoutHealthKit.activityType(for: WorkoutHealthKit.configuration(for: .other)), .other)
    }

    /// The list of every activity shows the families in [Group] order, each
    /// with its types in declaration order: each family's types come together.
    func testEachFamilysTypesAreListedTogetherInTheFamiliesOrder() {
        var listed: [WatchActivityType.Group] = []
        for family in WatchActivityType.allCases.map(\.group) where listed.last != family {
            listed.append(family)
        }
        XCTAssertEqual(listed, WatchActivityType.Group.allCases)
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
