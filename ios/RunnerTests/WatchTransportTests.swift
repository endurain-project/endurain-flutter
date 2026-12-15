import Foundation
import XCTest

@testable import Runner

final class HandoffFileStoreTests: XCTestCase {
    private var directory: URL!
    private var store: HandoffFileStore!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        store = HandoffFileStore(directory: directory)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    private func entry(_ sessionId: String) -> HandoffFileStore.Entry? {
        return ((try? store.entries()) ?? []).first { $0.sessionId == sessionId }
    }

    private func storedData(_ sessionId: String) -> Data? {
        return entry(sessionId).flatMap { try? Data(contentsOf: $0.url) }
    }

    func testMissingDirectoryIsAnEmptyStore() throws {
        XCTAssertTrue(try store.entries().isEmpty)
        XCTAssertTrue(store.isEmpty)
    }

    func testSavesAndListsBySessionId() throws {
        try store.save(Data("a".utf8), sessionId: "session-a")
        try store.save(Data("b".utf8), sessionId: "session/b")

        let ids = try store.entries().map { $0.sessionId }
        XCTAssertEqual(Set(ids), ["session-a", "session/b"])
        XCTAssertEqual(storedData("session/b"), Data("b".utf8))
        XCTAssertTrue(try store.entries().allSatisfy { $0.deliveredAt == nil })
    }

    func testSavingTheSameSessionAgainKeepsOneCopy() throws {
        try store.save(Data("first".utf8), sessionId: "s")
        store.markDelivered("s")
        try store.save(Data("second".utf8), sessionId: "s")

        let entries = try store.entries()
        XCTAssertEqual(entries.count, 1)
        XCTAssertNil(entries[0].deliveredAt)
        XCTAssertEqual(storedData("s"), Data("second".utf8))
    }

    func testFileNamesAreInjective() throws {
        // Ids that a lossy encoding (dropping or replacing characters) would
        // merge into one file.
        let ids = ["a_b", "a/b", "a b", "a.b", "a:b", "ä"]
        for id in ids {
            try store.save(Data(id.utf8), sessionId: id)
        }
        XCTAssertEqual(Set(try store.entries().map { $0.sessionId }), Set(ids))
        for id in ids {
            XCTAssertEqual(storedData(id), Data(id.utf8))
        }
    }

    func testRejectsUnusableSessionIds() {
        XCTAssertThrowsError(try store.save(Data(), sessionId: ""))
        let tooLong = String(repeating: "x", count: HandoffFileStore.maxSessionIdBytes + 1)
        XCTAssertThrowsError(try store.save(Data(), sessionId: tooLong))
    }

    func testMarkDeliveredKeepsTheEntry() throws {
        try store.save(Data("a".utf8), sessionId: "s")
        let deliveredAt = Date(timeIntervalSince1970: 1_800_000_000)
        store.markDelivered("s", at: deliveredAt)

        let entry = try XCTUnwrap(entry("s"))
        XCTAssertEqual(
            try XCTUnwrap(entry.deliveredAt).timeIntervalSince1970,
            deliveredAt.timeIntervalSince1970,
            accuracy: 1
        )
        XCTAssertEqual(storedData("s"), Data("a".utf8))
    }

    func testRemoveDropsPendingAndDeliveredCopies() throws {
        try store.save(Data("a".utf8), sessionId: "pending")
        try store.save(Data("b".utf8), sessionId: "delivered")
        store.markDelivered("delivered")

        store.remove("pending")
        store.remove("delivered")

        XCTAssertTrue(store.isEmpty)
    }

    func testTransfersPendingAndLongUnacknowledgedDeliveredEntries() throws {
        let now = Date()
        try store.save(Data(), sessionId: "pending")
        try store.save(Data(), sessionId: "unacknowledged")
        try store.save(Data(), sessionId: "recent")
        store.markDelivered("unacknowledged", at: now.addingTimeInterval(-40 * 24 * 3600))
        store.markDelivered("recent", at: now.addingTimeInterval(-60))

        let toSend = store.entriesToTransfer(at: now, baseDelay: 600, maxDelay: 86_400)

        XCTAssertEqual(Set(toSend.map { $0.sessionId }), ["pending", "unacknowledged"])
        // Choosing what to transfer drops nothing.
        XCTAssertEqual(try store.entries().count, 3)
    }

