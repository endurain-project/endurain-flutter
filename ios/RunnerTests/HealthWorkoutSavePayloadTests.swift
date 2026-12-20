import HealthKit
import XCTest

@testable import Runner

/// Unit tests for turning the save payload Dart sends into the workout saved
/// to Health.
final class HealthWorkoutSavePayloadTests: XCTestCase {

    private let base: Double = 1_800_000_000_000

    private func payload(
        activityType: String = "ride",
        distanceMeters: Double? = 1234,
        pauses: [Int64] = [],
        route: [Double] = [],
        heartRate: [Double] = []
    ) -> HealthWorkoutSavePayload {
        HealthWorkoutSavePayload(
            id: "local-1",
            activityType: activityType,
            start: Date(timeIntervalSince1970: base / 1000),
            end: Date(timeIntervalSince1970: (base + 600_000) / 1000),
            distanceMeters: distanceMeters,
            pauses: pauses,
            route: route,
            heartRate: heartRate
        )
    }

    func testMapsTheActivityAndNamesTheWorkout() {
        let content = payload().content()

        XCTAssertEqual(content.syncIdentifier, "local-1")
        XCTAssertEqual(content.configuration.activityType, .cycling)
        XCTAssertEqual(content.configuration.locationType, .outdoor)
        XCTAssertEqual(content.end.timeIntervalSince(content.start), 600)
    }

    func testSavesAnUnmappedActivityAsOther() {
        XCTAssertEqual(payload(activityType: "other").content().configuration.activityType, .other)
        XCTAssertEqual(payload(activityType: "swim").content().configuration.activityType, .other)
    }

    func testSavesAnOpenWaterSwimAsASwimInOpenWater() {
        let configuration = payload(activityType: "open_water_swimming").content().configuration

        XCTAssertEqual(configuration.activityType, .swimming)
        XCTAssertEqual(configuration.swimmingLocationType, .openWater)
        XCTAssertEqual(payload().content().configuration.swimmingLocationType, .unknown)
    }

    func testTurnsPausesIntoPauseAndResumeEvents() {
        let content = payload(pauses: [Int64(base) + 60_000, Int64(base) + 120_000]).content()

        XCTAssertEqual(content.events.map(\.type), [.pause, .resume])
        XCTAssertEqual(
            content.events.last!.dateInterval.start.timeIntervalSince(content.events.first!.dateInterval.start),
            60
        )
    }

    func testSavesTheDistanceOfTheActivity() {
        let samples = payload().content().samples

        XCTAssertEqual(samples.count, 1)
        XCTAssertEqual(samples[0].quantityType, HKQuantityType(.distanceCycling))
        XCTAssertEqual(samples[0].quantity.doubleValue(for: .meter()), 1234)
        XCTAssertTrue(payload(activityType: "run").content().samples[0].quantityType
            == HKQuantityType(.distanceWalkingRunning))
        XCTAssertTrue(payload(distanceMeters: nil).content().samples.isEmpty)
    }

    func testSavesHeartRateReadings() {
        let samples = payload(distanceMeters: nil, heartRate: [base, 120, base + 1_000, 125]).content().samples
        let unit = HKUnit.count().unitDivided(by: .minute())

        XCTAssertEqual(samples.map { $0.quantity.doubleValue(for: unit) }, [120, 125])
        XCTAssertTrue(samples.allSatisfy { $0.quantityType == HKQuantityType(.heartRate) })
    }

    func testBuildsTheRouteWithOrWithoutElevation() {
        let route = payload(route: [base, 41.1, -8.6, 12.5, base + 1_000, 41.2, -8.5, .nan]).content().route

        XCTAssertEqual(route.count, 2)
        XCTAssertEqual(route[0].coordinate.latitude, 41.1)
        XCTAssertEqual(route[0].altitude, 12.5)
        XCTAssertEqual(route[1].coordinate.longitude, -8.5)
        XCTAssertLessThan(route[1].verticalAccuracy, 0)
        XCTAssertEqual(route[1].timestamp.timeIntervalSince(route[0].timestamp), 1)
    }
}
