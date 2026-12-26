import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/location/location_settings.dart';
import 'package:endurain/core/utils/id_generation.dart';
import 'package:endurain/core/utils/serial_task_queue.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/live_recording_session.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';
import 'package:endurain/features/activity/services/native_activity_recorder_channel.dart';
import 'package:endurain/features/activity/services/recorded_track_reader.dart';
import 'package:endurain/features/activity/services/recording_auto_pause_coordinator.dart';
import 'package:endurain/features/activity/services/recording_permission_gate.dart';
import 'package:endurain/features/activity/services/recording_point_batcher.dart';
import 'package:endurain/features/activity/services/recording_sensor_session.dart';
import 'package:endurain/features/activity/services/recording_session_recovery.dart';
import 'package:flutter/services.dart' show PlatformException;

class ActivityRecordingService {
  ActivityRecordingService({
    required ActivityLocationRecorder recorder,
    DateTime Function()? now,
    DiagnosticsRecorder? diagnostics,
    LocationService? locationService,
    Stream<RecordedSensorSample>? sensorReadings,
    ActivitySensorRecorder? sensorRecorder,
    Map<RecordedSensorKind, Future<String?> Function()> prepareSensorSources =
        const {},
    Duration sensorFreshness = const Duration(seconds: 10),
  }) : _recorder = recorder,
       _sensorRecorder = sensorRecorder,
       _now = now ?? DateTime.now,
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder(),
       _permissions = RecordingPermissionGate(
         locationService ?? LocationService(),
       ),
       _sensorFreshness = sensorFreshness,
       _prepareSensorSources = prepareSensorSources {
    _sensorSubscription = sensorReadings?.listen(_sensors.onReading);
  }

  final DateTime Function() _now;
  final DiagnosticsRecorder _diagnostics;
  final RecordingPermissionGate _permissions;
  final ActivityLocationRecorder _recorder;
  final ActivitySensorRecorder? _sensorRecorder;
  final Duration _sensorFreshness;
  final SerialTaskQueue _commands = SerialTaskQueue();

  /// Resolves each paired sensor's device id for the native recorder (and frees
  /// the Dart-side BLE connection) at recording start, keyed by sensor kind.
  /// Empty when native sensor capture is not in use (e.g. iOS keeps the Dart
  /// BLE connection and streams readings in instead).
  final Map<RecordedSensorKind, Future<String?> Function()>
  _prepareSensorSources;

  late final LiveRecordingSession _session = LiveRecordingSession(
    now: _now,
    diagnostics: _diagnostics,
  );

  late final RecordedTrackReader _reader = RecordedTrackReader(
    recorder: _recorder,
    toTrackPoint: _toTrackPointWithSensors,
  );

  late final RecordingPointBatcher _batcher = RecordingPointBatcher(
    session: _session,
    reader: _reader,
    toTrackPoint: _toTrackPointWithSensors,
  );

  late final RecordingSessionRecovery _recovery = RecordingSessionRecovery(
    session: _session,
    recorder: _recorder,
    reader: _reader,
    sensors: _sensors,
    batcher: _batcher,
    now: _now,
    startRecorderEvents: _startRecorderEvents,
    replayEvent: _handleRecorderEvent,
  );

  /// Persists and buffers sensor readings so the nearest one can be stamped
  /// onto each track point.
  late final RecordingSensorSession _sensors = RecordingSensorSession(
    session: _session,
    recorder: _sensorRecorder,
    freshness: _sensorFreshness,
    onSampleRecorded: _session.showSensorReading,
  );

  late final RecordingAutoPauseCoordinator _autoPause =
      RecordingAutoPauseCoordinator(
        session: _session,
        sensors: _sensors,
        now: _now,
      );

  StreamSubscription<RecordedSensorSample>? _sensorSubscription;
  StreamSubscription<ActivityRecorderEvent>? _recorderSubscription;
  BackgroundLocationConfig? _backgroundConfig;
  AudioAnnouncementConfig? _audioAnnouncementConfig;

