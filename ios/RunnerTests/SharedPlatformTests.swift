import CoreLocation
import HealthKit
import XCTest

@testable import Runner

/// The helpers in `ios/Shared/Platform`, compiled into both the phone and the
/// watch app. The watch has its own tests of the HealthKit mapping.
@MainActor
final class SharedPlatformTests: XCTestCase {
    func testPhoneFallsBackToOtherForUnknownActivityTypes() {
        XCTAssertEqual(HealthKitHeartRateMonitor.workoutActivityType(for: "swim"), .other)
        XCTAssertEqual(HealthKitHeartRateMonitor.workoutActivityType(for: ""), .other)
    }

    func testPhoneAndWatchShareOneMapping() {
        for type in WatchActivityType.allCases {
            XCTAssertEqual(
                HealthKitHeartRateMonitor.workoutActivityType(for: type.rawValue),
                type.healthKitActivityType
            )
        }
    }

    func testFitnessConfigurationKeepsEachCallersDistanceFilter() {
        let manager = CLLocationManager()
        manager.applyFitnessConfiguration(distanceFilter: 3)
        XCTAssertEqual(manager.activityType, .fitness)
        XCTAssertEqual(manager.desiredAccuracy, kCLLocationAccuracyBest)
        XCTAssertEqual(manager.distanceFilter, 3)

        manager.applyFitnessConfiguration(distanceFilter: kCLDistanceFilterNone)
        XCTAssertEqual(manager.distanceFilter, kCLDistanceFilterNone)
    }

    func testNoPreciseLocationRequestWithoutAuthorization() throws {
        let manager = CLLocationManager()
        try XCTSkipIf(
            manager.authorizationStatus == .authorizedWhenInUse
                || manager.authorizationStatus == .authorizedAlways,
            "Needs a simulator that has not granted location access."
        )
        XCTAssertFalse(manager.requestPreciseLocationIfNeeded(purposeKey: "Unused"))
    }

    func testEveryPurposeKeyIsDeclaredInThePhoneInfoPlist() throws {
        let dictionary = try XCTUnwrap(
            Bundle.main.object(forInfoDictionaryKey: "NSLocationTemporaryUsageDescriptionDictionary")
                as? [String: String]
        )
        XCTAssertNotNil(dictionary[CoreLocationActivityRecorder.fullAccuracyPurposeKey])
    }

    /// Flutter adds a developer text for the local network to a debug build
    /// that has none, so each text is compared with the English translation.
    func testEveryPermissionPromptIsTranslatedIntoEveryLanguageOfTheApp() throws {
        let info = try XCTUnwrap(Bundle.main.infoDictionary)
        let keys = info.keys.filter { $0.hasPrefix("NS") && $0.hasSuffix("UsageDescription") }
        XCTAssertTrue(keys.contains("NSLocalNetworkUsageDescription"))
        let languages = Bundle.main.localizations.filter { $0 != "en" && $0 != "Base" }
        XCTAssertGreaterThanOrEqual(languages.count, 29)

        for key in keys {
            let english = try promptText(key, language: "en")
            XCTAssertEqual(info[key] as? String, english, key)
            for language in languages {
                let text = try promptText(key, language: language)
                XCTAssertNotNil(text, "\(language): \(key)")
                XCTAssertNotEqual(text, english, "\(language): \(key)")
            }
        }
    }

    /// The text of [key] in the app's Info.plist translations, if it has one.
    private func promptText(_ key: String, language: String) throws -> String? {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
        let bundle = try XCTUnwrap(Bundle(path: path), language)
        let text = bundle.localizedString(forKey: key, value: nil, table: "InfoPlist")
        return text == key ? nil : text
    }

    private func makeAtomicWriteDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        return directory
    }

    func testWriteFileAtomicallyReplacesTheFileAndLeavesNoTemporaryFile() throws {
        let directory = try makeAtomicWriteDirectory()
        let file = directory.appendingPathComponent("state.json")

        try writeFileAtomically(Data("old and longer content".utf8), to: file)
        try writeFileAtomically(Data("new".utf8), to: file)

        XCTAssertEqual(try Data(contentsOf: file), Data("new".utf8))
        XCTAssertEqual(
            try FileManager.default.contentsOfDirectory(atPath: directory.path),
            ["state.json"]
        )
    }

    func testFailedAtomicWriteRemovesTheTemporaryFile() throws {
        let directory = try makeAtomicWriteDirectory()
        // A non-empty directory at the target makes the final rename fail.
        let blocked = directory.appendingPathComponent("blocked.json")
        try FileManager.default.createDirectory(at: blocked, withIntermediateDirectories: true)
        try Data("x".utf8).write(to: blocked.appendingPathComponent("child"))

        XCTAssertThrowsError(try writeFileAtomically(Data("new".utf8), to: blocked))

        XCTAssertEqual(
            try FileManager.default.contentsOfDirectory(atPath: directory.path),
            ["blocked.json"]
        )
    }

    private struct DiskFull: Error {}

    func testAppendLogDataEndsACutLineBeforeAppending() throws {
        let file = try makeAtomicWriteDirectory().appendingPathComponent("log.jsonl")
        try Data("{\"a\":0}\n{\"cut".utf8).write(to: file)

        try appendLogData(Data("{\"a\":1}\n".utf8), to: file)

        XCTAssertEqual(try String(contentsOf: file, encoding: .utf8), "{\"a\":0}\n{\"cut\n{\"a\":1}\n")
    }

    func testFailedAppendLeavesTheFileUnchangedAndARetryWritesEachLineOnce() throws {
        let file = try makeAtomicWriteDirectory().appendingPathComponent("log.jsonl")
        try Data("{\"a\":0}\n".utf8).write(to: file)
        let payload = Data("{\"a\":1}\n{\"a\":2}\n".utf8)

        XCTAssertThrowsError(
            try appendLogData(payload, to: file) { handle, bytes in
                try handle.write(contentsOf: bytes.prefix(bytes.count / 2))
                throw DiskFull()
            }
        ) { XCTAssertTrue($0 is DiskFull) }
        XCTAssertEqual(try String(contentsOf: file, encoding: .utf8), "{\"a\":0}\n")

        try appendLogData(payload, to: file)

        XCTAssertEqual(
            try String(contentsOf: file, encoding: .utf8),
            "{\"a\":0}\n{\"a\":1}\n{\"a\":2}\n"
        )
    }

    func testFailedAppendKeepsTheNewlineThatEndedACutLine() throws {
        let file = try makeAtomicWriteDirectory().appendingPathComponent("log.jsonl")
        try Data("{\"cut".utf8).write(to: file)

        XCTAssertThrowsError(
            try appendLogData(Data("{\"a\":1}\n".utf8), to: file) { handle, bytes in
                try handle.write(contentsOf: bytes.prefix(3))
                throw DiskFull()
            }
        )

        XCTAssertEqual(try String(contentsOf: file, encoding: .utf8), "{\"cut\n")
    }
}
