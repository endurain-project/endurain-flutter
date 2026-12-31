@preconcurrency import Flutter
import HealthKit
import XCTest

@testable import Runner

/// The channel that reads daily health data, over a fake store: its contract
/// (test/fixtures/health_daily_data.json, which Dart and Kotlin also test),
/// its arguments and its replies.
@MainActor
final class HealthDailyDataChannelTests: XCTestCase {
  private let store = FakeDailyDataStore()

  private func call(_ method: String, _ arguments: [String: Any]) async -> Any? {
    let channel = HealthDailyDataChannel(store: store)
    return await withCheckedContinuation { continuation in
      channel.handle(FlutterMethodCall(methodName: method, arguments: arguments)) { reply in
        nonisolated(unsafe) let reply = reply
        continuation.resume(returning: reply)
      }
    }
  }

  /// Dart reads an `int`, which Flutter's codec makes only of an integer. A
  /// cast to `Int64` would not tell: it takes a `Double` of a whole number too.
  private func assertMilliseconds(
    _ reply: Any?, _ expected: Int64, file: StaticString = #filePath, line: UInt = #line
  ) {
    let encoded = FlutterStandardMessageCodec.sharedInstance().encode(reply)
    let sent = FlutterStandardMessageCodec.sharedInstance().encode(NSNumber(value: expected))
    XCTAssertEqual(encoded, sent, "\(String(describing: reply))", file: file, line: line)
  }

