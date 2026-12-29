import XCTest

@testable import EndurainWatch

/// The watch's outbox policy: what is resent, when, and that only
/// the phone's confirmation or the user removes a workout. The store's own behaviour is covered by
/// `HandoffFileStoreTests` in RunnerTests; these pin the schedule the watch
/// app configures it with.
@MainActor
final class PhoneLinkTests: XCTestCase {
    private var directory: URL!
    private var outbox: HandoffFileStore!
    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() async throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PhoneLinkTests-\(UUID().uuidString)", isDirectory: true)
        outbox = HandoffFileStore(directory: directory)
        suiteName = "PhoneLinkTests-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: directory)
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func makeLink() -> PhoneLink {
        let glance = WorkoutGlanceStore(defaults: defaults, directory: directory.appendingPathComponent("glance")) {}
        return PhoneLink(outbox: outbox, defaults: defaults, glance: glance)
    }

    private func storedData(_ sessionId: String) -> Data? {
        let entry = ((try? outbox.entries()) ?? []).first { $0.sessionId == sessionId }
        return entry.flatMap { try? Data(contentsOf: $0.url) }
    }

    private func due(after seconds: TimeInterval, from now: Date) -> Bool {
        return !outbox.entriesToTransfer(
            at: now.addingTimeInterval(seconds),
            baseDelay: PhoneLink.redeliveryDelay,
            maxDelay: PhoneLink.maxRedeliveryDelay
        ).isEmpty
    }

    func testTheScheduleIsTenMinutesDoublingUpToADay() {
        XCTAssertEqual(PhoneLink.redeliveryDelay, 600)
        XCTAssertEqual(PhoneLink.maxRedeliveryDelay, 86_400)
        XCTAssertEqual(PhoneLink.retryDelay, 60)
        func delay(_ attempts: Int) -> TimeInterval {
            return HandoffFileStore.redeliveryDelay(
                afterAttempts: attempts,
                baseDelay: PhoneLink.redeliveryDelay,
                maxDelay: PhoneLink.maxRedeliveryDelay
            )
        }
        XCTAssertEqual(delay(1), 600)
        XCTAssertEqual(delay(2), 1_200)
        XCTAssertEqual(delay(3), 2_400)
        XCTAssertEqual(delay(20), 86_400)
    }

    func testAFreshWorkoutIsDueAndADeliveredOneWaitsForItsBackoff() throws {
        let now = Date()
        try outbox.save(Data("w".utf8), sessionId: "s")
        XCTAssertTrue(due(after: 0, from: now))

        outbox.markDelivered("s", at: now)
        XCTAssertFalse(due(after: 599, from: now))
        XCTAssertTrue(due(after: 600, from: now))

        outbox.markDelivered("s", at: now)
        XCTAssertFalse(due(after: 1_199, from: now))
        XCTAssertTrue(due(after: 1_200, from: now))
    }

    func testRedeliveringNeverDropsAWorkout() throws {
        try outbox.save(Data("w".utf8), sessionId: "s")
        for _ in 0..<30 {
            outbox.markDelivered("s")
        }
        XCTAssertEqual(storedData("s"), Data("w".utf8))
    }

    func testAWorkoutThePhoneNeverConfirmedSurvivesALaunchHoweverOld() throws {
        for id in ["unsent", "delivered"] {
            try outbox.save(Data("w".utf8), sessionId: id)
            let entry = try XCTUnwrap(outbox.entries().first { $0.sessionId == id })
            try FileManager.default.setAttributes(
                [.creationDate: Date().addingTimeInterval(-1_000 * 24 * 60 * 60)],
                ofItemAtPath: entry.url.path
            )
        }
        outbox.markDelivered("delivered")

        makeLink().session(.default, activationDidCompleteWith: .activated, error: nil)

        XCTAssertEqual(Set(try outbox.entries().map { $0.sessionId }), ["unsent", "delivered"])
    }

