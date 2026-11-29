import XCTest

@testable import EndurainWatch

/// The watch's outbox policy: what is resent, when, and that nothing is lost.
/// The store's own behaviour is covered by `HandoffFileStoreTests` in
/// RunnerTests; these pin the schedule the watch app configures it with.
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
        return PhoneLink(outbox: outbox, defaults: defaults, glance: WorkoutGlanceStore(defaults: defaults) {})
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

    func testAnUnconfirmedWorkoutIsNeverDropped() throws {
        try outbox.save(Data("w".utf8), sessionId: "s")
        for _ in 0..<30 {
            outbox.markDelivered("s")
        }
        XCTAssertEqual(outbox.data(for: "s"), Data("w".utf8))
    }

    func testEnqueueKeepsTheWorkoutAndCountsItAsWaiting() async throws {
        let link = makeLink()
        try link.enqueue(Data("w".utf8), sessionId: "queued")

        XCTAssertEqual(outbox.data(for: "queued"), Data("w".utf8))
        // The count is published from a task hopped to the main actor.
        try await Task.sleep(for: .milliseconds(200))
        XCTAssertEqual(link.waitingCount, 1)
    }

    func testEnqueueRejectsAnUnusableSessionId() {
        let link = makeLink()
        XCTAssertThrowsError(try link.enqueue(Data("w".utf8), sessionId: ""))
        XCTAssertEqual(link.waitingCount, 0)
    }

    func testAnAcknowledgementDropsTheWorkout() throws {
        let link = makeLink()
        try outbox.save(Data("w".utf8), sessionId: "done")

        link.session(
            .default,
            didReceiveUserInfo: WatchProtocol.acknowledgement(sessionId: "done")
        )

        XCTAssertNil(outbox.data(for: "done"))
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
            didReceiveApplicationContext: WatchProtocol.settingsContext(settings)
        )

        XCTAssertEqual(makeLink().autoPauseSettings, settings)
    }

    func testAnUnreadableContextKeepsThePreviousSetting() {
        let link = makeLink()
        let settings = WatchAutoPauseSettings(enabled: true, delaySeconds: 10)
        link.receive(applicationContext: WatchProtocol.settingsContext(settings))

        var newer = WatchProtocol.settingsContext(.disabled)
        newer[WatchProtocol.keyVersion] = WatchProtocol.payloadVersion + 1
        link.receive(applicationContext: newer)
        link.receive(applicationContext: ["autoPauseEnabled": false])
        link.receive(applicationContext: [:])

        XCTAssertEqual(link.autoPauseSettings, settings)
    }

    func testTheDefaultStorageDirectoriesAreNamedAsTheyAlwaysWere() {
        XCTAssertEqual(PhoneLink.defaultOutboxDirectory().lastPathComponent, "watch_outbox")
        XCTAssertEqual(
            WorkoutManager.defaultRecordingDirectory().lastPathComponent,
            "watch_recording"
        )
    }
}
