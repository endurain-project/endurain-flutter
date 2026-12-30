// Flutter's Objective-C headers carry no concurrency annotations; the method
// handler runs on the platform (main) thread.
@preconcurrency import Flutter
import Foundation
import HealthKit

/// Reads for Dart what the `health` plugin cannot give for the import of daily
/// health data. Mirrors `health_daily_data_channel.dart`; both are tested
/// against `test/fixtures/health_daily_data.json`.
///
/// - `stepTotals` replies `{yyyy-mm-dd: steps}` for the local days asked for,
///   in one query.
/// - `heartRates` replies, for each night asked for, `{average, lowest,
///   highest}` or null. The plugin reduces a condensed series of readings to
///   one value, and has no statistics by source.
/// - `earliestSampleStart` replies when the oldest data of the kinds asked for
///   starts, or null.
/// - `readableHistoryStarts` replies, by kind, the epoch milliseconds before
///   which the user lets Endurain read none of its data, without the kinds
///   nothing limits.
///
/// It reads under the permissions of `HealthAccessTypes.dailyRead`.
@MainActor
final class HealthDailyDataChannel {
    static let channelName = "endurain/health_daily_data"
    static let stepTotalsMethod = "stepTotals"
    static let heartRatesMethod = "heartRates"
    static let earliestSampleStartMethod = "earliestSampleStart"
    static let readableHistoryStartsMethod = "readableHistoryStarts"
    static let startDayKey = "startDay"
    static let endDayKey = "endDay"
    static let nightsKey = "nights"
    static let sourcesKey = "sources"
    static let startMsKey = "startMs"
    static let endMsKey = "endMs"
    static let averageKey = "average"
    static let lowestKey = "lowest"
    static let highestKey = "highest"
    static let kindsKey = "kinds"

    /// The sample that makes a day of each kind, by the names Dart uses.
    static let sampleTypes: [String: HKSampleType] = [
        "steps": HKQuantityType(.stepCount),
        "sleep": HKCategoryType(.sleepAnalysis),
        "weight": HKQuantityType(.bodyMass),
        "water": HKQuantityType(.dietaryWater),
    ]

    private let store: HealthDailyDataStore
    private var channel: FlutterMethodChannel?

    init(store: HealthDailyDataStore) {
        self.store = store
    }

    convenience init(healthStore: HKHealthStore = HKHealthStore()) {
        self.init(store: HealthKitDailyDataStore(healthStore: healthStore))
    }

    func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(
            name: Self.channelName,
            binaryMessenger: messenger
        )
        channel.setMethodCallHandler { [weak self] call, result in
            // Flutter calls method handlers on the platform thread.
            MainActor.assumeIsolated {
                self?.handle(call, result: result)
            }
        }
        self.channel = channel
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any]
        let store = store
        switch call.method {
        case Self.stepTotalsMethod:
            guard let start = (arguments?[Self.startDayKey] as? String).flatMap({ HealthDay.start(of: $0) }),
                  let end = (arguments?[Self.endDayKey] as? String).flatMap({ HealthDay.start(of: $0) }),
                  start <= end
            else { return result(Self.invalidArgument) }
            reply(result) {
                let totals = try await store.stepTotals(from: start, through: end)
                return Dictionary(
                    totals.map { (HealthDay.string(from: $0.key), $0.value) },
                    uniquingKeysWith: +
                )
            }
        case Self.heartRatesMethod:
            guard let raw = arguments?[Self.nightsKey] as? [[String: Any]] else {
                return result(Self.invalidArgument)
            }
            let nights = raw.compactMap(Self.night)
            guard nights.count == raw.count else { return result(Self.invalidArgument) }
            reply(result) {
                try await store.heartRates(of: nights).map { heartRate -> Any in
                    guard let heartRate else { return NSNull() }
                    return [
                        Self.averageKey: heartRate.average,
                        Self.lowestKey: heartRate.lowest,
                        Self.highestKey: heartRate.highest,
                    ]
                }
            }
        case Self.earliestSampleStartMethod:
            guard let kinds = arguments?[Self.kindsKey] as? [String] else {
                return result(Self.invalidArgument)
            }
            let types = kinds.compactMap { Self.sampleTypes[$0] }
            reply(result) {
                var earliest: Date?
                for type in types {
                    guard let start = try await store.earliestSampleStart(of: type) else { continue }
                    earliest = min(earliest ?? start, start)
                }
                return earliest.map(Self.milliseconds) ?? NSNull()
            }
        case Self.readableHistoryStartsMethod:
            reply(result) {
                let starts = try await store.readableHistoryStarts()
                return Self.sampleTypes.compactMapValues { starts[$0].map(Self.milliseconds) }
            }
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    /// Replies what `read` returns, or the code of its failure.
    private func reply(
        _ result: @escaping FlutterResult,
        read: @escaping @MainActor () async throws -> Any
    ) {
        Task {
            do {
                result(try await read())
            } catch {
                result(FlutterError(
                    code: HealthKitErrorCode.code(for: error),
                    message: error.localizedDescription,
                    details: nil
                ))
            }
        }
    }

    private static func night(_ raw: [String: Any]) -> HealthNight? {
        guard let start = (raw[startMsKey] as? NSNumber)?.doubleValue,
              let end = (raw[endMsKey] as? NSNumber)?.doubleValue,
              let sources = raw[sourcesKey] as? [String],
              start < end, !sources.isEmpty
        else { return nil }
        return HealthNight(
            sources: Set(sources),
            start: Date(timeIntervalSince1970: start / 1000),
            end: Date(timeIntervalSince1970: end / 1000)
        )
    }

    /// `date` as Dart reads it: an integer, since the codec turns a `Double`
    /// into a Dart `double`, which is no `int`.
    private static func milliseconds(_ date: Date) -> Int64 {
        Int64((date.timeIntervalSince1970 * 1000).rounded())
    }

    private static var invalidArgument: FlutterError {
        FlutterError(code: "INVALID_ARGUMENT", message: "Malformed arguments", details: nil)
    }
}