    func testDeletingRemovesOnlyThatWorkoutAndUpdatesTheList() async throws {
        let glance = WorkoutGlanceStore(defaults: defaults, directory: directory.appendingPathComponent("glance")) {}
        let link = PhoneLink(outbox: outbox, defaults: defaults, glance: glance)
        try outbox.save(Data("w".utf8), sessionId: "stuck")
        outbox.markDelivered("stuck")
        try outbox.save(Data("w".utf8), sessionId: "kept")

        await link.delete("stuck")

        XCTAssertNil(storedData("stuck"))
        XCTAssertNotNil(storedData("kept"))
        // The list is published from a task hopped to the main actor.
        try await Task.sleep(for: .milliseconds(200))
        XCTAssertEqual(link.waiting.map { $0.sessionId }, ["kept"])
        XCTAssertEqual(glance.load().waitingCount, 1)
    }

    func testTheWaitingWorkoutsAreListedOldestFirstWhateverWasSentLast() async throws {
        for (id, age) in [("newer", 60.0), ("older", 3_600.0)] {
            try outbox.save(Data("w".utf8), sessionId: id)
            let entry = try XCTUnwrap(outbox.entries().first { $0.sessionId == id })
            try FileManager.default.setAttributes(
                [.creationDate: Date().addingTimeInterval(-age)],
                ofItemAtPath: entry.url.path
            )
        }
        outbox.markDelivered("older", at: Date().addingTimeInterval(60))
        let link = makeLink()

        link.activate()

        try await Task.sleep(for: .milliseconds(200))
        XCTAssertEqual(link.waiting.map { $0.sessionId }, ["older", "newer"])
    }

    func testEnqueueKeepsTheWorkoutAndCountsItAsWaiting() async throws {
        let link = makeLink()
        // Off the main actor, where the workout manager's writer calls it.
        try await Task.detached { try link.enqueue(Data("w".utf8), sessionId: "queued") }.value

        XCTAssertEqual(storedData("queued"), Data("w".utf8))
        // The count is published from a task hopped to the main actor.
        try await Task.sleep(for: .milliseconds(200))
        XCTAssertEqual(link.waiting.count, 1)
    }

    func testEnqueueRejectsAnUnusableSessionId() {
        let link = makeLink()
        XCTAssertThrowsError(try link.enqueue(Data("w".utf8), sessionId: ""))
        XCTAssertEqual(link.waiting.count, 0)
    }

    func testAnAcknowledgementDropsTheWorkout() throws {
        let link = makeLink()
        try outbox.save(Data("w".utf8), sessionId: "done")

        link.session(
            .default,
            didReceiveUserInfo: WatchProtocol.acknowledgement(sessionId: "done")
        )

        XCTAssertNil(storedData("done"))
    }

    // MARK: - Settings from the phone

    func testAutoPauseIsOffUntilThePhoneSendsItsSetting() {
        XCTAssertEqual(makeLink().autoPauseSettings, .disabled)
        XCTAssertEqual(WatchAutoPauseSettings.disabled, WatchAutoPauseSettings(enabled: false, delaySeconds: 5))
    }

    func testTheReceivedSettingIsKeptAcrossLaunches() {
        let settings = WatchAutoPauseSettings(enabled: true, delaySeconds: 20)
        makeLink().session(
            .default,
            didReceiveApplicationContext: WatchProtocol.settingsContext(
                WatchSettings(autoPause: settings, measurementSystem: nil)
            )
        )

        XCTAssertEqual(makeLink().autoPauseSettings, settings)
    }

    /// Receives [units] and waits for the glance to change.
    private func receive(_ units: String, on link: PhoneLink, changed: XCTestExpectation) async {
        link.receive(applicationContext: WatchProtocol.settingsContext(
            WatchSettings(autoPause: .disabled, measurementSystem: units)
        ))
        await fulfillment(of: [changed], timeout: 5)
    }

    func testTheReceivedUnitsReachTheScreensAndTheWidgets() async {
        let toMiles = expectation(description: "miles saved")
        let toKilometers = expectation(description: "kilometres saved")
        nonisolated(unsafe) var changes = [toMiles, toKilometers]
        let glance = WorkoutGlanceStore(defaults: defaults, directory: directory.appendingPathComponent("glance")) { changes.removeFirst().fulfill() }
        let link = PhoneLink(outbox: outbox, defaults: defaults, glance: glance)
        XCTAssertNil(glance.load().usesMiles)

        await receive("imperial", on: link, changed: toMiles)
        XCTAssertEqual(glance.load().usesMiles, true)

        await receive("metric", on: link, changed: toKilometers)
        XCTAssertEqual(glance.load().usesMiles, false)
    }

