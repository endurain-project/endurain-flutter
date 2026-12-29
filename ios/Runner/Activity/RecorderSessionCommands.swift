import Foundation
// Flutter's Objective-C headers carry no concurrency annotations; the method
// handlers run on the platform (main) thread.
@preconcurrency import Flutter

/// The recorder channel's methods that act on the stored recording: they
/// start, pause, resume, complete and discard it, mark its laps, keep its
/// sensor readings, and read it back for Dart (`RecorderSessionCommands` on
/// Android).
///
/// The channel runs each one as an operation of the recorder's pipeline, in
/// the order Dart called it and in order with the fixes; each replies to
/// Flutter when it is done. Point batches and collection failures are emitted
/// by the recorder.
@MainActor
final class RecorderSessionCommands {
    private let recorder: CoreLocationActivityRecorder

    private var store: ActiveActivityStore {
        return recorder.store
    }

    private var pipeline: ActivityRecorderPipeline {
        return recorder.pipeline
    }

    init(recorder: CoreLocationActivityRecorder) {
        self.recorder = recorder
    }

    /// Stores a new recording and starts collecting its points.
    func start(_ call: FlutterMethodCall, result: @escaping FlutterResult) async {
        let arguments = call.arguments as? [String: Any]
        if !ActivityRecorderChannel.isSupportedVersion(arguments) {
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
        let healthHeartRateEnabled = (arguments?["healthHeartRateEnabled"] as? Bool) ?? false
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
            autoPauseDelaySeconds: autoPauseDelaySeconds,
            healthHeartRateEnabled: healthHeartRateEnabled,
            pauses: []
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

        pipeline.events.emitSession(
            type: ActivityRecorderCoordinator.eventStarted,
            session: session
        )
        result(nil)
    }

    /// Pauses the active session and its collection.
    func pause(result: @escaping FlutterResult) async {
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
            pausedAt: .some(SessionTiming.pauseStart(session, nowMillis: nowMillis)),
            elapsedDurationSeconds: SessionTiming.elapsedSeconds(session, referenceMillis: nowMillis),
            pausedAutomatically: false
        )
        guard await persistSession(updated, result: result) else {
            return
        }
        await recorder.stopCollection()
        pipeline.events.emitSession(
            type: ActivityRecorderCoordinator.eventPaused,
            session: updated
        )
        result(nil)
    }

