// Flutter's Objective-C headers carry no concurrency annotations; the method
// handler runs on the platform (main) thread.
@preconcurrency import Flutter
import CoreLocation
import Foundation
import HealthKit

/// A recording the phone saves to Health, as Dart sends it. Mirrors
/// `HealthWorkoutSaveChannelContract` in
/// `lib/features/health/services/health_package_workout_save_adapter.dart`,
/// pinned by `test/fixtures/health_workout_save.json`.
struct HealthWorkoutSavePayload: Equatable {
    static let payloadVersion = 1

    let id: String
    let activityType: String
    let start: Date
    let end: Date
    let distanceMeters: Double?
    /// Flat `[startMs, endMs, ...]`.
    let pauses: [Int64]
    /// Flat `[timeMs, latitude, longitude, elevation, ...]`, NaN for a
    /// missing elevation.
    let route: [Double]
    /// Flat `[timeMs, bpm, ...]`.
    let heartRate: [Double]

    /// The workout to save. An activity HealthKit has no type for is saved
    /// as `.other`.
    func content() -> HealthWorkoutContent {
        let activity = WatchActivityType.healthKitActivityType(forApiValue: activityType) ?? .other
        return HealthWorkoutContent(
            syncIdentifier: id,
            configuration: .outdoor(activity),
            start: start,
            end: end,
            events: HealthWorkoutWriter.events(pauses: pauseIntervals()),
            samples: distanceSamples(activity) + heartRateSamples(),
            route: locations()
        )
    }

    private func pauseIntervals() -> [DateInterval] {
        return stride(from: 0, to: pauses.count - 1, by: 2).compactMap { i in
            let start = Self.date(ms: Double(pauses[i]))
            let end = Self.date(ms: Double(pauses[i + 1]))
            return end > start ? DateInterval(start: start, end: end) : nil
        }
    }

    private func distanceSamples(_ activity: HKWorkoutActivityType) -> [HKQuantitySample] {
        guard let distanceMeters, distanceMeters > 0, end > start else { return [] }
        return [HKQuantitySample(
            type: HealthWorkoutWriter.distanceType(for: activity),
            quantity: HKQuantity(unit: .meter(), doubleValue: distanceMeters),
            start: start,
            end: end
        )]
    }

    private func heartRateSamples() -> [HKQuantitySample] {
        let type = HKQuantityType(.heartRate)
        let unit = HKUnit.count().unitDivided(by: .minute())
        return stride(from: 0, to: heartRate.count - 1, by: 2).map { i in
            let time = Self.date(ms: heartRate[i])
            return HKQuantitySample(
                type: type,
                quantity: HKQuantity(unit: unit, doubleValue: heartRate[i + 1]),
                start: time,
                end: time
            )
        }
    }

    private func locations() -> [CLLocation] {
        return stride(from: 0, to: route.count - 3, by: 4).map { i in
            let elevation = route[i + 3]
            return CLLocation(
                coordinate: CLLocationCoordinate2D(latitude: route[i + 1], longitude: route[i + 2]),
                altitude: elevation.isNaN ? 0 : elevation,
                horizontalAccuracy: 10,
                verticalAccuracy: elevation.isNaN ? -1 : 10,
                timestamp: Self.date(ms: route[i])
            )
        }
    }

    private static func date(ms: Double) -> Date {
        return Date(timeIntervalSince1970: ms / 1000)
    }
}

/// Saves the phone's recordings to Health for Dart. Asking for access is
/// left to the `health` plugin; this only writes.
@MainActor
final class HealthWorkoutSaveChannel {
    static let channelName = "endurain/health_workout_save"
    static let saveMethod = "saveWorkout"

    static let errorInvalidArgument = "INVALID_ARGUMENT"
    static let errorNotSupported = "NOT_SUPPORTED"
    static let errorPermissionDenied = "PERMISSION_DENIED"

    private let healthStore: HKHealthStore
    private var channel: FlutterMethodChannel?

    init(healthStore: HKHealthStore = HKHealthStore()) {
        self.healthStore = healthStore
    }

    func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
        channel.setMethodCallHandler { [weak self] call, result in
            MainActor.assumeIsolated {
                self?.handle(call, result: result)
            }
        }
        self.channel = channel
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard call.method == Self.saveMethod else {
            result(FlutterMethodNotImplemented)
            return
        }
        guard let payload = Self.decode(call.arguments) else {
            result(FlutterError(code: Self.errorInvalidArgument, message: "Malformed workout payload", details: nil))
            return
        }
        guard HKHealthStore.isHealthDataAvailable() else {
            result(FlutterError(code: Self.errorNotSupported, message: nil, details: nil))
            return
        }
        guard healthStore.authorizationStatus(for: .workoutType()) == .sharingAuthorized else {
            result(FlutterError(code: Self.errorPermissionDenied, message: nil, details: nil))
            return
        }
        Task {
            do {
                try await Self.save(payload, to: healthStore)
                result(nil)
            } catch {
                result(FlutterError(
                    code: HealthKitErrorCode.code(for: error),
                    message: error.localizedDescription,
                    details: nil
                ))
            }
        }
    }

    /// Builds and saves the workout off the main thread: a long route makes
    /// many locations.
    private nonisolated static func save(
        _ payload: HealthWorkoutSavePayload,
        to healthStore: HKHealthStore
    ) async throws {
        try await HealthWorkoutWriter.save(payload.content(), to: healthStore)
    }

    /// The payload of a `saveWorkout` call, or nil when it is malformed.
    static func decode(_ arguments: Any?) -> HealthWorkoutSavePayload? {
        guard let args = arguments as? [String: Any],
              (args["version"] as? NSNumber)?.intValue == HealthWorkoutSavePayload.payloadVersion,
              let id = args["id"] as? String,
              let activityType = args["activityType"] as? String,
              let startMs = (args["startMs"] as? NSNumber)?.doubleValue,
              let endMs = (args["endMs"] as? NSNumber)?.doubleValue,
              endMs >= startMs,
              let pauses = values(args["pauses"], as: Int64.self),
              let route = values(args["route"], as: Double.self),
              let heartRate = values(args["heartRate"], as: Double.self)
        else {
            return nil
        }
        return HealthWorkoutSavePayload(
            id: id,
            activityType: activityType,
            start: Date(timeIntervalSince1970: startMs / 1000),
            end: Date(timeIntervalSince1970: endMs / 1000),
            distanceMeters: (args["distanceMeters"] as? NSNumber)?.doubleValue,
            pauses: pauses,
            route: route,
            heartRate: heartRate
        )
    }

    private static func values<T>(_ value: Any?, as _: T.Type) -> [T]? {
        guard let typed = value as? FlutterStandardTypedData else { return nil }
        return typed.data.withUnsafeBytes { Array($0.bindMemory(to: T.self)) }
    }
}