    // A phone app released before the units were shared sends none.
    func testAContextWithoutUnitsKeepsThePreviousOnes() async {
        let changed = expectation(description: "miles saved")
        let glance = WorkoutGlanceStore(defaults: defaults, directory: directory.appendingPathComponent("glance")) { changed.fulfill() }
        let link = PhoneLink(outbox: outbox, defaults: defaults, glance: glance)
        await receive("imperial", on: link, changed: changed)

        let enabled = WatchAutoPauseSettings(enabled: true, delaySeconds: 5)
        link.receive(applicationContext: WatchProtocol.settingsContext(
            WatchSettings(autoPause: enabled, measurementSystem: nil)
        ))

        XCTAssertEqual(glance.load().usesMiles, true)
        XCTAssertEqual(link.autoPauseSettings, enabled)
    }

    func testAnUnreadableContextKeepsThePreviousSetting() {
        let link = makeLink()
        let settings = WatchAutoPauseSettings(enabled: true, delaySeconds: 10)
        link.receive(applicationContext: WatchProtocol.settingsContext(
            WatchSettings(autoPause: settings, measurementSystem: nil)
        ))

        var newer = WatchProtocol.settingsContext(WatchSettings(autoPause: .disabled, measurementSystem: nil))
        newer[WatchProtocol.keyVersion] = WatchProtocol.settingsVersion + 1
        link.receive(applicationContext: newer)
        link.receive(applicationContext: ["autoPauseEnabled": false])
        link.receive(applicationContext: [:])

        XCTAssertEqual(link.autoPauseSettings, settings)
    }

    func testTheReceivedSplitsAreKeptAcrossLaunchesUntilAReadableContextReplacesThem() {
        XCTAssertNil(makeLink().splitIntervals)
        let splits = #"{"run":{"unit":"time","distanceMeters":1000.0,"timeSeconds":600}}"#
        var settings = WatchSettings(autoPause: .disabled, measurementSystem: nil)
        settings.splitIntervals = splits
        makeLink().receive(applicationContext: WatchProtocol.settingsContext(settings))

        var newer = WatchProtocol.settingsContext(WatchSettings(autoPause: .disabled, measurementSystem: nil))
        newer[WatchProtocol.keyVersion] = WatchProtocol.settingsVersion + 1
        makeLink().receive(applicationContext: newer)
        XCTAssertEqual(makeLink().splitIntervals, splits)

        settings.splitIntervals = #"{"ride":{"unit":"distance","distanceMeters":10000.0,"timeSeconds":300}}"#
        makeLink().receive(applicationContext: WatchProtocol.settingsContext(settings))
        XCTAssertEqual(makeLink().splitIntervals, settings.splitIntervals)
    }

    func testTheStartScreenListsThePhonesFavoritesOnceReceivedAndAfterARelaunch() async throws {
        XCTAssertEqual(makeLink().favoriteActivityTypes, WatchActivityType.defaultFavorites)
        let link = makeLink()
        var settings = WatchSettings(autoPause: .disabled, measurementSystem: nil)
        settings.favoriteActivityTypes = #"["hike","mtb_ride","sailing","run"]"#

        link.receive(applicationContext: WatchProtocol.settingsContext(settings))

        // The favorites are published from a task hopped to the main actor.
        try await Task.sleep(for: .milliseconds(200))
        XCTAssertEqual(link.favoriteActivityTypes, [.hike, .mtbRide, .sailing, .run])
        XCTAssertEqual(makeLink().favoriteActivityTypes, [.hike, .mtbRide, .sailing, .run])
    }

    func testAContextWithoutFavoritesListsTheDefaults() async throws {
        var settings = WatchSettings(autoPause: .disabled, measurementSystem: nil)
        settings.favoriteActivityTypes = #"["surf","windsurf","rowing","sailing"]"#
        let link = makeLink()
        link.receive(applicationContext: WatchProtocol.settingsContext(settings))

        // A phone app released before it shared its favorites sends none.
        link.receive(applicationContext: WatchProtocol.settingsContext(
            WatchSettings(autoPause: .disabled, measurementSystem: nil)
        ))

        try await Task.sleep(for: .milliseconds(200))
        XCTAssertEqual(link.favoriteActivityTypes, WatchActivityType.defaultFavorites)
        XCTAssertEqual(makeLink().favoriteActivityTypes, WatchActivityType.defaultFavorites)
    }