    func testRedeliveryRestartsTheDeliveredClock() throws {
        let now = Date()
        try store.save(Data("route".utf8), sessionId: "s")
        store.markDelivered("s", at: now.addingTimeInterval(-3600))
        XCTAssertEqual(store.entriesToTransfer(at: now, baseDelay: 600, maxDelay: 86_400).count, 1)

        store.markDelivered("s", at: now)

        let entry = try XCTUnwrap(entry("s"))
        XCTAssertEqual(try XCTUnwrap(entry.deliveredAt).timeIntervalSince(now), 0, accuracy: 1)
        XCTAssertEqual(storedData("s"), Data("route".utf8))
        XCTAssertTrue(store.entriesToTransfer(at: now, baseDelay: 600, maxDelay: 86_400).isEmpty)
    }

    func testRedeliveryDelayDoublesUpToTheCap() {
        func delay(_ attempts: Int) -> TimeInterval {
            return HandoffFileStore.redeliveryDelay(
                afterAttempts: attempts,
                baseDelay: 600,
                maxDelay: 86_400
            )
        }
        XCTAssertEqual(delay(0), 600)
        XCTAssertEqual(delay(1), 600)
        XCTAssertEqual(delay(2), 1_200)
        XCTAssertEqual(delay(3), 2_400)
        XCTAssertEqual(delay(8), 76_800)
        XCTAssertEqual(delay(9), 86_400)
        XCTAssertEqual(delay(500), 86_400)
    }

    func testEachUnacknowledgedDeliveryLengthensTheWait() throws {
        let now = Date()
        try store.save(Data("route".utf8), sessionId: "s")

        store.markDelivered("s", at: now)
        XCTAssertEqual(try XCTUnwrap(entry("s")).deliveryAttempts, 1)
        store.markDelivered("s", at: now)
        XCTAssertEqual(try XCTUnwrap(entry("s")).deliveryAttempts, 2)
        store.markDelivered("s", at: now)
        XCTAssertEqual(try XCTUnwrap(entry("s")).deliveryAttempts, 3)

        // After three deliveries the wait is 4 x the base delay.
        func due(after seconds: TimeInterval) -> Bool {
            return !store.entriesToTransfer(
                at: now.addingTimeInterval(seconds),
                baseDelay: 600,
                maxDelay: 86_400
            ).isEmpty
        }
        XCTAssertFalse(due(after: 2_399))
        XCTAssertTrue(due(after: 2_400))
        // Redelivering it never deletes it.
        XCTAssertEqual(storedData("s"), Data("route".utf8))
    }

    func testAttemptsSurviveANewStoreInstanceAndResetOnSave() throws {
        let now = Date()
        try store.save(Data("a".utf8), sessionId: "s")
        store.markDelivered("s", at: now)
        store.markDelivered("s", at: now)

        let reopened = HandoffFileStore(directory: directory)
        XCTAssertEqual(try XCTUnwrap(reopened.entries().first).deliveryAttempts, 2)

        try store.save(Data("b".utf8), sessionId: "s")
        XCTAssertEqual(try XCTUnwrap(entry("s")).deliveryAttempts, 0)
        store.markDelivered("s", at: now)
        XCTAssertEqual(try XCTUnwrap(entry("s")).deliveryAttempts, 1)
    }

    func testRemoveAlsoDropsTheAttemptCount() throws {
        try store.save(Data("a".utf8), sessionId: "s")
        store.markDelivered("s")
        store.remove("s")

        XCTAssertTrue(store.isEmpty)
        let leftovers = (try? FileManager.default.contentsOfDirectory(atPath: directory.path)) ?? []
        XCTAssertTrue(leftovers.isEmpty)
    }

    func testPruneDropsWhatWasSavedBeforeTheCutoff() throws {
        let cutoff = Date().addingTimeInterval(-60 * 60)
        try store.save(Data("old".utf8), sessionId: "old")
        try store.save(Data("old".utf8), sessionId: "old-delivered")
        try store.save(Data("new".utf8), sessionId: "new")
        for id in ["old", "old-delivered"] {
            try FileManager.default.setAttributes(
                [.creationDate: cutoff.addingTimeInterval(-1)],
                ofItemAtPath: try XCTUnwrap(entry(id)).url.path
            )
        }
        // A later delivery does not make an old workout new.
        store.markDelivered("old-delivered", at: cutoff.addingTimeInterval(60))

        XCTAssertEqual(Set(store.pruneSavedBefore(cutoff)), ["old", "old-delivered"])
        XCTAssertEqual(try store.entries().map { $0.sessionId }, ["new"])
        XCTAssertTrue(store.pruneSavedBefore(cutoff).isEmpty)
    }