  ActivityRecordingState get state => _session.state;

  String? get localSessionId => _session.id;
  String? get connectionOrigin => _session.connectionOrigin;
  String? get connectionProfileId => _session.connectionProfileId;

  Stream<ActivityRecordingState> get stateStream => _session.states;

  /// The stored points of the current recording, page by page, as the runs
  /// its [ActivityRecordingState.track] was rebuilt from on completion.
  Stream<List<TrackRun>> storedTrackRuns() => _reader.runs();

  /// Supplies the localized text of the notification that keeps location
  /// tracking alive in the background. Like the rest of the setup below, it
  /// applies to every later [start] until it is replaced.
  void configureBackgroundTracking(BackgroundLocationConfig config) {
    _backgroundConfig = config;
  }

  /// Supplies the auto-pause configuration to snapshot into the next
  /// recording's session. Called by the controller before [start] with the
  /// current value of `AutoPauseSettingsRepository.getConfig()`.
  void configureAutoPause(MovementAutoPauseConfig config) {
    _autoPause.config = config;
  }

  /// Supplies the localized spoken-announcement configuration used by the
  /// native recorder for the next `start` call. Rebuilt on every UI frame by
  /// the caller (locale/unit/settings may change), so this is a cheap setter,
  /// not a start of anything by itself.
  void configureAudioAnnouncements(AudioAnnouncementConfig config) {
    _audioAnnouncementConfig = config;
  }

  Future<void> start({
    required ActivityType activityType,
    String? localSessionId,
    String? connectionOrigin,
    String? connectionProfileId,
  }) => _commands.run(
    () => _start(
      activityType: activityType,
      localSessionId: localSessionId,
      connectionOrigin: connectionOrigin,
      connectionProfileId: connectionProfileId,
    ),
  );

  Future<void> _start({
    required ActivityType activityType,
    String? localSessionId,
    String? connectionOrigin,
    String? connectionProfileId,
  }) async {
    await _recovery.pending;
    _ensureNotDisposed();
    if (_session.state.status == ActivityRecordingStatus.failed &&
        _session.id != null) {
      await _recoverFailedSession();
      if (_session.state.status != ActivityRecordingStatus.idle) {
        return;
      }
    }
    if (_session.state.isActive ||
        _session.state.status == ActivityRecordingStatus.stopping) {
      return;
    }

    _session.recordBreadcrumb(
      DiagnosticsEvents.activityStartRequested,
      details: {'activityType': activityType.name},
    );
    final locationErrorKey = await _permissions.locationError();
    if (locationErrorKey != null) {
      _session.recordBreadcrumb(
        DiagnosticsEvents.activityStartFailed,
        details: {
          'reason': locationErrorKey.name,
          'activityType': activityType.name,
        },
      );
      _session.emit(
        ActivityRecordingState(
          status: ActivityRecordingStatus.failed,
          activityType: activityType,
          lastError: locationErrorKey,
        ),
      );
      return;
    }
    final startedAt = _now();
    final resolvedSessionId = localSessionId ?? recordingSessionId();
    _session.adopt(
      id: resolvedSessionId,
      connectionOrigin: connectionOrigin,
      connectionProfileId: connectionProfileId,
    );
    _session.clock
      ..reset()
      ..beginSegment(startedAt);
    _batcher.reset();
    _sensors.reset();
    _session.emit(
      ActivityRecordingState(
        status: ActivityRecordingStatus.recording,
        activityType: activityType,
        startedAt: startedAt,
        track: RecordedTrack(activityType: activityType).startSegment(),
      ),
    );
    _session.recordBreadcrumb(
      DiagnosticsEvents.activityStarted,
      details: {
        'activityType': activityType.name,
        'distanceFilterMeters': LocationDistanceFilters.recordingMeters,
      },
    );
    _session.startTicker();
    _startRecorderEvents();
    // Hand each paired sensor off to the native recorder (Android), resolving
    // its device id and releasing the Dart-side BLE link. A handoff failure for
    // any kind must never block the recording start.
    final sensorDeviceIds = <RecordedSensorKind, String?>{};
    for (final entry in _prepareSensorSources.entries) {
      try {
        sensorDeviceIds[entry.key] = await entry.value();
      } catch (_) {
        sensorDeviceIds[entry.key] = null;
      }
    }
    try {
      await _recovery.startRecorder(
        ActivityRecorderStartRequest(
          localSessionId: resolvedSessionId,
          activityType: activityType,
          startedAt: startedAt,
          connectionOrigin: connectionOrigin,
          connectionProfileId: connectionProfileId,
          backgroundConfig: _backgroundConfig,
          audioAnnouncementConfig: _audioAnnouncementConfig,
          heartRateDeviceId: sensorDeviceIds[RecordedSensorKind.heartRate],
          powerDeviceId: sensorDeviceIds[RecordedSensorKind.power],
          cadenceDeviceId: sensorDeviceIds[RecordedSensorKind.cadence],
          autoPauseConfig: _autoPause.config,
        ),
      );
      if (!_session.isDisposed && _session.isRecording) {
        _sensors.startCapture(_session.id);
      }
    } catch (error, stackTrace) {
      _session.failWith(
        error,
        stackTrace,
        error is PlatformException &&
                error.code ==
                    NativeActivityRecorderChannelContract.errorStoreWriteFailed
            ? ActivityRecordingError.localSaveFailed
            : ActivityRecordingError.locationStreamFailed,
      );
    }
  }