    /// Resumes the paused session, which stays paused when collection may not start.
    func resume(result: @escaping FlutterResult) async {
        guard let session = await store.loadSession() else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorState,
                message: "No active session",
                details: nil
            ))
            return
        }
        await resume(session, event: ActivityRecorderCoordinator.eventResumed, result: result)
    }

    /// Resumes [session] and reports it as [event]. It goes back to the store
    /// as it was when collection may not start.
    private func resume(
        _ session: ActiveActivitySessionData,
        event: String,
        result: @escaping FlutterResult
    ) async {
        let nowMillis = Int64(Date().timeIntervalSince1970 * 1000)
        let updated = session.copyWith(
            status: ActiveActivitySessionData.statusRecording,
            resumedAt: .some(IsoTime.format(Date(timeIntervalSince1970: Double(nowMillis) / 1000))),
            pausedAt: .some(nil),
            pausedAutomatically: false,
            pauses: SessionTiming.pausesEnded(session, atMillis: nowMillis)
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
        pipeline.events.emitSession(type: event, session: updated)
        result(nil)
    }

    /// Completes the session and replies with it, or nil without one. Its
    /// points stay until Dart discards them.
    func stop(result: @escaping FlutterResult) async {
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
            elapsedDurationSeconds: SessionTiming.elapsedSeconds(session, referenceMillis: nowMillis),
            pauses: SessionTiming.pausesEnded(session, atMillis: nowMillis)
        )
        guard await persistSession(updated, result: result) else {
            return
        }
        pipeline.events.emitSession(
            type: ActivityRecorderCoordinator.eventStopped,
            session: updated
        )
        result(updated.toMap())
    }

    /// Records a Lap press on the recording or paused session and replies
    /// with the session, unchanged when `LapMarks` ignores the press. The lap
    /// is announced after the reply, in the same pipeline operation, so the
    /// announcement state changes in order with the fixes.
    func markLap(_ call: FlutterMethodCall, result: @escaping FlutterResult) async {
        guard ActivityRecorderChannel.isSupportedVersion(call.arguments as? [String: Any]) else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorVersion,
                message: "Unsupported payload version",
                details: nil
            ))
            return
        }
        guard let session = await store.loadSession(), session.isActive else {
            result(FlutterError(code: ActivityRecorderChannel.errorState, message: "No active session", details: nil))
            return
        }
        guard let marked = LapMarks.mark(session: session, nowMillis: LocationFixPolicy.nowMillis()) else {
            result(session.toMap())
            return
        }
        guard await persistSession(marked, result: result) else {
            return
        }
        result(marked.toMap())
        await recorder.announcements.announceLap(session: marked)
    }

    /// Applies the auto-pause setting the user changed during the recording.
    /// Turning it off while the recording is auto-paused resumes it: nothing
    /// watches for movement any more.
    func updateAutoPause(_ call: FlutterMethodCall, result: @escaping FlutterResult) async {
        let arguments = call.arguments as? [String: Any]
        guard ActivityRecorderChannel.isSupportedVersion(arguments) else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorVersion,
                message: "Unsupported payload version",
                details: nil
            ))
            return
        }
        guard let enabled = arguments?["autoPauseEnabled"] as? Bool,
              let delaySeconds = JsonScalar.int(arguments?["autoPauseDelaySeconds"]) else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorArgs,
                message: "Invalid auto-pause setting",
                details: nil
            ))
            return
        }
        guard let session = await store.loadSession(), session.isActive else {
            result(FlutterError(code: ActivityRecorderChannel.errorState, message: "No active session", details: nil))
            return
        }
        let updated = session.copyWith(autoPauseEnabled: enabled, autoPauseDelaySeconds: delaySeconds)
        guard await persistSession(updated, result: result) else {
            return
        }
        await recorder.changeAutoPauseSetting(updated)
        guard !enabled, session.status == ActiveActivitySessionData.statusPaused, session.pausedAutomatically else {
            result(nil)
            return
        }
        await resume(
            updated.copyWith(pausedAutomatically: false),
            event: ActivityRecorderCoordinator.eventAutoResumed,
            result: result
        )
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

    /// Stops collection and deletes the stored recording.
    func discard(result: @escaping FlutterResult) async {
        await recorder.stopCollection()
        guard await clearStore(result: result) else {
            return
        }
        pipeline.events.emitRecoverableStateChanged(nil)
        result(nil)
    }

    private func clearStore(result: FlutterResult) async -> Bool {
        guard await pipeline.clear() else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorStoreWrite,
                message: "Unable to remove recording data",
                details: nil
            ))
            return false
        }
        return true
    }

    /// Replies with the stored points from an offset on, at most the asked number.
    func drain(_ call: FlutterMethodCall, result: @escaping FlutterResult) async {
        let arguments = call.arguments as? [String: Any]
        guard ActivityRecorderChannel.isSupportedVersion(arguments) else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorVersion,
                message: "Unsupported payload version",
                details: nil
            ))
            return
        }
        let sinceOffset = JsonScalar.int(arguments?["sinceOffset"]) ?? 0
        guard let limit = JsonScalar.int(arguments?["limit"]), limit > 0 else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorArgs,
                message: "Missing or invalid limit",
                details: nil
            ))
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

    /// Brings a stored recording back after the app (re)attaches.
    func recover(result: @escaping FlutterResult) async {
        result(await recorder.recoverActiveSession()?.toMap())
    }

    /// Stores a reading of a Bluetooth sensor, which Dart reads on iOS.
    func appendSensorSample(_ call: FlutterMethodCall, result: @escaping FlutterResult) async {
        let arguments = call.arguments as? [String: Any]
        guard ActivityRecorderChannel.isSupportedVersion(arguments),
              let localSessionId = arguments?["localSessionId"] as? String,
              let payload = arguments?["sample"] as? [String: Any],
              let sample = RecordedSensorSampleData.fromJson(payload) else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorArgs,
                message: "Invalid sensor sample",
                details: nil
            ))
            return
        }
        do {
            try await store.appendSensorSample(sample, localSessionId: localSessionId)
            result(nil)
        } catch ActiveActivityStore.SensorError.invalidSession {
            result(FlutterError(code: ActivityRecorderChannel.errorState, message: "Recording changed", details: nil))
        } catch {
            await recorder.stopAfterPersistenceFailure()
            result(FlutterError(
                code: ActivityRecorderChannel.errorStoreWrite,
                message: "Unable to persist sensor sample",
                details: nil
            ))
        }
    }

    /// Replies with the stored sensor readings of a session.
    func drainSensorSamples(_ call: FlutterMethodCall, result: @escaping FlutterResult) async {
        let arguments = call.arguments as? [String: Any]
        guard let localSessionId = arguments?["localSessionId"] as? String else {
            result(FlutterError(
                code: ActivityRecorderChannel.errorArgs,
                message: "Missing localSessionId",
                details: nil
            ))
            return
        }
        do {
            result(try await store.readSensorSamples(localSessionId: localSessionId).map { $0.toMap() })
        } catch ActiveActivityStore.SensorError.invalidSession {
            result(FlutterError(code: ActivityRecorderChannel.errorState, message: "Recording changed", details: nil))
        } catch {
            result(FlutterError(
                code: ActivityRecorderChannel.errorStore,
                message: "Unable to read sensor samples",
                details: nil
            ))
        }
    }
}
