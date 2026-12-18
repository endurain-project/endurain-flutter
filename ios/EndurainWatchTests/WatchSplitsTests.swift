import XCTest

@testable import EndurainWatch

/// test/fixtures/watch_split_vectors.json: the split interval a workout
/// alerts at and the alerts its distance and moving time give, read by the
/// Dart and Wear OS tests too. Also the split card and how a recording keeps
/// its splits.
final class WatchSplitsTests: XCTestCase {
    private func vectors() throws -> [String: Any] {
        return try sharedFixture("watch_split_vectors.json")
    }

    private func double(_ value: Any?) throws -> Double {
        return try XCTUnwrap(value as? NSNumber).doubleValue
    }

    func testResolvesTheIntervalOfTheSharedVectors() throws {
        let json = try vectors()
        let tolerance = try double(json["toleranceMeters"])
        for vector in try sharedCases(json, "intervalCases") {
            let name = try XCTUnwrap(vector["name"] as? String)
            let type = try XCTUnwrap(WatchActivityType(rawValue: try XCTUnwrap(vector["activityType"] as? String)))
            let expect = try XCTUnwrap(vector["expect"] as? [String: Any])

            let interval = WatchSplitInterval.resolve(
                for: type,
                payload: vector["payload"] as? String,
                imperial: vector["measurementSystem"] as? String == WatchProtocol.measurementSystemImperial
            )

            XCTAssertEqual(interval.unit.rawValue, expect["unit"] as? String, name)
            XCTAssertEqual(interval.distanceMeters, try double(expect["distanceMeters"]), accuracy: tolerance, name)
            XCTAssertEqual(interval.timeSeconds, (expect["timeSeconds"] as? NSNumber)?.intValue, name)
        }
    }

    private func interval(_ json: Any?) throws -> WatchSplitInterval {
        let object = try XCTUnwrap(json as? [String: Any])
        return WatchSplitInterval(
            unit: try XCTUnwrap(WatchSplitInterval.Unit(rawValue: try XCTUnwrap(object["unit"] as? String))),
            distanceMeters: try double(object["distanceMeters"]),
            timeSeconds: try XCTUnwrap(object["timeSeconds"] as? NSNumber).intValue
        )
    }

    private func state(_ json: Any?) throws -> WatchSplitState {
        let object = try XCTUnwrap(json as? [String: Any])
        return WatchSplitState(
            splitIndex: try XCTUnwrap(object["splitIndex"] as? NSNumber).intValue,
            boundaryDistanceMeters: try double(object["boundaryDistanceMeters"]),
            boundarySeconds: try double(object["boundarySeconds"]),
            lastDistanceMeters: try double(object["lastDistanceMeters"]),
            lastSeconds: try double(object["lastSeconds"])
        )
    }

    func testTracksTheSplitsOfTheSharedVectors() throws {
        let json = try vectors()
        let meters = try double(json["toleranceMeters"])
        let seconds = try double(json["toleranceSeconds"])
        for vector in try sharedCases(json, "trackerCases") {
            let name = try XCTUnwrap(vector["name"] as? String)
            let interval = try interval(vector["interval"])
            var tracked = try vector["initial"].map { try state($0) } ?? WatchSplitState()

            for (step, update) in try sharedCases(vector, "updates").enumerated() {
                let alert = tracked.update(
                    distanceMeters: try double(update["distanceMeters"]),
                    movingSeconds: try double(update["movingSeconds"]),
                    interval: interval
                )
                let label = "\(name), update \(step)"
                guard let expected = update["expectAlert"] as? [String: Any] else {
                    XCTAssertNil(alert, label)
                    continue
                }
                let actual = try XCTUnwrap(alert, label)
                XCTAssertEqual(actual.splitIndex, (expected["splitIndex"] as? NSNumber)?.intValue, label)
                if let splitSeconds = expected["splitSeconds"] {
                    XCTAssertEqual(actual.unit, .distance, label)
                    XCTAssertEqual(actual.value, try double(splitSeconds), accuracy: seconds, label)
                } else {
                    XCTAssertEqual(actual.unit, .time, label)
                    XCTAssertEqual(actual.value, try double(expected["splitMeters"]), accuracy: meters, label)
                }
            }

            let expected = try state(vector["expectState"])
            XCTAssertEqual(tracked.splitIndex, expected.splitIndex, name)
            XCTAssertEqual(tracked.boundaryDistanceMeters, expected.boundaryDistanceMeters, accuracy: meters, name)
            XCTAssertEqual(tracked.boundarySeconds, expected.boundarySeconds, accuracy: seconds, name)
            XCTAssertEqual(tracked.lastDistanceMeters, expected.lastDistanceMeters, accuracy: meters, name)
            XCTAssertEqual(tracked.lastSeconds, expected.lastSeconds, accuracy: seconds, name)
        }
    }

    // MARK: - Card

    private let posix = Locale(identifier: "en_US_POSIX")

    func testADistanceSplitCardShowsTheTimeItTook() {
        let card = WorkoutAlertCard(
            WorkoutSplitAlert(splitIndex: 3, unit: .distance, value: 281.29),
            imperial: false,
            locale: posix
        )

        XCTAssertEqual(card.title, "Split 3")
        XCTAssertEqual(card.value, "04:41")
        XCTAssertEqual(card.spokenValue, WorkoutFormat.spokenDuration(281.29))
    }

