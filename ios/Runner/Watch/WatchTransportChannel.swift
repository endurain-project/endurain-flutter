// Flutter's Objective-C headers carry no concurrency annotations; every
// channel callback this file receives runs on the platform (main) thread.
@preconcurrency import Flutter
import Foundation

/// Serves the Dart `WatchTransportChannelContract` from
/// [WatchConnectivityBridge].
///
/// Methods: `linkStatus`, `pendingHandoffs`, `acknowledgeHandoff`,
/// `discardHandoffs` and `publishSettings`, each with a `version` argument
/// that must match [WatchProtocol.payloadVersion].
/// Events: `linkStatusChanged` and `handoffAvailable`.
///
/// Main-actor isolated like the Flutter channels it serves; inbox reads,
/// acknowledgements and settings run off the main actor.
@MainActor
final class WatchTransportChannel: NSObject, @preconcurrency FlutterStreamHandler {
    static let methodChannelName = "endurain/watch_transport/methods"
    static let eventChannelName = "endurain/watch_transport/events"

    static let errorInvalidArguments = "invalid_arguments"
    static let errorUnsupportedVersion = "unsupported_version"
    static let errorStoreReadFailed = "store_read_failed"

    private let bridge: WatchConnectivityBridge
    private var methodChannel: FlutterMethodChannel?
    private var eventChannel: FlutterEventChannel?
    private var eventSink: FlutterEventSink?

    init(bridge: WatchConnectivityBridge = .shared) {
        self.bridge = bridge
        super.init()
    }

    func register(with messenger: FlutterBinaryMessenger) {
        let methods = FlutterMethodChannel(
            name: Self.methodChannelName,
            binaryMessenger: messenger
        )
        methods.setMethodCallHandler { [weak self] call, result in
            // Flutter calls method handlers on the platform thread.
            MainActor.assumeIsolated {
                self?.handle(call, result: result)
            }
        }
        methodChannel = methods

        let events = FlutterEventChannel(
            name: Self.eventChannelName,
            binaryMessenger: messenger
        )
        events.setStreamHandler(self)
        eventChannel = events

        bridge.onHandoffReceived = { [weak self] in
            self?.send(["type": "handoffAvailable"])
        }
        bridge.onLinkStatusChanged = { [weak self] status in
            self?.send(["type": "linkStatusChanged", "linkStatus": status])
        }
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any]
        let knownMethods = [
            "linkStatus", "pendingHandoffs", "acknowledgeHandoff", "discardHandoffs", "publishSettings",
        ]
        guard knownMethods.contains(call.method) else {
            result(FlutterMethodNotImplemented)
            return
        }
        guard (arguments?["version"] as? NSNumber)?.intValue == WatchProtocol.payloadVersion else {
            result(FlutterError(
                code: Self.errorUnsupportedVersion,
                message: "Unsupported watch transport version",
                details: nil
            ))
            return
        }

        switch call.method {
        case "linkStatus":
            result(bridge.linkStatus)
        case "pendingHandoffs":
            let inbox = bridge.inbox
            Task {
                do {
                    result(try await Self.pendingPathsInBackground(inbox))
                } catch {
                    result(FlutterError(
                        code: Self.errorStoreReadFailed,
                        message: "Could not read the watch inbox",
                        details: nil
                    ))
                }
            }
        case "discardHandoffs":
            let bridge = bridge
            Task {
                do {
                    try await Self.discardInBackground(bridge)
                    result(nil)
                } catch {
                    result(FlutterError(
                        code: Self.errorStoreReadFailed,
                        message: "Could not empty the watch inbox",
                        details: nil
                    ))
                }
            }
        case "publishSettings":
            guard let arguments, let settings = WatchProtocol.settings(fields: arguments) else {
                result(FlutterError(
                    code: Self.errorInvalidArguments,
                    message: "Missing or malformed auto-pause settings",
                    details: nil
                ))
                return
            }
            let bridge = bridge
            Task {
                await Self.publishInBackground(bridge, settings: settings)
                result(nil)
            }
        default:
            guard let sessionId = arguments?["sessionId"] as? String, !sessionId.isEmpty else {
                result(FlutterError(
                    code: Self.errorInvalidArguments,
                    message: "Missing sessionId",
                    details: nil
                ))
                return
            }
            let bridge = bridge
            Task {
                await Self.acknowledgeInBackground(bridge, sessionId: sessionId)
                result(nil)
            }
        }
    }

    /// The files in [inbox], oldest first. Dart reads them itself, one at a
    /// time.
    @concurrent
    nonisolated private static func pendingPathsInBackground(
        _ inbox: HandoffFileStore
    ) async throws -> [String] {
        return try inbox.entries().map { $0.url.path }
    }

    @concurrent
    nonisolated private static func acknowledgeInBackground(
        _ bridge: WatchConnectivityBridge,
        sessionId: String
    ) async {
        bridge.acknowledge(sessionId: sessionId)
    }

    @concurrent
    nonisolated private static func discardInBackground(
        _ bridge: WatchConnectivityBridge
    ) async throws {
        try bridge.discardInbox()
    }

    @concurrent
    nonisolated private static func publishInBackground(
        _ bridge: WatchConnectivityBridge,
        settings: WatchSettings
    ) async {
        bridge.publishSettings(settings)
    }

    // MARK: - FlutterStreamHandler

    func onListen(
        withArguments arguments: Any?,
        eventSink events: @escaping FlutterEventSink
    ) -> FlutterError? {
        eventSink = events
        send(["type": "linkStatusChanged", "linkStatus": bridge.linkStatus])
        let hasPending = !bridge.inbox.isEmpty
        if hasPending {
            send(["type": "handoffAvailable"])
        }
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        eventSink = nil
        return nil
    }

    private func send(_ event: [String: Any]) {
        eventSink?(event)
    }
}
