import XCTest

@testable import EndurainWatch

/// The Lap marks of a watch recording: the shared `watchCases` of
/// test/fixtures/lap_mark_vectors.json (the Wear OS tests read them too), and
/// the way the marks are saved.
final class WatchLapsTests: XCTestCase {
    private func start(_ iso: String) throws -> Date {
        return try XCTUnwrap(WatchProtocol.date(fromTimestamp: iso))
    }

    func testRecordingLapsFollowTheSharedWatchCases() throws {
        let vectors = try sharedFixture("lap_mark_vectors.json")
        for spec in try sharedCases(vectors, "watchCases") {
            let name = spec["name"] as? String ?? "?"
            let startedAt = try start(try XCTUnwrap(spec["startedAt"] as? String, name))
            var recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: startedAt)

            for event in try XCTUnwrap(spec["events"] as? [[String: Any]], name) {
                func time(_ key: String) -> Date? {
                    return (event[key] as? NSNumber).map {
                        startedAt.addingTimeInterval($0.doubleValue / 1000)
                    }
                }
                if let date = time("pauseAtMillis") {
                    recording.pause(at: date)
                } else if let date = time("resumeAtMillis") {
                    recording.resume(at: date)
                } else if let date = time("lapAtMillis") {
                    let distance = (event["distanceMeters"] as? NSNumber)?.doubleValue
                    _ = recording.lap(at: date, distanceMeters: distance)
                } else {
                    XCTFail("unknown event in \(name)")
                }
            }

            let expected = try XCTUnwrap(spec["expect"] as? [[String: Any]], name).map {
                LapMarkData(
                    at: $0["at"] as? String ?? "",
                    elapsedSeconds: ($0["elapsedSeconds"] as? NSNumber)?.intValue ?? -1,
                    distanceMeters: ($0["distanceMeters"] as? NSNumber)?.doubleValue)
            }
            XCTAssertEqual(recording.laps, expected, name)
        }
    }

    func testTheLapsFollowTheSharedLapCases() throws {
        let vectors = try sharedFixture("lap_mark_vectors.json")
        func number(_ value: Any?) -> Double? {
            return (value as? NSNumber)?.doubleValue
        }
        for spec in try sharedCases(vectors, "lapCases") {
            let name = spec["name"] as? String ?? "?"
            let marks = try XCTUnwrap(spec["marks"] as? [[String: Any]], name).map {
                LapMarkData(
                    at: $0["at"] as? String ?? "",
                    elapsedSeconds: ($0["elapsedSeconds"] as? NSNumber)?.intValue ?? -1,
                    distanceMeters: number($0["distanceMeters"]))
            }
            let end = (spec["end"] as? [String: Any]).map {
                WorkoutLap.End(
                    elapsedSeconds: ($0["elapsedSeconds"] as? NSNumber)?.intValue ?? -1,
                    distanceMeters: number($0["distanceMeters"]))
            }
            let expected = try XCTUnwrap(spec["expect"] as? [[String: Any]], name).map {
                WorkoutLap(
                    number: ($0["number"] as? NSNumber)?.intValue ?? -1,
                    seconds: ($0["seconds"] as? NSNumber)?.intValue ?? -1,
                    distanceMeters: number($0["meters"]))
            }
            XCTAssertEqual(WorkoutLap.laps(marks, end: end), expected, name)
        }
    }

    // MARK: - The Laps page

    private let posix = Locale(identifier: "en_US_POSIX")

    func testTheLapsPageShowsTheRunningLapAndTheLastOne() throws {
        let laps = [
            WorkoutLap(number: 1, seconds: 125, distanceMeters: 400),
            WorkoutLap(number: 2, seconds: 75, distanceMeters: 300),
        ]

        let display = try XCTUnwrap(WorkoutLapDisplay(laps: laps, activityType: .run, imperial: false, locale: posix))

        XCTAssertEqual(display.title, "Lap 2")
        XCTAssertEqual(display.time, "01:15")
        // 300 m in 75 s is 4:10 per kilometre.
        XCTAssertEqual(display.paceOrSpeed?.value, "4:10")
        XCTAssertEqual(display.distance?.value, WorkoutFormat.distanceValue(300, imperial: false, locale: posix))
        XCTAssertEqual(display.lastLap, "Last lap 02:05")
    }

    func testTheFirstLapHasNoLastLapAndALapWithoutDistanceNoPace() throws {
        let display = try XCTUnwrap(WorkoutLapDisplay(
            laps: [WorkoutLap(number: 1, seconds: 60, distanceMeters: nil)],
            activityType: .ride,
            imperial: false,
            locale: posix
        ))

        XCTAssertEqual(display.title, "Lap 1")
        XCTAssertNil(display.lastLap)
        XCTAssertNil(display.paceOrSpeed)
        XCTAssertNil(display.distance)
        XCTAssertNil(WorkoutLapDisplay(laps: [], activityType: .run, imperial: false))
    }

    func testAPressReturnsItsMarkAndAnIgnoredOneReturnsNil() throws {
        let startedAt = try start("2027-01-15T10:00:00.000Z")
        var recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: startedAt)

        let mark = recording.lap(at: startedAt.addingTimeInterval(125), distanceMeters: 410.5)

        XCTAssertEqual(mark, LapMarkData(at: "2027-01-15T10:02:05.000Z", elapsedSeconds: 125, distanceMeters: 410.5))
        XCTAssertNil(recording.lap(at: startedAt.addingTimeInterval(125.5), distanceMeters: 411))
        XCTAssertEqual(recording.laps, [try XCTUnwrap(mark)])
    }

    func testTheLapsSurviveARelaunch() throws {
        let startedAt = try start("2027-01-15T10:00:00.000Z")
        var recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: startedAt)
        _ = recording.lap(at: startedAt.addingTimeInterval(60), distanceMeters: 150)
        _ = recording.lap(at: startedAt.addingTimeInterval(130), distanceMeters: nil)

        let decoded = try JSONDecoder().decode(WatchRecording.self, from: JSONEncoder().encode(recording))

        XCTAssertEqual(decoded, recording)
        XCTAssertEqual(decoded.laps.count, 2)
        XCTAssertEqual(decoded.laps[0].distanceMeters, 150)
        XCTAssertNil(decoded.laps[1].distanceMeters)
    }

    func testARecordingSavedBeforeLapsLoadsWithoutAny() throws {
        let startedAt = try start("2027-01-15T10:00:00.000Z")
        let recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: startedAt)
        var json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: JSONEncoder().encode(recording)) as? [String: Any])
        json.removeValue(forKey: "laps")

        let decoded = try JSONDecoder().decode(
            WatchRecording.self, from: JSONSerialization.data(withJSONObject: json))

        XCTAssertEqual(decoded.laps, [])
        XCTAssertEqual(decoded, recording)
    }
}