    func testSavingAgainRestartsTheSavedClock() throws {
        let cutoff = Date().addingTimeInterval(-60 * 60)
        try store.save(Data("a".utf8), sessionId: "s")
        try FileManager.default.setAttributes(
            [.creationDate: cutoff.addingTimeInterval(-1)],
            ofItemAtPath: try XCTUnwrap(entry("s")).url.path
        )

        try store.save(Data("b".utf8), sessionId: "s")

        XCTAssertTrue(store.pruneSavedBefore(cutoff).isEmpty)
        XCTAssertEqual(storedData("s"), Data("b".utf8))
    }

    func testMarkDeliveredIgnoresAnUnknownSession() throws {
        store.markDelivered("missing")
        XCTAssertTrue(store.isEmpty)
    }

    func testIgnoresForeignFiles() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data().write(to: directory.appendingPathComponent("notes.txt"))
        try Data().write(to: directory.appendingPathComponent("zz.json"))
        try store.save(Data(), sessionId: "s")

        XCTAssertEqual(try store.entries().map { $0.sessionId }, ["s"])
    }
}

final class WatchRecordingTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    func testElapsedSecondsExcludePauses() {
        var recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: start)
        XCTAssertEqual(recording.elapsedSeconds(at: start.addingTimeInterval(60)), 60)

        recording.pause(at: start.addingTimeInterval(60))
        XCTAssertTrue(recording.isPaused)
        XCTAssertEqual(recording.elapsedSeconds(at: start.addingTimeInterval(600)), 60)

        recording.resume(at: start.addingTimeInterval(120))
        XCTAssertEqual(recording.segmentIndex, 1)
        XCTAssertEqual(recording.elapsedSeconds(at: start.addingTimeInterval(150)), 90)
    }

    func testRepeatedPauseOrResumeIsIgnored() {
        var recording = WatchRecording(sessionId: "s", activityType: .ride, startedAt: start)
        recording.resume(at: start.addingTimeInterval(10))
        XCTAssertEqual(recording.segmentIndex, 0)

        recording.pause(at: start.addingTimeInterval(30))
        recording.pause(at: start.addingTimeInterval(50))
        XCTAssertEqual(recording.elapsedSeconds(at: start.addingTimeInterval(100)), 30)
    }

    func testPointRoundTripsThroughJson() throws {
        let point = WatchRecordedPoint(
            timestamp: start,
            latitude: 38.7,
            longitude: -9.1,
            segmentIndex: 2,
            elevationMeters: 12.5,
            horizontalAccuracyMeters: 4,
            verticalAccuracyMeters: 3,
            headingDegrees: 90,
            speedMetersPerSecond: 3.2,
            speedAccuracyMetersPerSecond: 0.5,
            heartRateBpm: 151
        )
        let data = try JSONSerialization.data(withJSONObject: point.jsonObject())
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

        XCTAssertEqual(json["t"] as? String, "2027-01-15T08:00:00.000Z")
        XCTAssertEqual(WatchRecordedPoint(json: json), point)
    }

    func testPointRejectsOutOfRangeCoordinates() {
        XCTAssertNil(WatchRecordedPoint(json: ["t": "2027-01-15T08:00:00.000Z", "lat": 91, "lon": 0]))
        XCTAssertNil(WatchRecordedPoint(json: ["t": "2027-01-15T08:00:00.000Z", "lat": 0, "lon": 181]))
        XCTAssertNil(WatchRecordedPoint(json: ["lat": 0, "lon": 0]))
    }
}

final class WatchRecordingStoreTests: XCTestCase {
    private var directory: URL!
    private var store: WatchRecordingStore!
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        store = WatchRecordingStore(directory: directory)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    func testNothingToLoadWithoutARecording() {
        XCTAssertNil(store.load())
    }

    func testRestoresTheRecordingAndItsPoints() throws {
        var recording = WatchRecording(sessionId: "s", activityType: .hike, startedAt: start)
        try store.begin(recording)
        try store.append([point(at: 1), point(at: 2)])
        recording.pause(at: start.addingTimeInterval(5))
        try store.update(recording)
        try store.append([point(at: 3)])

        let loaded = try XCTUnwrap(store.load())
        XCTAssertEqual(loaded.recording, recording)
        XCTAssertEqual(loaded.points.map { $0.timestamp }, [1, 2, 3].map { start.addingTimeInterval($0) })
    }

