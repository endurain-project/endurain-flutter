import Foundation
// Flutter's Objective-C headers carry no concurrency annotations; the method
// and stream handlers run on the platform (main) thread.
@preconcurrency import Flutter

/// Hosts the method/event channels that bridge the Dart
/// `NativeActivityRecorderChannel` to the native CoreLocation recorder.
///
/// Channel names, method names, and payload keys mirror
/// `NativeActivityRecorderChannelContract` and the Android
/// `ActivityRecorderChannel`. The methods that act on the stored recording are
/// `RecorderSessionCommands`; the spoken preview and countdown cues are in
/// `ActivityRecorderChannel+Speech.swift`. Point batches and collection
/// failures are emitted by the recorder via `ActivityRecorderCoordinator`.
///
/// Every method that touches the recording runs as an operation of the
/// recorder's pipeline, in the order Dart called it and in order with the
/// fixes, and replies to Flutter when it is done.
@MainActor
final class ActivityRecorderChannel:
    NSObject,
    @preconcurrency FlutterStreamHandler {
    private let recorder: CoreLocationActivityRecorder
    private let session: RecorderSessionCommands
    private let startWarmUp: StartCountdownWarmUp
    private let liveActivity: WorkoutLiveActivity
    private let requestNotificationPermission: () async -> Bool

    private var methodChannel: FlutterMethodChannel?
    private var eventChannel: FlutterEventChannel?

    private var store: ActiveActivityStore {
        return recorder.store
    }

    private var pipeline: ActivityRecorderPipeline {
        return recorder.pipeline
    }

    init(
        store: ActiveActivityStore = .shared,
        recorder: CoreLocationActivityRecorder? = nil,
        liveActivity: WorkoutLiveActivity? = nil,
        startWarmUp: StartCountdownWarmUp? = nil,
        requestNotificationPermission: @escaping () async -> Bool = RecordingNotices.requestAuthorization
    ) {
        let recorder = recorder ?? CoreLocationActivityRecorder(store: store)
        self.recorder = recorder
        self.session = RecorderSessionCommands(recorder: recorder)
        self.liveActivity = liveActivity ?? WorkoutLiveActivity()
        self.startWarmUp = startWarmUp ?? StartCountdownWarmUp()
        self.requestNotificationPermission = requestNotificationPermission
        super.init()
    }

    func register(with messenger: FlutterBinaryMessenger) {
        let methodChannel = FlutterMethodChannel(
            name: ActivityRecorderChannel.methodChannelName,
            binaryMessenger: messenger
        )
        methodChannel.setMethodCallHandler { [weak self] call, result in
            self?.handle(call, result: result)
        }
        let eventChannel = FlutterEventChannel(
            name: ActivityRecorderChannel.eventChannelName,
            binaryMessenger: messenger
        )
        eventChannel.setStreamHandler(self)
        self.methodChannel = methodChannel
        self.eventChannel = eventChannel
    }

    // MARK: - FlutterStreamHandler

    func onListen(
        withArguments arguments: Any?,
        eventSink events: @escaping FlutterEventSink
    ) -> FlutterError? {
        pipeline.events.attach(events)
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        pipeline.events.detach()
        return nil
    }

    // MARK: - Method dispatch

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case ActivityRecorderChannel.methodStart:
            pipeline.enqueue { await self.session.start(call, result: result) }
        case ActivityRecorderChannel.methodPause:
            pipeline.enqueue { await self.session.pause(result: result) }
        case ActivityRecorderChannel.methodResume:
            pipeline.enqueue { await self.session.resume(result: result) }
        case ActivityRecorderChannel.methodStop:
            pipeline.enqueue { await self.session.stop(result: result) }
        case ActivityRecorderChannel.methodDiscard:
            pipeline.enqueue { await self.session.discard(result: result) }
        case ActivityRecorderChannel.methodDrain:
            pipeline.enqueue { await self.session.drain(call, result: result) }
        case ActivityRecorderChannel.methodAppendSensorSample:
            pipeline.enqueue { await self.session.appendSensorSample(call, result: result) }
        case ActivityRecorderChannel.methodDrainSensorSamples:
            pipeline.enqueue { await self.session.drainSensorSamples(call, result: result) }
        case ActivityRecorderChannel.methodMarkLap:
            pipeline.enqueue { await self.session.markLap(call, result: result) }
        case ActivityRecorderChannel.methodUpdateAutoPause:
            pipeline.enqueue { await self.session.updateAutoPause(call, result: result) }
        case ActivityRecorderChannel.methodRecover:
            pipeline.enqueue { await self.session.recover(result: result) }
        case ActivityRecorderChannel.methodSpeakPreview:
            handleSpeakPreview(call, result: result)
        case ActivityRecorderChannel.methodSpeakCue:
            handleSpeakCue(call, result: result)
        case ActivityRecorderChannel.methodBeginStartWarmUp:
            let arguments = call.arguments as? [String: Any]
            startWarmUp.begin(countdownSeconds: JsonScalar.int(arguments?["countdownSeconds"]))
            result(nil)
        case ActivityRecorderChannel.methodEndStartWarmUp:
            startWarmUp.end()
            result(nil)
        case ActivityRecorderChannel.methodUpdateLiveActivity:
            handleUpdateLiveActivity(call, result: result)
        case ActivityRecorderChannel.methodRequestNotificationPermission:
            // Not on the pipeline: the recorder must not wait for the user.
            Task { result(await requestNotificationPermission()) }
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    /// Whether [arguments] carry this payload version, or none.
    static func isSupportedVersion(_ arguments: [String: Any]?) -> Bool {
        guard let version = JsonScalar.int(arguments?["version"]) else {
            return true
        }
        return version == payloadVersion
    }

    /// Shows the formatted distance and pace or speed of the recording on its
    /// Live Activity, against the session the pipeline reads in order with
    /// its writes. iOS only; the durable session is never changed.
    private func handleUpdateLiveActivity(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any]
        guard Self.isSupportedVersion(arguments),
              let localSessionId = arguments?["localSessionId"] as? String,
              let metrics = WorkoutActivityAttributes.Metrics(channelArguments: arguments) else {
            result(FlutterError(code: Self.errorArgs, message: "Invalid Live Activity metrics", details: nil))
            return
        }
        pipeline.enqueue {
            self.liveActivity.updateMetrics(
                metrics, localSessionId: localSessionId, session: await self.store.loadSession()
            )
            result(nil)
        }
    }

    static let payloadVersion = 12

    static let methodChannelName = "endurain/activity_recorder/methods"
    static let eventChannelName = "endurain/activity_recorder/events"

    static let methodStart = "start"
    static let methodPause = "pause"
    static let methodResume = "resume"
    static let methodStop = "stop"
    static let methodDiscard = "discard"
    static let methodDrain = "drain"
    static let methodAppendSensorSample = "appendSensorSample"
    static let methodDrainSensorSamples = "drainSensorSamples"
    static let methodRecover = "recover"
    static let methodSpeakPreview = "speakAnnouncementPreview"
    static let methodSpeakCue = "speakCue"
    static let methodBeginStartWarmUp = "beginStartWarmUp"
    static let methodEndStartWarmUp = "endStartWarmUp"
    static let methodUpdateLiveActivity = "updateLiveActivity"
    static let methodMarkLap = "markLap"
    static let methodUpdateAutoPause = "updateAutoPause"
    static let methodRequestNotificationPermission = "requestNotificationPermission"

    static let errorArgs = "invalid_arguments"
    static let errorState = "invalid_state"
    static let errorService = "service_start_failed"
    static let errorVersion = "unsupported_version"
    static let errorStore = "store_read_failed"
    static let errorStoreWrite = "store_write_failed"
}