    func testTheAccountIsTheOneSignedInOnThePhoneWhenItNamesBothParts() {
        let origin = "https://endurain.example.test"
        let profileId = "https://endurain.example.test#profile-1"
        let link = makeLink()
        func receive(_ account: [String: Any]) {
            link.receive(applicationContext: WatchProtocol.settingsContext(
                WatchSettings(autoPause: .disabled, measurementSystem: nil)
            ).merging(account) { $1 })
        }
        XCTAssertNil(link.account)

        receive(["connectionOrigin": origin, "connectionProfileId": profileId])
        XCTAssertEqual(link.account, WatchAccount(origin: origin, profileId: profileId))

        for partial: [String: Any] in [
            [:],
            ["connectionOrigin": origin],
            ["connectionProfileId": profileId],
            ["connectionOrigin": "", "connectionProfileId": profileId],
            ["connectionOrigin": origin, "connectionProfileId": ""],
            ["connectionOrigin": origin, "connectionProfileId": 1],
        ] {
            receive(["connectionOrigin": origin, "connectionProfileId": profileId])
            receive(partial)
            XCTAssertNil(link.account, "\(partial)")
        }
    }

    func testTheDefaultStorageDirectoriesAreNamedAsTheyAlwaysWere() {
        XCTAssertEqual(PhoneLink.defaultOutboxDirectory().lastPathComponent, "watch_outbox")
        XCTAssertEqual(
            WorkoutManager.defaultRecordingDirectory().lastPathComponent,
            "watch_recording"
        )
    }
}

/// test/fixtures/watch_handoff_payload_vectors.json: the Dart tests read the
/// expected payloads and the Wear OS tests build theirs, so the envelope the
/// watch writes cannot drift from what the phone reads.
final class WatchHandoffVectorsTests: XCTestCase {
    private func vectors() throws -> [String: Any] {
        return try sharedFixture("watch_handoff_payload_vectors.json")
    }

    private func date(_ value: Any?) throws -> Date {
        return try XCTUnwrap(WatchProtocol.date(fromTimestamp: try XCTUnwrap(value as? String)))
    }

    private func double(_ value: Any?) -> Double? {
        return (value as? NSNumber)?.doubleValue
    }

