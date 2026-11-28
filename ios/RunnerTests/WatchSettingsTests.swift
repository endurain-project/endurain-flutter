import Flutter
import Foundation
import XCTest

@testable import Runner

/// The phone's auto-pause setting on its way to the Apple Watch: the
/// `publishSettings` channel method, the bridge's pending copy and the
/// application context it becomes.
@MainActor
final class WatchSettingsTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!
    private var bridge: WatchConnectivityBridge!
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        suiteName = "watch-settings-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        bridge = WatchConnectivityBridge(
            inbox: HandoffFileStore(directory: directory),
            defaults: defaults
        )
    }

    override func tearDownWithError() throws {
        defaults.removePersistentDomain(forName: suiteName)
        try? FileManager.default.removeItem(at: directory)
    }

    private func publish(_ arguments: Any?) -> Any? {
        let replied = expectation(description: "reply")
        var reply: Any?
        WatchTransportChannel(bridge: bridge).handle(
            FlutterMethodCall(methodName: "publishSettings", arguments: arguments)
        ) { value in
            reply = value
            replied.fulfill()
        }
        wait(for: [replied], timeout: 2)
        return reply
    }

    // MARK: - Channel

    func testPublishSettingsQueuesTheSettingForTheWatch() {
        let reply = publish([
            "version": WatchProtocol.payloadVersion,
            "autoPauseEnabled": true,
            "autoPauseDelaySeconds": 20,
        ])

        XCTAssertNil(reply)
        XCTAssertEqual(
            bridge.pendingSettings(),
            WatchAutoPauseSettings(enabled: true, delaySeconds: 20)
        )
    }

    func testPublishSettingsRejectsMissingOrMalformedArguments() {
        let valid: [String: Any] = [
            "version": WatchProtocol.payloadVersion,
            "autoPauseEnabled": false,
            "autoPauseDelaySeconds": 5,
        ]
        for key in ["autoPauseEnabled", "autoPauseDelaySeconds"] {
            var missing = valid
            missing.removeValue(forKey: key)
            XCTAssertEqual((publish(missing) as? FlutterError)?.code, "invalid_arguments", key)
        }
        var malformed = valid
        malformed["autoPauseDelaySeconds"] = "5"
        XCTAssertEqual((publish(malformed) as? FlutterError)?.code, "invalid_arguments")
        malformed = valid
        malformed["autoPauseEnabled"] = "yes"
        XCTAssertEqual((publish(malformed) as? FlutterError)?.code, "invalid_arguments")
        malformed = valid
        malformed["autoPauseDelaySeconds"] = 0
        XCTAssertEqual((publish(malformed) as? FlutterError)?.code, "invalid_arguments")
        XCTAssertNil(bridge.pendingSettings())
    }

    func testPublishSettingsRequiresTheCurrentVersion() {
        let reply = publish([
            "version": WatchProtocol.payloadVersion + 1,
            "autoPauseEnabled": true,
            "autoPauseDelaySeconds": 5,
        ])

        XCTAssertEqual((reply as? FlutterError)?.code, "unsupported_version")
        XCTAssertNil(bridge.pendingSettings())
    }

    // MARK: - Bridge

    func testTheLatestSettingStaysQueuedUntilHandedToTheWatch() {
        bridge.publishSettings(WatchAutoPauseSettings(enabled: true, delaySeconds: 10))
        bridge.publishSettings(WatchAutoPauseSettings(enabled: false, delaySeconds: 30))
        var sent: [[String: Any]] = []

        bridge.transferPendingSettings { context in
            sent.append(context)
        }

        XCTAssertEqual(sent.count, 1, "only the latest value is sent")
        XCTAssertEqual(
            WatchProtocol.autoPauseSettings(in: sent[0]),
            WatchAutoPauseSettings(enabled: false, delaySeconds: 30)
        )
        XCTAssertNil(bridge.pendingSettings())
    }

    func testASettingTheWatchDidNotTakeStaysQueued() {
        struct Refused: Error {}
        let settings = WatchAutoPauseSettings(enabled: true, delaySeconds: 15)
        bridge.publishSettings(settings)

        bridge.transferPendingSettings { _ in throw Refused() }

        XCTAssertEqual(bridge.pendingSettings(), settings)
    }

    func testNothingIsSentWithoutAQueuedSetting() {
        var calls = 0
        bridge.transferPendingSettings { _ in calls += 1 }
        XCTAssertEqual(calls, 0)
    }

    // MARK: - Protocol

    func testTheSettingsContextRoundTrips() {
        let settings = WatchAutoPauseSettings(enabled: true, delaySeconds: 45)
        let context = WatchProtocol.settingsContext(settings)

        XCTAssertEqual(context["version"] as? Int, WatchProtocol.payloadVersion)
        XCTAssertEqual(context["autoPauseEnabled"] as? Bool, true)
        XCTAssertEqual(context["autoPauseDelaySeconds"] as? Int, 45)
        XCTAssertEqual(WatchProtocol.autoPauseSettings(in: context), settings)
    }

    func testASettingsContextFromANewerPhoneAppIsNotRead() {
        var context = WatchProtocol.settingsContext(
            WatchAutoPauseSettings(enabled: true, delaySeconds: 5)
        )
        context["version"] = WatchProtocol.payloadVersion + 1
        XCTAssertNil(WatchProtocol.autoPauseSettings(in: context))
        XCTAssertNil(WatchProtocol.autoPauseSettings(in: [:]))
    }
}
