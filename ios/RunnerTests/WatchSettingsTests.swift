import Flutter
import Foundation
import XCTest

@testable import Runner

/// The phone's auto-pause setting and units on their way to the Apple Watch: the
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
            "measurementSystem": "imperial",
        ])

        XCTAssertNil(reply)
        XCTAssertEqual(
            bridge.pendingSettings(),
            WatchSettings(
                autoPause: WatchAutoPauseSettings(enabled: true, delaySeconds: 20),
                measurementSystem: "imperial"
            )
        )
    }

    func testPublishSettingsPassesTheFavoriteActivityTypesOnUnread() {
        let favorites = #"["surf","swim","run"]"#
        _ = publish([
            "version": WatchProtocol.payloadVersion,
            "autoPauseEnabled": false,
            "autoPauseDelaySeconds": 5,
            "favoriteActivityTypes": favorites,
        ])

        XCTAssertEqual(bridge.pendingSettings()?.favoriteActivityTypes, favorites)
    }

    func testPublishSettingsDropsUnitsItDoesNotKnow() {
        for units: Any in ["nautical", 1] {
            _ = publish([
                "version": WatchProtocol.payloadVersion,
                "autoPauseEnabled": true,
                "autoPauseDelaySeconds": 20,
                "measurementSystem": units,
            ])

            XCTAssertNil(bridge.pendingSettings()?.measurementSystem)
            XCTAssertEqual(bridge.pendingSettings()?.autoPause, WatchAutoPauseSettings(enabled: true, delaySeconds: 20))
        }
    }

    func testPublishSettingsPassesTheSignedInAccountOnUntilItSignsOut() {
        let signedOut: [String: Any] = [
            "version": WatchProtocol.payloadVersion,
            "autoPauseEnabled": false,
            "autoPauseDelaySeconds": 5,
        ]
        var signedIn = signedOut
        signedIn["connectionOrigin"] = "https://endurain.example.test"
        signedIn["connectionProfileId"] = "https://endurain.example.test#profile-1"
        var sent: [[String: Any]] = []

        _ = publish(signedIn)
        bridge.transferPendingSettings { sent.append($0) }
        _ = publish(signedOut)
        bridge.transferPendingSettings { sent.append($0) }

        XCTAssertEqual(sent.count, 2)
        XCTAssertEqual(sent[0]["connectionOrigin"] as? String, "https://endurain.example.test")
        XCTAssertEqual(sent[0]["connectionProfileId"] as? String, "https://endurain.example.test#profile-1")
        XCTAssertNil(sent[1]["connectionOrigin"])
        XCTAssertNil(sent[1]["connectionProfileId"])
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
        bridge.publishSettings(WatchSettings(
            autoPause: WatchAutoPauseSettings(enabled: true, delaySeconds: 10),
            measurementSystem: "metric"
        ))
        bridge.publishSettings(WatchSettings(
            autoPause: WatchAutoPauseSettings(enabled: false, delaySeconds: 30),
            measurementSystem: "imperial"
        ))
        var sent: [[String: Any]] = []

        bridge.transferPendingSettings { context in
            sent.append(context)
        }

        XCTAssertEqual(sent.count, 1, "only the latest value is sent")
        XCTAssertEqual(
            WatchProtocol.settings(in: sent[0]),
            WatchSettings(
                autoPause: WatchAutoPauseSettings(enabled: false, delaySeconds: 30),
                measurementSystem: "imperial"
            )
        )
        XCTAssertNil(bridge.pendingSettings())
    }

    func testASettingTheWatchDidNotTakeStaysQueued() {
        struct Refused: Error {}
        let settings = WatchSettings(
            autoPause: WatchAutoPauseSettings(enabled: true, delaySeconds: 15),
            measurementSystem: nil
        )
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
        let settings = WatchSettings(
            autoPause: WatchAutoPauseSettings(enabled: true, delaySeconds: 45),
            measurementSystem: "metric"
        )
        let context = WatchProtocol.settingsContext(settings)

        XCTAssertEqual(context["version"] as? Int, WatchProtocol.settingsVersion)
        XCTAssertEqual(context["autoPauseEnabled"] as? Bool, true)
        XCTAssertEqual(context["autoPauseDelaySeconds"] as? Int, 45)
        XCTAssertEqual(context["measurementSystem"] as? String, "metric")
        XCTAssertEqual(WatchProtocol.settings(in: context), settings)
    }

    // A phone app released before the units were shared sends none.
    func testASettingsContextWithoutUnitsLeavesThemOut() {
        let settings = WatchSettings(
            autoPause: WatchAutoPauseSettings(enabled: true, delaySeconds: 45),
            measurementSystem: nil
        )
        let context = WatchProtocol.settingsContext(settings)

        XCTAssertNil(context["measurementSystem"])
        XCTAssertEqual(WatchProtocol.settings(in: context), settings)
    }

    func testTheSettingsContextCarriesTheSplits() {
        let splits = #"{"run":{"unit":"time","distanceMeters":1000.0,"timeSeconds":600}}"#
        let settings = WatchSettings(autoPause: .disabled, measurementSystem: "metric", splitIntervals: splits)
        let context = WatchProtocol.settingsContext(settings)

        XCTAssertEqual(context["splitIntervals"] as? String, splits)
        XCTAssertEqual(WatchProtocol.settings(in: context), settings)
    }

    func testTheSettingsContextCarriesTheFavoriteActivityTypes() {
        let favorites = #"["hike","mtb_ride","sailing","run"]"#
        let settings = WatchSettings(autoPause: .disabled, measurementSystem: nil, favoriteActivityTypes: favorites)
        let context = WatchProtocol.settingsContext(settings)

        XCTAssertEqual(context["favoriteActivityTypes"] as? String, favorites)
        XCTAssertEqual(WatchProtocol.settings(in: context), settings)
        XCTAssertNil(WatchProtocol.settingsContext(WatchSettings(autoPause: .disabled, measurementSystem: nil))["favoriteActivityTypes"])
    }

    func testASettingsContextFromANewerPhoneAppIsNotRead() {
        var context = WatchProtocol.settingsContext(WatchSettings(autoPause: .disabled, measurementSystem: "metric"))
        context["version"] = WatchProtocol.settingsVersion + 1
        XCTAssertNil(WatchProtocol.settings(in: context))
        XCTAssertNil(WatchProtocol.settings(in: [:]))
    }

    func testTheSettingsContextKeepsItsOwnVersionSoAnOlderWatchReadsIt() {
        // A phone with newer handoffs still writes settings an older watch reads.
        XCTAssertLessThan(WatchProtocol.settingsVersion, WatchProtocol.payloadVersion)
        var context = WatchProtocol.settingsContext(WatchSettings(autoPause: .disabled, measurementSystem: nil))
        XCTAssertNotNil(WatchProtocol.settings(in: context))
        context[WatchProtocol.keyVersion] = WatchProtocol.payloadVersion
        XCTAssertNil(WatchProtocol.settings(in: context))
    }
}