    func testSkipsALineCutShortByACrash() throws {
        try store.begin(WatchRecording(sessionId: "s", activityType: .run, startedAt: start))
        try store.append([point(at: 1)])
        let handle = try FileHandle(forWritingTo: directory.appendingPathComponent("points.jsonl"))
        try handle.seekToEnd()
        try handle.write(contentsOf: Data("{\"t\":\"2027-01-15T08:0".utf8))
        try handle.close()

        XCTAssertEqual(try XCTUnwrap(store.load()).points.count, 1)
    }

    func testAppendAfterALineCutShortKeepsTheNewPoints() throws {
        try store.begin(WatchRecording(sessionId: "s", activityType: .run, startedAt: start))
        try store.append([point(at: 1)])
        let handle = try FileHandle(forWritingTo: directory.appendingPathComponent("points.jsonl"))
        try handle.seekToEnd()
        try handle.write(contentsOf: Data("{\"t\":\"2027-01-15T08:0".utf8))
        try handle.close()

        try store.append([point(at: 2), point(at: 3)])

        XCTAssertEqual(
            try XCTUnwrap(store.load()).points.map { $0.timestamp },
            [1, 2, 3].map { start.addingTimeInterval($0) }
        )
    }

    func testLoadClearsARecordingThatCannotBeRead() throws {
        try store.begin(WatchRecording(sessionId: "s", activityType: .run, startedAt: start))
        try store.append([point(at: 1)])
        try Data("{not json".utf8).write(to: directory.appendingPathComponent("recording.json"))

        XCTAssertNil(store.load())
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.path))
    }

    func testBeginDiscardsThePreviousRecording() throws {
        try store.begin(WatchRecording(sessionId: "old", activityType: .run, startedAt: start))
        try store.append([point(at: 1)])
        try store.begin(WatchRecording(sessionId: "new", activityType: .walk, startedAt: start))

        let loaded = try XCTUnwrap(store.load())
        XCTAssertEqual(loaded.recording.sessionId, "new")
        XCTAssertTrue(loaded.points.isEmpty)
    }

    func testRestoresTheHeartRateReadingsInOrder() throws {
        try store.begin(WatchRecording(sessionId: "s", activityType: .run, startedAt: start))
        try store.appendHeartRates([reading(at: 1, bpm: 120), reading(at: 2, bpm: 125)])
        try store.appendHeartRates([reading(at: 3, bpm: 130)])

        XCTAssertEqual(
            try XCTUnwrap(store.load()).heartRates,
            [reading(at: 1, bpm: 120), reading(at: 2, bpm: 125), reading(at: 3, bpm: 130)]
        )
    }

    func testWritesReadingsWithoutASegmentAndReadsOldLinesThatHaveOne() throws {
        try store.begin(WatchRecording(sessionId: "s", activityType: .run, startedAt: start))
        try store.appendHeartRates([reading(at: 1, bpm: 120)])
        let file = directory.appendingPathComponent("heartrate.jsonl")
        let written = try XCTUnwrap(
            JSONSerialization.jsonObject(with: try Data(contentsOf: file).dropLast()) as? [String: Any]
        )
        XCTAssertEqual(Set(written.keys), ["t", "bpm"])

        // Logged by a build that still stamped each reading with its segment.
        let handle = try FileHandle(forWritingTo: file)
        try handle.seekToEnd()
        try handle.write(contentsOf: Data("{\"t\":\"2027-01-15T08:00:02.000Z\",\"bpm\":125,\"seg\":1}\n".utf8))
        try handle.close()

        XCTAssertEqual(
            try XCTUnwrap(store.load()).heartRates,
            [reading(at: 1, bpm: 120), reading(at: 2, bpm: 125)]
        )
    }

    func testSkipsAHeartRateLineCutShortByACrash() throws {
        try store.begin(WatchRecording(sessionId: "s", activityType: .run, startedAt: start))
        try store.appendHeartRates([reading(at: 1, bpm: 120)])
        let handle = try FileHandle(forWritingTo: directory.appendingPathComponent("heartrate.jsonl"))
        try handle.seekToEnd()
        try handle.write(contentsOf: Data("{\"t\":\"2027-01-15T08:0".utf8))
        try handle.close()
        try store.appendHeartRates([reading(at: 2, bpm: 121)])

        XCTAssertEqual(try XCTUnwrap(store.load()).heartRates.map { $0.bpm }, [120, 121])
    }

    func testBeginAndClearDiscardTheHeartRateReadings() throws {
        try store.begin(WatchRecording(sessionId: "old", activityType: .run, startedAt: start))
        try store.appendHeartRates([reading(at: 1, bpm: 120)])
        try store.begin(WatchRecording(sessionId: "new", activityType: .run, startedAt: start))
        XCTAssertEqual(try XCTUnwrap(store.load()).heartRates, [])

        try store.appendHeartRates([reading(at: 1, bpm: 120)])
        store.clear()
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.path))
    }

    func testClearRemovesEverything() throws {
        try store.begin(WatchRecording(sessionId: "s", activityType: .run, startedAt: start))
        store.clear()
        XCTAssertNil(store.load())
    }

    private func reading(at seconds: TimeInterval, bpm: Int) -> WatchHeartRateReading {
        return WatchHeartRateReading(timestamp: start.addingTimeInterval(seconds), bpm: bpm)
    }

    private func point(at seconds: TimeInterval) -> WatchRecordedPoint {
        return WatchRecordedPoint(
            timestamp: start.addingTimeInterval(seconds),
            latitude: 38.7,
            longitude: -9.1,
            segmentIndex: 0
        )
    }
}

