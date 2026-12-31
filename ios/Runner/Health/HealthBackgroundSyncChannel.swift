// Flutter's Objective-C headers carry no concurrency annotations; the method
// handler and the reply callbacks run on the platform (main) thread.
@preconcurrency import Flutter
import Foundation

/// The method channel between Dart and the background trigger of automatic
/// health import. Mirrors `HealthBackgroundSyncChannelContract` in
/// `lib/features/health/services/health_background_sync_adapter.dart`.
///
/// Registered on the app's engine (where Dart calls `listen` once it is ready
/// to run background syncs) and on every headless engine
/// `HealthBackgroundSync` starts (where Dart calls `reportFinished`).
@MainActor
final class HealthBackgroundSyncChannel {
    static let channelName = "endurain/health_background_sync"
    static let setScheduledMethod = "setScheduled"
    static let scheduleRecheckMethod = "scheduleRecheck"
    static let listenMethod = "listen"
    static let runMethod = "run"
    static let reportFinishedMethod = "reportFinished"
    static let workoutsArgument = "workouts"
    static let dailyDataArgument = "dailyData"
    static let succeededArgument = "succeeded"
    /// Milliseconds since the Unix epoch.
    static let atArgument = "at"
    static let invalidArgumentsError = "invalid_arguments"
    static let scheduleFailedError = "schedule_failed"

    private let setScheduled: @MainActor (HealthBackgroundImports) async throws -> Void
    private let scheduleRecheck: @MainActor (Date) throws -> Void
    private let onListen: @MainActor (HealthBackgroundSyncChannel) -> Void
    private let onFinished: @MainActor (Bool) -> Void
    private var channel: FlutterMethodChannel?

    init(
        setScheduled: @escaping @MainActor (HealthBackgroundImports) async throws -> Void,
        scheduleRecheck: @escaping @MainActor (Date) throws -> Void,
        onListen: @escaping @MainActor (HealthBackgroundSyncChannel) -> Void,
        onFinished: @escaping @MainActor (Bool) -> Void
    ) {
        self.setScheduled = setScheduled
        self.scheduleRecheck = scheduleRecheck
        self.onListen = onListen
        self.onFinished = onFinished
    }

    func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(
            name: Self.channelName,
            binaryMessenger: messenger
        )
        channel.setMethodCallHandler { [weak self] call, result in
            MainActor.assumeIsolated {
                self?.handle(call, result: result)
            }
        }
        self.channel = channel
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any]
        switch call.method {
        case Self.setScheduledMethod:
            guard let workouts = arguments?[Self.workoutsArgument] as? Bool else {
                result(Self.invalidArguments(Self.workoutsArgument, type: "a boolean"))
                return
            }
            guard let dailyData = arguments?[Self.dailyDataArgument] as? Bool else {
                result(Self.invalidArguments(Self.dailyDataArgument, type: "a boolean"))
                return
            }
            Task {
                do {
                    try await setScheduled(
                        HealthBackgroundImports(workouts: workouts, dailyData: dailyData)
                    )
                    result(nil)
                } catch {
                    result(FlutterError(
                        code: Self.scheduleFailedError,
                        message: error.localizedDescription,
                        details: nil
                    ))
                }
            }
        case Self.scheduleRecheckMethod:
            guard let at = arguments?[Self.atArgument] as? Int else {
                result(Self.invalidArguments(Self.atArgument, type: "an integer"))
                return
            }
            do {
                try scheduleRecheck(Date(timeIntervalSince1970: Double(at) / 1000))
                result(nil)
            } catch {
                result(FlutterError(
                    code: Self.scheduleFailedError,
                    message: error.localizedDescription,
                    details: nil
                ))
            }
        case Self.listenMethod:
            onListen(self)
            result(nil)
        case Self.reportFinishedMethod:
            guard let succeeded = arguments?[Self.succeededArgument] as? Bool else {
                result(Self.invalidArguments(Self.succeededArgument, type: "a boolean"))
                return
            }
            onFinished(succeeded)
            result(nil)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    /// Asks this engine's Dart side to run one sync. `completion` gets whether
    /// it succeeded; `false` when it failed or Dart does not answer the method.
    func run(_ completion: @escaping @MainActor (Bool) -> Void) {
        guard let channel else {
            completion(false)
            return
        }
        channel.invokeMethod(Self.runMethod, arguments: nil) { reply in
            MainActor.assumeIsolated {
                completion((reply as? Bool) == true)
            }
        }
    }

    private static func invalidArguments(_ name: String, type: String) -> FlutterError {
        FlutterError(
            code: invalidArgumentsError,
            message: "\(name) must be \(type)",
            details: nil
        )
    }
}