  Future<bool> openAppSettings() => _permissions.openAppSettings();

  /// Whether location is on and permitted, asking for permission first when
  /// it was never decided. Lets the start countdown settle the permission
  /// prompt before the user puts the phone away.
  Future<bool> isLocationReady() => _permissions.isLocationReady();

  Future<void> pause() => _commands.run(_pause);

  Future<void> _pause() async {
    await _recovery.pending;
    _ensureNotDisposed();
    if (_session.state.status == ActivityRecordingStatus.paused) {
      if (_session.state.isAutoPaused) {
        await _convertAutoPauseToManual();
      }
      return;
    }
    if (!_session.isRecording) {
      _session.fail(ActivityRecordingError.invalidTransition);
      return;
    }

    _sensors.stopCapture();
    final elapsedDurationSeconds = _session.clock.freeze();
    _session.emit(
      _session.state.copyWith(
        status: ActivityRecordingStatus.paused,
        elapsedDurationSeconds: elapsedDurationSeconds,
        isAutoPaused: false,
      ),
    );
    _session.recordProgress(DiagnosticsEvents.activityPaused);
    if (!await _sensors.flush()) {
      return;
    }
    await _runRecorderCommand(_recorder.pause);
  }

  /// Turns an auto-pause into a manual one when the user pauses while the
  /// recorder has already paused on its own. The recorder is paused explicitly
  /// so it stops monitoring movement and can no longer auto-resume.
  Future<void> _convertAutoPauseToManual() async {
    _session.emit(_session.state.copyWith(isAutoPaused: false));
    _session.recordProgress(DiagnosticsEvents.activityPaused);
    await _runRecorderCommand(_recorder.pause);
  }

  Future<void> resume() => _commands.run(_resume);