final class WatchHandoffBuilderTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    func testBuildsTheEnvelopeDartReads() throws {
        var recording = WatchRecording(sessionId: "B7E2", activityType: .ride, startedAt: start)
        recording.pause(at: start.addingTimeInterval(30))
        recording.resume(at: start.addingTimeInterval(60))
        let points = [
            WatchRecordedPoint(timestamp: start.addingTimeInterval(70), latitude: 1, longitude: 2, segmentIndex: 1),
            WatchRecordedPoint(timestamp: start.addingTimeInterval(10), latitude: 3, longitude: 4, segmentIndex: 0),
        ]

        let data = try WatchHandoffBuilder.data(
            recording: recording,
            points: points,
            heartRates: [],
            distanceMeters: nil,
            endedAt: start.addingTimeInterval(90),
            elapsedSeconds: 59.6,
            healthWorkoutId: "HK-UUID"
        )
        let envelope = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

        XCTAssertEqual(envelope["version"] as? Int, 2)
        XCTAssertEqual(envelope["source"] as? String, "appleWatch")
        XCTAssertEqual(envelope["healthWorkoutId"] as? String, "HK-UUID")
        let session = try XCTUnwrap(envelope["session"] as? [String: Any])
        XCTAssertEqual(session["schemaVersion"] as? Int, 3)
        XCTAssertEqual(session["localSessionId"] as? String, "B7E2")
        XCTAssertEqual(session["activityType"] as? String, "ride")
        XCTAssertEqual(session["status"] as? String, "completed")
        XCTAssertEqual(session["startedAt"] as? String, "2027-01-15T08:00:00.000Z")
        XCTAssertEqual(session["endedAt"] as? String, "2027-01-15T08:01:30.000Z")
        XCTAssertEqual(session["elapsedDurationSeconds"] as? Int, 60)
        XCTAssertEqual(session["currentSegmentIndex"] as? Int, 1)
        let encodedPoints = try XCTUnwrap(envelope["points"] as? [[String: Any]])
        XCTAssertEqual(encodedPoints.map { $0["seg"] as? Int }, [0, 1], "points are sorted by time")
    }

    func testListsEveryPauseAndClosesAnOpenOneAtTheEnd() throws {
        var recording = WatchRecording(sessionId: "s", activityType: .walk, startedAt: start)
        func envelope(endedAt seconds: TimeInterval) -> [String: Any] {
            return WatchHandoffBuilder.envelope(
                recording: recording,
                points: [],
                heartRates: [],
                distanceMeters: nil,
                endedAt: start.addingTimeInterval(seconds),
                elapsedSeconds: 0,
                healthWorkoutId: nil
            )
        }
        func pauses(_ envelope: [String: Any]) -> [[String]] {
            return (envelope["pauses"] as? [[String: Any]] ?? []).map {
                [$0["start"] as? String ?? "", $0["end"] as? String ?? ""]
            }
        }
        XCTAssertEqual((envelope(endedAt: 10)["pauses"] as? [Any])?.count, 0)

        recording.pause(at: start.addingTimeInterval(20))
        recording.resume(at: start.addingTimeInterval(40))
        recording.pause(at: start.addingTimeInterval(70))

        XCTAssertEqual(pauses(envelope(endedAt: 90)), [
            ["2027-01-15T08:00:20.000Z", "2027-01-15T08:00:40.000Z"],
            ["2027-01-15T08:01:10.000Z", "2027-01-15T08:01:30.000Z"],
        ])
    }

    func testOmitsAMissingHealthWorkoutId() {
        let envelope = WatchHandoffBuilder.envelope(
            recording: WatchRecording(sessionId: "s", activityType: .run, startedAt: start),
            points: [],
            heartRates: [],
            distanceMeters: nil,
            endedAt: start,
            elapsedSeconds: 0,
            healthWorkoutId: ""
        )
        XCTAssertNil(envelope["healthWorkoutId"])
    }

    func testCarriesTheHeartRateByTimeAndTheDistanceOnlyWhenAboveZero() throws {
        let recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: start)
        let readings = [
            WatchHeartRateReading(timestamp: start.addingTimeInterval(20), bpm: 130),
            WatchHeartRateReading(timestamp: start.addingTimeInterval(10), bpm: 120),
        ]
        func build(_ distance: Double?, _ heartRates: [WatchHeartRateReading]) -> [String: Any] {
            return WatchHandoffBuilder.envelope(
                recording: recording,
                points: [],
                heartRates: heartRates,
                distanceMeters: distance,
                endedAt: start.addingTimeInterval(30),
                elapsedSeconds: 30,
                healthWorkoutId: nil
            )
        }

        let full = build(1500.5, readings)
        XCTAssertEqual(full["distanceMeters"] as? Double, 1500.5)
        let encoded = try XCTUnwrap(full["heartRate"] as? [[String: Any]])
        XCTAssertEqual(encoded.map { $0["bpm"] as? Int }, [120, 130])
        XCTAssertEqual(encoded.map { Set($0.keys) }, [["t", "bpm"], ["t", "bpm"]])
        XCTAssertEqual(encoded.first?["t"] as? String, "2027-01-15T08:00:10.000Z")

        XCTAssertNil(build(0, [])["distanceMeters"])
        XCTAssertNil(build(nil, [])["distanceMeters"])
        XCTAssertEqual((build(nil, [])["heartRate"] as? [Any])?.count, 0)
    }

    func testAnInterruptedRecordingEndsAtItsLastHeartRateWhenThatIsLater() {
        let recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: start)
        let readings = [
            WatchHeartRateReading(timestamp: start.addingTimeInterval(120), bpm: 130),
            WatchHeartRateReading(timestamp: start.addingTimeInterval(40), bpm: 120),
        ]
        let points = [
            WatchRecordedPoint(timestamp: start.addingTimeInterval(90), latitude: 0, longitude: 0, segmentIndex: 0),
        ]
        XCTAssertEqual(
            WatchHandoffBuilder.endOfInterruptedRecording(recording, points: [], heartRates: readings),
            start.addingTimeInterval(120)
        )
        XCTAssertEqual(
            WatchHandoffBuilder.endOfInterruptedRecording(recording, points: points, heartRates: readings),
            start.addingTimeInterval(120)
        )
        XCTAssertEqual(
            WatchHandoffBuilder.endOfInterruptedRecording(recording, points: points, heartRates: []),
            start.addingTimeInterval(90)
        )
    }

    func testAnInterruptedRecordingEndsAtItsLastPoint() {
        let recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: start)
        XCTAssertEqual(WatchHandoffBuilder.endOfInterruptedRecording(recording, points: [], heartRates: []), start)
        let points = [30, 90, 60].map {
            WatchRecordedPoint(timestamp: start.addingTimeInterval($0), latitude: 0, longitude: 0, segmentIndex: 0)
        }
        XCTAssertEqual(
            WatchHandoffBuilder.endOfInterruptedRecording(recording, points: points, heartRates: []),
            start.addingTimeInterval(90)
        )
    }
}