    func testATimeSplitCardShowsTheDistanceInTheUnitsOfTheScreens() {
        let alert = WorkoutSplitAlert(splitIndex: 2, unit: .time, value: 1609.344)

        let miles = WorkoutAlertCard(alert, imperial: true, locale: posix)
        let kilometers = WorkoutAlertCard(alert, imperial: false, locale: posix)

        XCTAssertEqual(miles.title, "Split 2")
        XCTAssertEqual(miles.value, WorkoutFormat.distance(1609.344, usesMiles: true, locale: posix))
        XCTAssertEqual(kilometers.value, WorkoutFormat.distance(1609.344, usesMiles: false, locale: posix))
        XCTAssertTrue(miles.value.hasPrefix("1.00"))
        XCTAssertTrue(kilometers.value.hasPrefix("1.61"))
        XCTAssertEqual(miles.spokenValue, WorkoutFormat.spokenDistance(1609.344, usesMiles: true))
    }

    func testALapCardShowsTheLapTimeAndDistance() {
        let mark = LapMarkData(at: "2027-01-15T10:05:00.000Z", elapsedSeconds: 300, distanceMeters: 1002.25)
        let previous = LapMarkData(at: "2027-01-15T10:02:05.000Z", elapsedSeconds: 125, distanceMeters: 410.5)
        let alert = WorkoutLapAlert(mark: mark, previous: previous, number: 2)

        let card = WorkoutAlertCard(.lap(alert), imperial: false, locale: posix)

        XCTAssertEqual(alert, WorkoutLapAlert(mark: mark, previous: previous, number: 2))
        XCTAssertEqual(alert.seconds, 175)
        XCTAssertEqual(alert.distanceMeters ?? 0, 591.75, accuracy: 1e-9)
        XCTAssertEqual(card.title, "Lap 2")
        XCTAssertEqual(card.value, "02:55")
        XCTAssertEqual(card.detail, WorkoutFormat.distance(591.75, usesMiles: false, locale: posix))
        XCTAssertEqual(
            card.spokenValue,
            "\(WorkoutFormat.spokenDuration(175)), \(WorkoutFormat.spokenDistance(591.75, usesMiles: false))"
        )
        XCTAssertEqual(
            WorkoutAlertCard(.lap(alert), imperial: true, locale: posix).detail,
            WorkoutFormat.distance(591.75, usesMiles: true, locale: posix)
        )
    }

    func testTheFirstLapRunsFromTheStartAndAMarkWithoutDistanceLeavesItOut() {
        let first = LapMarkData(at: "2027-01-15T10:02:05.000Z", elapsedSeconds: 125, distanceMeters: 410.5)
        let noDistance = LapMarkData(at: "2027-01-15T10:05:00.000Z", elapsedSeconds: 300)
        let afterNoDistance = LapMarkData(at: "2027-01-15T10:06:00.000Z", elapsedSeconds: 360, distanceMeters: 500)

        XCTAssertEqual(WorkoutLapAlert(mark: first, previous: nil, number: 1).seconds, 125)
        XCTAssertEqual(WorkoutLapAlert(mark: first, previous: nil, number: 1).distanceMeters, 410.5)
        XCTAssertNil(WorkoutLapAlert(mark: noDistance, previous: first, number: 2).distanceMeters)
        XCTAssertNil(WorkoutLapAlert(mark: afterNoDistance, previous: noDistance, number: 3).distanceMeters)
        let card = WorkoutAlertCard(
            .lap(WorkoutLapAlert(mark: noDistance, previous: first, number: 2)), imperial: false, locale: posix)
        XCTAssertNil(card.detail)
        XCTAssertEqual(card.spokenValue, WorkoutFormat.spokenDuration(175))
    }

    // MARK: - Saved with the recording

    private let start = Date(timeIntervalSince1970: 1_700_000_000)

    func testTheIntervalAndProgressSurviveARelaunch() throws {
        let interval = WatchSplitInterval(unit: .time, distanceMeters: 1000, timeSeconds: 600)
        var saved = WatchRecording(sessionId: "s", activityType: .run, startedAt: start, splitInterval: interval)
        let progress = WatchSplitState(
            splitIndex: 2,
            boundaryDistanceMeters: 1677.4,
            boundarySeconds: 1200,
            lastDistanceMeters: 1700,
            lastSeconds: 1210
        )
        saved.noteSplitState(progress)

        let restored = try JSONDecoder().decode(WatchRecording.self, from: JSONEncoder().encode(saved))

        XCTAssertEqual(restored, saved)
        XCTAssertEqual(restored.splitInterval, interval)
        XCTAssertEqual(restored.splitState, progress)
    }

    func testARecordingSavedBeforeSplitAlertsDecodesWithoutThem() throws {
        let saved = WatchRecording(
            sessionId: "s",
            activityType: .ride,
            startedAt: start,
            splitInterval: WatchSplitInterval(unit: .distance, distanceMeters: 5000, timeSeconds: 300)
        )
        var json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: JSONEncoder().encode(saved)) as? [String: Any]
        )
        json.removeValue(forKey: "splitInterval")
        json.removeValue(forKey: "splitState")

        let old = try JSONDecoder().decode(WatchRecording.self, from: JSONSerialization.data(withJSONObject: json))

        XCTAssertNil(old.splitInterval)
        XCTAssertEqual(old.splitState, WatchSplitState())
        XCTAssertEqual(old.sessionId, "s")
        XCTAssertEqual(old.activityType, .ride)
    }
}
