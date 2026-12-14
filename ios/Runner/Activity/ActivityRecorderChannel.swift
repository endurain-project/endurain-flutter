import Foundation
// Flutter's Objective-C headers carry no concurrency annotations; the method
// and stream handlers run on the platform (main) thread.
@preconcurrency import Flutter

/// Hosts the method/event channels that bridge the Dart
/// `NativeActivityRecorderChannel` to the native CoreLocation recorder.
///
/// Channel names, method names, and payload keys mirror
/// `NativeActivityRecorderChannelContract` and the Android
/// `ActivityRecorderChannel`. Lifecycle transitions (start/pause/resume/stop/
/// discard) are owned here; point batches and collection failures are emitted
/// by the recorder via `ActivityRecorderCoordinator`. Drain/recover read
/// from the durable `ActiveActivityStore`.
///
/// Every method that touches the recording runs as an operation of the
/// recorder's pipeline, in the order Dart called it and in order with the
/// fixes, and replies to Flutter when it is done.
@MainActor
final class ActivityRecorderChannel:
    NSObject,
    @preconcurrency FlutterStreamHandler {
    private let recorder: CoreLocationActivityRecorder
    private let startWarmUp = StartCountdownWarmUp()
    private let liveActivity: WorkoutLiveActivity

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
        liveActivity: WorkoutLiveActivity? = nil
    ) {
        self.recorder = recorder ?? CoreLocationActivityRecorder(store: store)
        self.liveActivity = liveActivity ?? WorkoutLiveActivity()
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
        ActivityRecorderCoordinator.shared.attach(events)
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        ActivityRecorderCoordinator.shared.detach()
        return nil
    }

    // MARK: - Method dispatch

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case ActivityRecorderChannel.methodStart:
            pipeline.enqueue { await self.handleStart(call, result: result) }
        case ActivityRecorderChannel.methodPause:
            pipeline.enqueue { await self.handlePause(result: result) }
        case ActivityRecorderChannel.methodResume:
            pipeline.enqueue { await self.handleResume(result: result) }
        case ActivityRecorderChannel.methodStop:
            pipeline.enqueue { await self.handleStop(result: result) }
        case ActivityRecorderChannel.methodDiscard:
            pipeline.enqueue { await self.handleDiscard(result: result) }
        case ActivityRecorderChannel.methodDrain:
            pipeline.enqueue { await self.handleDrain(call, result: result) }
        case ActivityRecorderChannel.methodAppendSensorSample:
            pipeline.enqueue { await self.handleAppendSensorSample(call, result: result) }
        case ActivityRecorderChannel.methodDrainSensorSamples:
            pipeline.enqueue { await self.handleDrainSensorSamples(call, result: result) }
        case ActivityRecorderChannel.methodRecover:
            pipeline.enqueue { result(await self.recorder.recoverActiveSession()?.toMap()) }
        case ActivityRecorderChannel.methodSpeakPreview:
            handleSpeakPreview(call, result: result)
        case ActivityRecorderChannel.methodSpeakCue:
            handleSpeakCue(call, result: result)
        case ActivityRecorderChannel.methodBeginStartWarmUp:
            startWarmUp.begin()
            result(nil)
        case ActivityRecorderChannel.methodEndStartWarmUp:
            startWarmUp.end()
            result(nil)
        case ActivityRecorderChannel.methodUpdateLiveActivity:
            handleUpdateLiveActivity(call, result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func handleStart(_ call: FlutterMethodCall, result: @escaping FlutterResult) async {
        let arguments = call.arguments as? [String: Any]
        if !isSupportedVersion(arguments) {
            result(FlutterError(
                code: ActivityRecorderChannel.errorVersion,
                message: "Unsupported payload version",
                details: nil
            ))
            return
        }
        guard
            let localSessionId = arguments?["localSessionId"] as? String,
            !localSessionId.isEmpty
        else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorArgs,
                message: "Missing localSessionId",
                details: nil
            ))
            return
        }
        if await store.hasRecoverableData() {
            result(FlutterError(
                code: ActivityRecorderChannel.errorState,
                message: "A recoverable session already exists",
                details: nil
            ))
            return
        }
        let activityType = (arguments?["activityType"] as? String) ?? ""
        let startedAt = (arguments?["startedAt"] as? String) ?? IsoTime.nowUtc()
        let connectionOrigin = arguments?["connectionOrigin"] as? String
        let connectionProfileId = arguments?["connectionProfileId"] as? String
        let heartRateDeviceId = arguments?["hrDeviceId"] as? String
        let powerDeviceId = arguments?["powerDeviceId"] as? String
        let cadenceDeviceId = arguments?["cadenceDeviceId"] as? String
        // Default conservatively (disabled) if omitted by an older Dart build.
        let autoPauseEnabled = (arguments?["autoPauseEnabled"] as? Bool) ?? false
        let autoPauseDelaySeconds = JsonScalar.int(arguments?["autoPauseDelaySeconds"]) ?? 5
        let audioAnnouncements = arguments?["audioAnnouncements"] as? [String: Any]

        let session = ActiveActivitySessionData(
            localSessionId: localSessionId,
            activityType: activityType,
            status: ActiveActivitySessionData.statusRecording,
            startedAt: startedAt,
            connectionOrigin: connectionOrigin,
            connectionProfileId: connectionProfileId,
            heartRateDeviceId: heartRateDeviceId,
            powerDeviceId: powerDeviceId,
            cadenceDeviceId: cadenceDeviceId,
            currentSegmentIndex: 0,
            autoPauseEnabled: autoPauseEnabled,
            autoPauseDelaySeconds: autoPauseDelaySeconds
        )
        guard await persistSession(session, result: result) else {
            return
        }
        if let announcementState = AnnouncementStateData.fromStartArguments(audioAnnouncements) {
            await store.saveAnnouncementState(announcementState)
        }

        if !(await recorder.startCollection()) {
            // Collection never started, so no point was ever captured. Clear the
            // store rather than persisting an empty `failed` session: leaving it
            // behind makes `hasRecoverableData()` true forever, so every later
            // `start` is rejected with `invalid_state` and recording stays
            // broken until the app is relaunched.
            guard await clearStore(result: result) else {
                return
            }
            result(FlutterError(
                code: ActivityRecorderChannel.errorService,
                message: "Unable to start recorder",
                details: nil
            ))
            return
        }

        ActivityRecorderCoordinator.shared.emitSession(
            type: ActivityRecorderCoordinator.eventStarted,
            session: session
        )
        result(nil)
    }

    private func handlePause(result: @escaping FlutterResult) async {
        guard let session = await store.loadSession() else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorState,
                message: "No active session",
                details: nil
            ))
            return
        }
        let nowMillis = Int64(Date().timeIntervalSince1970 * 1000)
        let updated = session.copyWith(
            status: ActiveActivitySessionData.statusPaused,
            pausedAt: .some(IsoTime.format(Date(timeIntervalSince1970: Double(nowMillis) / 1000))),
            elapsedDurationSeconds: SessionTiming.elapsedSeconds(session, referenceMillis: nowMillis),
            pausedAutomatically: false
        )
        guard await persistSession(updated, result: result) else {
            return
        }
        await recorder.stopCollection()
        ActivityRecorderCoordinator.shared.emitSession(
            type: ActivityRecorderCoordinator.eventPaused,
            session: updated
        )
        result(nil)
    }

    private func handleResume(result: @escaping FlutterResult) async {
        guard let session = await store.loadSession() else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorState,
                message: "No active session",
                details: nil
            ))
            return
        }
        let nowMillis = Int64(Date().timeIntervalSince1970 * 1000)
        let updated = session.copyWith(
            status: ActiveActivitySessionData.statusRecording,
            resumedAt: .some(IsoTime.format(Date(timeIntervalSince1970: Double(nowMillis) / 1000))),
            pausedAt: .some(nil),
            pausedAutomatically: false
        )
        guard await persistSession(updated, result: result) else {
            return
        }
        if !(await recorder.resumeCollection(nowMillis: nowMillis)) {
            // The recorder already reported why (location access). The
            // recording itself is intact, so the paused session goes back,
            // as on Android, and can be resumed once access is back.
            guard await persistSession(session, result: result) else {
                return
            }
            result(FlutterError(
                code: ActivityRecorderChannel.errorService,
                message: "Unable to resume recorder",
                details: nil
            ))
            return
        }
        ActivityRecorderCoordinator.shared.emitSession(
            type: ActivityRecorderCoordinator.eventResumed,
            session: updated
        )
        result(nil)
    }

    private func handleStop(result: @escaping FlutterResult) async {
        let session = await store.loadSession()
        await recorder.stopCollection()
        guard let session = session else {
            result(nil)
            return
        }
        let nowMillis = Int64(Date().timeIntervalSince1970 * 1000)
        let updated = session.copyWith(
            status: ActiveActivitySessionData.statusCompleted,
            endedAt: .some(IsoTime.format(Date(timeIntervalSince1970: Double(nowMillis) / 1000))),
            elapsedDurationSeconds: SessionTiming.elapsedSeconds(session, referenceMillis: nowMillis)
        )
        guard await persistSession(updated, result: result) else {
            return
        }
        ActivityRecorderCoordinator.shared.emitSession(
            type: ActivityRecorderCoordinator.eventStopped,
            session: updated
        )
        result(nil)
    }

    private func persistSession(
        _ session: ActiveActivitySessionData,
        result: FlutterResult
    ) async -> Bool {
        guard await pipeline.saveSession(session) else {
            await recorder.stopCollection()
            result(FlutterError(
                code: ActivityRecorderChannel.errorStoreWrite,
                message: "Unable to persist recording state",
                details: nil
            ))
            return false
        }
        return true
    }

    private func handleDiscard(result: @escaping FlutterResult) async {
        await recorder.stopCollection()
        guard await clearStore(result: result) else {
            return
        }
        ActivityRecorderCoordinator.shared.emitRecoverableStateChanged(nil)
        result(nil)
    }

    private func clearStore(result: FlutterResult) async -> Bool {
        guard await pipeline.clear() else {
            result(FlutterError(
                code: Self.errorStoreWrite,
                message: "Unable to remove recording data",
                details: nil
            ))
            return false
        }
        return true
    }

    private func handleDrain(_ call: FlutterMethodCall, result: @escaping FlutterResult) async {
        let arguments = call.arguments as? [String: Any]
        guard isSupportedVersion(arguments) else {
            result(FlutterError(code: Self.errorVersion, message: "Unsupported payload version", details: nil))
            return
        }
        let sinceOffset = JsonScalar.int(arguments?["sinceOffset"]) ?? 0
        guard let limit = JsonScalar.int(arguments?["limit"]), limit > 0 else {
            result(FlutterError(code: Self.errorArgs, message: "Missing or invalid limit", details: nil))
            return
        }
        do {
            let points = try await store.readPoints(sinceOffset: sinceOffset, limit: limit).map { $0.toMap() }
            result(points)
        } catch {
            result(FlutterError(
                code: ActivityRecorderChannel.errorStore,
                message: "Unable to read persisted recording points",
                details: nil
            ))
        }
    }

    private func handleAppendSensorSample(_ call: FlutterMethodCall, result: @escaping FlutterResult) async {
        let arguments = call.arguments as? [String: Any]
        guard isSupportedVersion(arguments),
              let localSessionId = arguments?["localSessionId"] as? String,
              let payload = arguments?["sample"] as? [String: Any],
              let sample = RecordedSensorSampleData.fromJson(payload) else {
            result(FlutterError(code: Self.errorArgs, message: "Invalid sensor sample", details: nil))
            return
        }
        do {
            try await store.appendSensorSample(sample, localSessionId: localSessionId)
            result(nil)
        } catch ActiveActivityStore.SensorError.invalidSession {
            result(FlutterError(code: Self.errorState, message: "Recording changed", details: nil))
        } catch {
            await recorder.stopAfterPersistenceFailure()
            result(FlutterError(code: Self.errorStoreWrite, message: "Unable to persist sensor sample", details: nil))
        }
    }

    private func handleDrainSensorSamples(_ call: FlutterMethodCall, result: @escaping FlutterResult) async {
        let arguments = call.arguments as? [String: Any]
        guard let localSessionId = arguments?["localSessionId"] as? String else {
            result(FlutterError(code: Self.errorArgs, message: "Missing localSessionId", details: nil))
            return
        }
        do {
            result(try await store.readSensorSamples(localSessionId: localSessionId).map { $0.toMap() })
        } catch ActiveActivityStore.SensorError.invalidSession {
            result(FlutterError(code: Self.errorState, message: "Recording changed", details: nil))
        } catch {
            result(FlutterError(code: Self.errorStore, message: "Unable to read sensor samples", details: nil))
        }
    }

    private func isSupportedVersion(_ arguments: [String: Any]?) -> Bool {
        guard let version = JsonScalar.int(arguments?["version"]) else {
            return true
        }
        return version == ActivityRecorderChannel.payloadVersion
    }

    /// Speaks one sample announcement so the user can verify the device has a
    /// working speech engine, at an audible volume, in the expected language.
    /// Deliberately independent of the recorder lifecycle: it never touches the
    /// durable store, so a preview cannot disturb an in-progress recording.
    private func handleSpeakPreview(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any]
        if !isSupportedVersion(arguments) {
            result(FlutterError(code: Self.errorVersion, message: "Unsupported payload version", details: nil))
            return
        }
        guard
            let announcements = arguments?["audioAnnouncements"] as? [String: Any],
            let state = AnnouncementStateData.fromStartArguments(announcements)
        else {
            result(FlutterError(code: Self.errorArgs, message: "Missing audioAnnouncements", details: nil))
            return
        }
        AudioAnnouncer.shared.speak(
            AnnouncementSpeechBuilder.buildPreview(state: state),
            duck: state.duckOtherAudio,
            languageTag: state.languageTag
        )
        result(nil)
    }

    /// Shows the formatted distance and pace or speed of the recording on its
    /// Live Activity, against the session the pipeline reads in order with
    /// its writes. iOS only; the durable session is never changed.
    private func handleUpdateLiveActivity(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any]
        guard isSupportedVersion(arguments),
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

    /// Speaks one short start-countdown cue. Like the preview, it never
    /// touches the durable store.
    private func handleSpeakCue(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any]
        if !isSupportedVersion(arguments) {
            result(FlutterError(code: Self.errorVersion, message: "Unsupported payload version", details: nil))
            return
        }
        guard
            let text = arguments?["text"] as? String,
            !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            let languageTag = arguments?["languageTag"] as? String,
            !languageTag.isEmpty
        else {
            result(FlutterError(code: Self.errorArgs, message: "Missing text or languageTag", details: nil))
            return
        }
        let duck = arguments?["duckOtherAudio"] as? Bool ?? true
        AudioAnnouncer.shared.speak(text, duck: duck, languageTag: languageTag)
        result(nil)
    }

    static let payloadVersion = 5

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

    static let errorArgs = "invalid_arguments"
    static let errorState = "invalid_state"
    static let errorService = "service_start_failed"
    static let errorVersion = "unsupported_version"
    static let errorStore = "store_read_failed"
    static let errorStoreWrite = "store_write_failed"
}