final class WatchProtocolTests: XCTestCase {
    func testTimestampsAreWrittenWithMillisecondsAndReadWithOrWithout() throws {
        let date = Date(timeIntervalSince1970: 1_800_000_000.25)
        XCTAssertEqual(WatchProtocol.timestamp(date), "2027-01-15T08:00:00.250Z")

        XCTAssertEqual(
            try XCTUnwrap(WatchProtocol.date(fromTimestamp: "2027-01-15T08:00:00.250Z")).timeIntervalSince1970,
            date.timeIntervalSince1970,
            accuracy: 0.0005
        )
        XCTAssertEqual(
            WatchProtocol.date(fromTimestamp: "2027-01-15T08:00:00Z"),
            Date(timeIntervalSince1970: 1_800_000_000)
        )
        XCTAssertNil(WatchProtocol.date(fromTimestamp: "2027-01-15"))
        XCTAssertNil(WatchProtocol.date(fromTimestamp: ""))
    }

    func testAutoPauseSettingsNeedADelayOfASecondOrMore() {
        func settings(delay: Int) -> WatchAutoPauseSettings? {
            return WatchProtocol.autoPauseSettings(in: [
                WatchProtocol.keyVersion: WatchProtocol.payloadVersion,
                WatchProtocol.keyAutoPauseEnabled: true,
                WatchProtocol.keyAutoPauseDelaySeconds: delay,
            ])
        }
        XCTAssertEqual(WatchProtocol.minAutoPauseDelaySeconds, 1)
        XCTAssertEqual(settings(delay: 1), WatchAutoPauseSettings(enabled: true, delaySeconds: 1))
        XCTAssertNil(settings(delay: 0))
        XCTAssertNil(settings(delay: -5))
    }