    func testBuildsTheSharedPayloads() throws {
        let payloads = try sharedCases(try vectors(), "payloads").filter { $0["platform"] as? String == "apple_watch" }
        XCTAssertFalse(payloads.isEmpty)
        for vector in payloads {
            let name = vector["name"] as? String ?? ""
            let input = try XCTUnwrap(vector["recording"] as? [String: Any])
            let autoPause = try XCTUnwrap(input["autoPause"] as? [String: Any])
            let startedAt = try date(input["startedAt"])
            let account = try (input["account"] as? [String: Any]).map { account in
                WatchAccount(
                    origin: try XCTUnwrap(account["connectionOrigin"] as? String),
                    profileId: try XCTUnwrap(account["connectionProfileId"] as? String)
                )
            }
            var recording = WatchRecording(
                sessionId: try XCTUnwrap(input["sessionId"] as? String),
                activityType: try XCTUnwrap(WatchActivityType(rawValue: input["activityType"] as? String ?? "")),
                startedAt: startedAt,
                autoPause: WatchAutoPauseSettings(
                    enabled: try XCTUnwrap(autoPause["enabled"] as? Bool),
                    delaySeconds: try XCTUnwrap(autoPause["delaySeconds"] as? Int)
                ),
                account: account
            )
            // Pauses, resumes and Lap presses happen in time order.
            var events: [(seconds: Double, apply: (inout WatchRecording) -> Void)] = []
            for pause in try XCTUnwrap(input["pauses"] as? [[String: Any]]) {
                let pausedAt = startedAt.addingTimeInterval(try XCTUnwrap(double(pause["pausedAtSeconds"])))
                events.append((pausedAt.timeIntervalSince(startedAt), { $0.pause(at: pausedAt) }))
                // A pause without a resume is still open when the recording ends.
                if let resumedAt = double(pause["resumedAtSeconds"]) {
                    let date = startedAt.addingTimeInterval(resumedAt)
                    events.append((resumedAt, { $0.resume(at: date) }))
                }
            }
            for lap in input["laps"] as? [[String: Any]] ?? [] {
                let atSeconds = try XCTUnwrap(double(lap["atSeconds"]))
                let distance = double(lap["distanceMeters"])
                let date = startedAt.addingTimeInterval(atSeconds)
                events.append((atSeconds, { _ = $0.lap(at: date, distanceMeters: distance) }))
            }
            for event in events.sorted(by: { $0.seconds < $1.seconds }) {
                event.apply(&recording)
            }
            let points = try XCTUnwrap(input["points"] as? [[String: Any]]).map { point in
                WatchRecordedPoint(
                    timestamp: try date(point["t"]),
                    latitude: try XCTUnwrap(double(point["lat"])),
                    longitude: try XCTUnwrap(double(point["lon"])),
                    segmentIndex: try XCTUnwrap(point["seg"] as? Int),
                    elevationMeters: double(point["ele"]),
                    horizontalAccuracyMeters: double(point["hAcc"]),
                    verticalAccuracyMeters: double(point["vAcc"]),
                    headingDegrees: double(point["head"]),
                    speedMetersPerSecond: double(point["spd"]),
                    speedAccuracyMetersPerSecond: double(point["spdAcc"]),
                    heartRateBpm: point["hr"] as? Int
                )
            }

            let heartRates = try (input["heartRate"] as? [[String: Any]] ?? []).map { reading in
                WatchHeartRateReading(
                    timestamp: try date(reading["t"]),
                    bpm: try XCTUnwrap(reading["bpm"] as? Int)
                )
            }
            let built = try WatchHandoffBuilder.data(
                recording: recording,
                points: points,
                heartRates: heartRates,
                distanceMeters: double(input["distanceMeters"]),
                endedAt: try date(input["endedAt"]),
                elapsedSeconds: try XCTUnwrap(double(input["elapsedSeconds"])),
                healthWorkoutId: input["healthWorkoutId"] as? String
            )

            let envelope = try XCTUnwrap(JSONSerialization.jsonObject(with: built) as? NSDictionary)
            let expected = try XCTUnwrap(vector["expected"] as? NSDictionary)
            XCTAssertEqual(envelope, expected, name)
        }
    }

    func testAcceptsTheSharedPayloadVersions() throws {
        let vectors = try vectors()
        XCTAssertEqual(WatchProtocol.payloadVersion, vectors["currentVersion"] as? Int)
        for vector in try sharedCases(vectors, "versions") {
            // JSON null stands for a payload without a version.
            let version = vector["version"] is NSNull ? nil : vector["version"]
            XCTAssertEqual(
                WatchProtocol.isSupported(version: version),
                vector["accepted"] as? Bool,
                vector["name"] as? String ?? ""
            )
        }
    }
}

/// test/fixtures/watch_interrupted_end_vectors.json: the Wear OS tests read the
/// same cases, so both watches date a recording cut short alike.
final class WatchInterruptedEndVectorsTests: XCTestCase {
    func testEndsAnInterruptedRecordingAsTheSharedVectors() throws {
        let vectors = try sharedFixture("watch_interrupted_end_vectors.json")
        let startedAt = try XCTUnwrap(
            WatchProtocol.date(fromTimestamp: try XCTUnwrap(vectors["startedAt"] as? String)))
        func at(_ seconds: Int) -> Date { startedAt.addingTimeInterval(TimeInterval(seconds)) }
        for vector in try sharedCases(vectors, "cases") {
            var recording = WatchRecording(sessionId: "s", activityType: .run, startedAt: startedAt)
            if let pausedAt = vector["pausedAtSeconds"] as? Int {
                recording.pause(at: at(pausedAt))
            }
            let points = try XCTUnwrap(vector["points"] as? [Int]).map {
                WatchRecordedPoint(timestamp: at($0), latitude: 0, longitude: 0, segmentIndex: 0)
            }
            let readings = try XCTUnwrap(vector["heartRate"] as? [Int]).map {
                WatchHeartRateReading(timestamp: at($0), bpm: 120)
            }

            XCTAssertEqual(
                WatchHandoffBuilder.endOfInterruptedRecording(recording, points: points, heartRates: readings),
                at(try XCTUnwrap(vector["expectedEndSeconds"] as? Int)),
                vector["name"] as? String ?? ""
            )
        }
    }
}