  Future<void> _resume() async {
    await _recovery.pending;
    _ensureNotDisposed();
    if (_session.state.status == ActivityRecordingStatus.failed) {
      await _recoverFailedSession();
      if (!_session.state.isActive) {
        return;
      }
    }
    if (_session.isRecording) {
      return;
    }
    if (_session.state.status != ActivityRecordingStatus.paused) {
      _session.fail(ActivityRecordingError.invalidTransition);
      return;
    }

    final sessionId = _session.id;
    final locationError = await _permissions.locationError();
    if (_session.isDisposed ||
        _session.state.status != ActivityRecordingStatus.paused ||
        sessionId != _session.id) {
      return;
    }
    if (locationError != null) {
      _session.emit(_session.state.copyWith(lastError: locationError));
      return;
    }

    _session.clock.beginSegment(_now());
    _session.emit(
      _session.state.startNewSegment().copyWith(
        status: ActivityRecordingStatus.recording,
        isAutoPaused: false,
        lastError: null,
      ),
    );
    _session.recordProgress(DiagnosticsEvents.activityResumed);
    _session.startTicker();
    final resumed = await _runRecorderCommand(_recorder.resume);
    if (resumed && !_session.isDisposed && _session.isRecording) {
      _sensors.startCapture(_session.id);
    }
  }

  /// Closes the running lap and opens the next one. Only a running recording
  /// takes a lap; the recorder ignores a press within a second of the last.
  Future<void> markLap() => _commands.run(_markLap);

  Future<void> _markLap() async {
    await _recovery.pending;
    _ensureNotDisposed();
    if (!_session.isRecording) {
      return;
    }
    final sessionId = _session.id;
    try {
      final session = await _recorder.markLap();
      if (_session.isDisposed ||
          sessionId != _session.id ||
          !_session.state.isActive) {
        return;
      }
      for (final mark in session.laps.skip(_session.state.laps.length)) {
        _session.emit(_session.state.withLap(mark));
      }
    } catch (error, stackTrace) {
      _session.failWith(
        error,
        stackTrace,
        ActivityRecordingError.localSaveFailed,
      );
    }
  }

  Future<void> stop() => _commands.run(_stop);

  Future<void> _stop() async {
    await _recovery.pending;
    _ensureNotDisposed();
    if (_session.state.status == ActivityRecordingStatus.failed) {
      await _recoverFailedSession();
    }
    if (!_session.state.isActive) {
      return;
    }

    _sensors.stopCapture();
    final elapsedDurationSeconds = _session.clock.freeze();

    _session.emit(
      _session.state.copyWith(
        status: ActivityRecordingStatus.stopping,
        elapsedDurationSeconds: elapsedDurationSeconds,
      ),
    );
    if (!await _sensors.flush()) {
      return;
    }
    final stopped = await _runRecorderCommand(_recorder.stop);
    if (!stopped) {
      return;
    }

    if (!await _recovery.rebuildForCompletion(_session.state)) {
      _session.emit(
        _session.state.copyWith(
          status: ActivityRecordingStatus.failed,
          endedAt: _now(),
          lastError: ActivityRecordingError.localSaveFailed,
          elapsedDurationSeconds: elapsedDurationSeconds,
        ),
      );
      return;
    }
    if (_session.state.track.pointCount == 0) {
      _session.recordBreadcrumb(
        DiagnosticsEvents.activityStopFailed,
        details: {
          'reason': ActivityRecordingError.emptyRecording.name,
          'elapsedSeconds': elapsedDurationSeconds,
        },
      );
      _session.emit(
        _session.state.copyWith(
          status: ActivityRecordingStatus.failed,
          endedAt: _now(),
          lastError: ActivityRecordingError.emptyRecording,
          elapsedDurationSeconds: elapsedDurationSeconds,
        ),
      );
      await _recorder.discard();
      return;
    }

    _session.recordProgress(DiagnosticsEvents.activityStopped);
    _session.emit(
      _session.state.copyWith(
        status: ActivityRecordingStatus.completed,
        endedAt: _now(),
      ),
    );
  }

  Future<void> discard() => _commands.run(_discard);