    func testAcknowledgementRoundTrips() {
        let ack = WatchProtocol.acknowledgement(sessionId: "s1")
        XCTAssertEqual(WatchProtocol.acknowledgedSessionId(in: ack), "s1")
        XCTAssertNil(WatchProtocol.acknowledgedSessionId(in: WatchProtocol.handoffMetadata(sessionId: "s1")))
        XCTAssertNil(WatchProtocol.acknowledgedSessionId(in: ["kind": "ack", "sessionId": ""]))
    }

    func testLinkStatusMapping() {
        func status(
            supported: Bool = true,
            activated: Bool = true,
            paired: Bool = true,
            installed: Bool = true,
            reachable: Bool = true
        ) -> String {
            return WatchLinkState.status(
                isSupported: supported,
                isActivated: activated,
                isPaired: paired,
                isWatchAppInstalled: installed,
                isReachable: reachable
            )
        }
        XCTAssertEqual(status(supported: false), "unsupported")
        XCTAssertEqual(status(activated: false), "unavailable")
        XCTAssertEqual(status(paired: false), "unpaired")
        XCTAssertEqual(status(installed: false), "appNotInstalled")
        XCTAssertEqual(status(reachable: false), "disconnected")
        XCTAssertEqual(status(), "connected")
    }
}