  func testTheContractMatchesTheSharedFixture() throws {
    let url = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("test/fixtures/health_daily_data.json")
    let fixture = try XCTUnwrap(
      JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
    let methods = try XCTUnwrap(fixture["methods"] as? [String: String])
    let keys = try XCTUnwrap(fixture["keys"] as? [String: String])

    XCTAssertEqual(fixture["channel"] as? String, HealthDailyDataChannel.channelName)
    XCTAssertEqual(
      Set(methods.values),
      [
        HealthDailyDataChannel.stepTotalsMethod,
        HealthDailyDataChannel.heartRatesMethod,
        HealthDailyDataChannel.earliestSampleStartMethod,
        HealthDailyDataChannel.readableHistoryStartsMethod,
      ])
    XCTAssertEqual(
      Set(keys.values),
      [
        HealthDailyDataChannel.startDayKey, HealthDailyDataChannel.endDayKey,
        HealthDailyDataChannel.nightsKey, HealthDailyDataChannel.sourcesKey,
        HealthDailyDataChannel.startMsKey, HealthDailyDataChannel.endMsKey,
        HealthDailyDataChannel.averageKey, HealthDailyDataChannel.lowestKey,
        HealthDailyDataChannel.highestKey, HealthDailyDataChannel.kindsKey,
      ])
    XCTAssertEqual(
      Set(try XCTUnwrap(fixture["kinds"] as? [String])),
      Set(HealthDailyDataChannel.sampleTypes.keys))
  }

  func testTheStepsOfEachDayAreNamedByTheDay() async throws {
    let day = try XCTUnwrap(HealthDay.start(of: "2026-03-29"))
    store.steps = [day: 8431]

    let reply = await call("stepTotals", ["startDay": "2026-03-28", "endDay": "2026-03-29"])

    XCTAssertEqual(reply as? [String: Int], ["2026-03-29": 8431])
    XCTAssertEqual(store.stepsAsked?.start, HealthDay.start(of: "2026-03-28"))
    XCTAssertEqual(store.stepsAsked?.end, day)
  }

  func testTheHeartRateOfEachNightComesInOrder() async throws {
    store.heartRates["com.example.ring"] = HealthNightHeartRate(average: 52.4, lowest: 44, highest: 71)

    let reply = await call(
      "heartRates",
      [
        "nights": [
          ["sources": ["com.example.watch"], "startMs": 0, "endMs": 1000],
          ["sources": ["com.example.ring"], "startMs": 0, "endMs": 1000],
        ]
      ])

    let nights = try XCTUnwrap(reply as? [Any])
    XCTAssertTrue(nights[0] is NSNull)
    XCTAssertEqual(
      nights[1] as? [String: Double], ["average": 52.4, "lowest": 44, "highest": 71])
  }

  func testTheEarliestStartIsThatOfTheKindsAskedFor() async {
    store.earliest = [
      HKQuantityType(.stepCount): Date(timeIntervalSince1970: 5),
      HKQuantityType(.bodyMass): Date(timeIntervalSince1970: 3),
    ]

    let steps = await call("earliestSampleStart", ["kinds": ["steps", "sleep"]])
    let both = await call("earliestSampleStart", ["kinds": ["steps", "weight"]])
    let none = await call("earliestSampleStart", ["kinds": ["water"]])

    assertMilliseconds(steps, 5000)
    assertMilliseconds(both, 3000)
    XCTAssertTrue(none is NSNull)
  }

  func testTheReadableHistoryOfEachKindStartsAtItsOwnLimit() async throws {
    let unlimited = await call("readableHistoryStarts", [:])
    store.historyStarts = [
      HKQuantityType(.stepCount): Date(timeIntervalSince1970: 1),
      HKCategoryType(.sleepAnalysis): Date(timeIntervalSince1970: 2),
      // What is read along with a kind limits none.
      HKQuantityType(.restingHeartRate): Date(timeIntervalSince1970: 3),
    ]
    let limited = await call("readableHistoryStarts", [:])

    XCTAssertEqual((unlimited as? [String: Any])?.count, 0)
    let starts = try XCTUnwrap(limited as? [String: Any])
    XCTAssertEqual(Set(starts.keys), ["steps", "sleep"])
    assertMilliseconds(starts["steps"], 1000)
    assertMilliseconds(starts["sleep"], 2000)
  }

  func testMalformedArgumentsAreRefused() async {
    let calls: [(String, [String: Any])] = [
      ("stepTotals", ["startDay": "2026-02-31", "endDay": "2026-03-01"]),
      ("stepTotals", ["startDay": "2026-03-02", "endDay": "2026-03-01"]),
      ("heartRates", [:]),
      ("heartRates", ["nights": [["sources": [String](), "startMs": 0, "endMs": 1]]]),
      ("earliestSampleStart", [:]),
    ]
    for (method, arguments) in calls {
      let reply = await call(method, arguments)
      XCTAssertEqual((reply as? FlutterError)?.code, "INVALID_ARGUMENT", method)
    }
  }

  func testALockedPhoneIsReportedAsSuch() async {
    store.failure = HKError(.errorDatabaseInaccessible)

    let reply = await call("stepTotals", ["startDay": "2026-03-28", "endDay": "2026-03-29"])

    XCTAssertEqual((reply as? FlutterError)?.code, "DEVICE_LOCKED")
  }

  func testADayStartsWhereTheClocksPutIt() throws {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Lisbon"))

    let start = try XCTUnwrap(HealthDay.start(of: "2026-03-29", in: calendar))
    let next = try XCTUnwrap(HealthDay.start(of: "2026-03-30", in: calendar))

    XCTAssertEqual(next.timeIntervalSince(start), 23 * 3600)
    XCTAssertEqual(HealthDay.string(from: next, in: calendar), "2026-03-30")
    XCTAssertNil(HealthDay.start(of: "2026-3-29", in: calendar))
    XCTAssertNil(HealthDay.start(of: "today", in: calendar))
  }
}

private final class FakeDailyDataStore: HealthDailyDataStore, @unchecked Sendable {
  var steps: [Date: Int] = [:]
  var stepsAsked: (start: Date, end: Date)?
  var heartRates: [String: HealthNightHeartRate] = [:]
  var earliest: [HKSampleType: Date] = [:]
  var historyStarts: [HKObjectType: Date] = [:]
  var failure: Error?

  func stepTotals(from start: Date, through end: Date) async throws -> [Date: Int] {
    if let failure { throw failure }
    stepsAsked = (start, end)
    return steps
  }

  func heartRates(of nights: [HealthNight]) async throws -> [HealthNightHeartRate?] {
    nights.map { $0.sources.first.flatMap { heartRates[$0] } }
  }

  func earliestSampleStart(of type: HKSampleType) async throws -> Date? { earliest[type] }

  func readableHistoryStarts() async throws -> [HKObjectType: Date] { historyStarts }
}