  Future<void> _discard() async {
    await _recovery.pending;
    _ensureNotDisposed();
    _sensors.stopCapture();
    await _sensors.pendingWrites;
    _session.clock.reset();
    _batcher.reset();
    final discarded = await _runRecorderCommand(_recorder.discard);
    if (!discarded) {
      return;
    }
    _session.release();
    _sensors.reset();
    _session.emit(ActivityRecordingState());
    _session.recordBreadcrumb(DiagnosticsEvents.activityDiscarded);
  }

  /// Clears the durable recorder session after the completed activity has
  /// been committed to local file and metadata storage.
  Future<void> acknowledgeFinalized() => _commands.run(_acknowledgeFinalized);

  Future<void> _acknowledgeFinalized() async {
    _ensureNotDisposed();
    _sensors.stopCapture();
    await _sensors.pendingWrites;
    await _recorder.discard();
    _session.release();
  }

  void dispose() {
    if (_session.isDisposed) {
      return;
    }
    _session.dispose();
    unawaited(_recorderSubscription?.cancel());
    _recorderSubscription = null;
    unawaited(_sensorSubscription?.cancel());
    _sensorSubscription = null;
    _disposeRecorderWithoutThrow();
  }

  void _startRecorderEvents() {
    if (_recorderSubscription != null) {
      return;
    }
    _recorderSubscription = _recorder.events.listen(
      _handleRecorderEvent,
      onError: (Object error, StackTrace stackTrace) => _session.failWith(
        error,
        stackTrace,
        ActivityRecordingError.locationStreamFailed,
      ),
    );
  }

  void _handleRecorderEvent(ActivityRecorderEvent event) {
    if (_recovery.buffer(event)) {
      return;
    }
    switch (event.type) {
      case ActivityRecorderEventType.started:
      case ActivityRecorderEventType.paused:
      case ActivityRecorderEventType.resumed:
      case ActivityRecorderEventType.stopped:
      case ActivityRecorderEventType.recoverableStateChanged:
        break;
      case ActivityRecorderEventType.pointBatchAvailable:
        _batcher.enqueue(event);
      case ActivityRecorderEventType.failed:
        _session.fail(recordingErrorForRecorderFailure(event.failureReason));
      case ActivityRecorderEventType.autoPaused:
      case ActivityRecorderEventType.autoResumed:
        _autoPause.handle(event);
      case ActivityRecorderEventType.sensorReading:
        _sensors.onRecorderReading(event);
    }
  }

  /// Runs [command]; `false` when it threw, which fails the recording.
  Future<bool> _runRecorderCommand(Future<void> Function() command) async {
    try {
      await command();
      return true;
    } catch (error, stackTrace) {
      _session.failWith(
        error,
        stackTrace,
        ActivityRecordingError.localSaveFailed,
      );
      return false;
    }
  }

  void _disposeRecorderWithoutThrow() {
    unawaited(_recorder.dispose().catchError(_session.recordError));
  }

  Future<void> _recoverFailedSession() async {
    if (!await _recovery.recover(isActive: false) && !_session.isDisposed) {
      _session.release();
      _session.emit(ActivityRecordingState());
    }
  }

  /// Attempts to restore a recoverable active recording from the recorder.
  ///
  /// Live and paused sessions retain their status, including sessions waiting
  /// for their first fix. Only an explicitly stopped session is finalized.
  ///
  /// Runs behind the recorder commands so it cannot re-adopt a session that a
  /// stop is finishing or that is waiting to be acknowledged.
  Future<bool> recoverActiveSession() {
    _ensureNotDisposed();
    return _commands.run(_recoverActiveSession);
  }

  Future<bool> _recoverActiveSession() async {
    await _recovery.pending;
    _ensureNotDisposed();
    return _recovery.recover(isActive: _session.state.ownsRecorderSession);
  }

  ActivityTrackPoint _toTrackPointWithSensors(RecordedActivityPoint point) =>
      _sensors.overlay(point.toTrackPoint(), point.timestamp);

  void _ensureNotDisposed() {
    if (_session.isDisposed) {
      throw StateError('ActivityRecordingService is disposed.');
    }
  }
}