final class WatchConnectivityBridgeTests: XCTestCase {
    private var directory: URL!
    private var defaults: UserDefaults!
    private var suiteName: String!
    private var bridge: WatchConnectivityBridge!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        suiteName = "watch-bridge-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        bridge = WatchConnectivityBridge(
            inbox: HandoffFileStore(directory: directory.appendingPathComponent("inbox")),
            defaults: defaults
        )
    }

    override func tearDownWithError() throws {
        defaults.removePersistentDomain(forName: suiteName)
        try? FileManager.default.removeItem(at: directory)
    }

    func testStoresAReceivedFileUnderTheMetadataSessionId() throws {
        let file = try write(envelope(sessionId: "from-body"))

        XCTAssertEqual(bridge.storeReceivedHandoff(
            fileURL: file,
            metadata: WatchProtocol.handoffMetadata(sessionId: "from-metadata")
        ), .stored)
        XCTAssertEqual(try bridge.inbox.entries().map { $0.sessionId }, ["from-metadata"])
    }

    func testFallsBackToTheSessionIdInTheEnvelope() throws {
        let file = try write(envelope(sessionId: "from-body"))

        XCTAssertEqual(bridge.storeReceivedHandoff(fileURL: file, metadata: nil), .stored)
        XCTAssertEqual(try bridge.inbox.entries().map { $0.sessionId }, ["from-body"])
    }

    func testDropsAFileWithoutASessionId() throws {
        let file = try write(Data("not json".utf8))

        XCTAssertEqual(bridge.storeReceivedHandoff(fileURL: file, metadata: [:]), .dropped)
        XCTAssertTrue(bridge.inbox.isEmpty)
    }

    func testAcknowledgeRemovesTheSessionAndQueuesTheAcknowledgement() throws {
        try bridge.inbox.save(envelope(sessionId: "s"), sessionId: "s")

        bridge.acknowledge(sessionId: "s")
        bridge.acknowledge(sessionId: "s")

        XCTAssertTrue(bridge.inbox.isEmpty)
        // The simulator has no paired watch, so the acknowledgement stays
        // queued (once) for when one is.
        XCTAssertEqual(bridge.pendingAcknowledgements(), ["s"])
    }

    func testReadInboxReturnsReadableEnvelopesOnly() throws {
        try bridge.inbox.save(envelope(sessionId: "good"), sessionId: "good")
        try bridge.inbox.save(Data("{broken".utf8), sessionId: "broken")

        let handoffs = try WatchTransportChannel.readInbox(bridge.inbox).get()

        XCTAssertEqual(handoffs.count, 1)
        let session = try XCTUnwrap(handoffs.first?["session"] as? [String: Any])
        XCTAssertEqual(session["localSessionId"] as? String, "good")
        // The unreadable one stays for a later app version.
        XCTAssertEqual(try bridge.inbox.entries().count, 2)
    }

    func testLeavesASessionFromANewerWatchAppUnprocessedAndUnacknowledged() throws {
        var metadata = WatchProtocol.handoffMetadata(sessionId: "newer")
        metadata[WatchProtocol.keyVersion] = WatchProtocol.payloadVersion + 1
        let file = try write(envelope(sessionId: "newer"))

        XCTAssertEqual(bridge.storeReceivedHandoff(fileURL: file, metadata: metadata), .deferred)

        // Never offered to Dart, so never acknowledged: the watch keeps it
        // for the app update that can read it.
        XCTAssertTrue(bridge.inbox.isEmpty)
        XCTAssertTrue(bridge.pendingAcknowledgements().isEmpty)
    }

    func testChecksTheEnvelopeVersionWhenTheMetadataHasNone() throws {
        let file = try write(envelope(sessionId: "newer", version: WatchProtocol.payloadVersion + 1))

        XCTAssertEqual(bridge.storeReceivedHandoff(fileURL: file, metadata: nil), .deferred)
        XCTAssertTrue(bridge.inbox.isEmpty)
    }

    func testDrainSkipsAStoredSessionFromANewerWatchApp() throws {
        try bridge.inbox.save(
            envelope(sessionId: "newer", version: WatchProtocol.payloadVersion + 1),
            sessionId: "newer"
        )

        XCTAssertTrue(try WatchTransportChannel.readInbox(bridge.inbox).get().isEmpty)
        XCTAssertEqual(try bridge.inbox.entries().count, 1)
    }

    func testAcceptsOlderAndUnversionedPayloads() {
        XCTAssertTrue(WatchProtocol.isSupported(version: nil))
        XCTAssertTrue(WatchProtocol.isSupported(version: 0))
        XCTAssertTrue(WatchProtocol.isSupported(version: WatchProtocol.payloadVersion))
        XCTAssertFalse(WatchProtocol.isSupported(version: WatchProtocol.payloadVersion + 1))
        XCTAssertFalse(WatchProtocol.isSupported(version: "1"))
    }

    func testAcceptsAnAcknowledgementFromANewerPhoneApp() {
        // The phone may update first; its acknowledgements must still clear
        // the watch outbox.
        var acknowledgement = WatchProtocol.acknowledgement(sessionId: "s")
        XCTAssertEqual(WatchProtocol.acknowledgedSessionId(in: acknowledgement), "s")

        acknowledgement[WatchProtocol.keyVersion] = WatchProtocol.payloadVersion + 1
        XCTAssertEqual(WatchProtocol.acknowledgedSessionId(in: acknowledgement), "s")
    }

    func testDropsAReceivedFileOverTheSizeLimit() throws {
        let file = try write(Data(repeating: 0x20, count: 9))

        XCTAssertNil(WatchConnectivityBridge.readHandoff(at: file, maxBytes: 8))
        XCTAssertEqual(WatchConnectivityBridge.readHandoff(at: file, maxBytes: 9)?.count, 9)
    }

    func testAcknowledgementsStayQueuedUntilHandedToTheTransfer() {
        bridge.acknowledge(sessionId: "a")
        bridge.acknowledge(sessionId: "b")
        var transferred: [String] = []

        bridge.transferPendingAcknowledgements { sessionId in
            // Still queued while being handed over, so a crash here loses
            // nothing.
            XCTAssertTrue(bridge.pendingAcknowledgements().contains(sessionId))
            transferred.append(sessionId)
        }

        XCTAssertEqual(transferred, ["a", "b"])
        XCTAssertTrue(bridge.pendingAcknowledgements().isEmpty)
    }

    private func envelope(sessionId: String, version: Int? = nil) -> Data {
        let recording = WatchRecording(
            sessionId: sessionId,
            activityType: .run,
            startedAt: Date(timeIntervalSince1970: 1_800_000_000)
        )
        var envelope = WatchHandoffBuilder.envelope(
            recording: recording,
            points: [],
            heartRates: [],
            distanceMeters: nil,
            endedAt: recording.startedAt,
            elapsedSeconds: 0,
            healthWorkoutId: nil
        )
        if let version {
            envelope[WatchProtocol.keyVersion] = version
        }
        return try! JSONSerialization.data(withJSONObject: envelope)
    }

    private func write(_ data: Data) throws -> URL {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent(UUID().uuidString)
        try data.write(to: url)
        return url
    }
}
