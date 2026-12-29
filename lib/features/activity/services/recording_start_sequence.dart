import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/location/location_settings.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/live_recording_session.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';
import 'package:endurain/features/activity/services/native_activity_recorder_channel.dart';
import 'package:endurain/features/activity/services/recording_permission_gate.dart';
import 'package:endurain/features/activity/services/recording_point_batcher.dart';
import 'package:endurain/features/activity/services/recording_sensor_session.dart';
import 'package:endurain/features/activity/services/recording_session_recovery.dart';
import 'package:flutter/services.dart' show PlatformException;

/// Starts a recording: checks the location access, begins the session, hands
/// the paired sensors to the recorder and starts it with the setup held here.
///
/// The setup applies to every later start until it is replaced.
class RecordingStartSequence {
  RecordingStartSequence({
    required this._session,
    required this._permissions,
    required this._batcher,
    required this._sensors,
    required this._recovery,
    required this._prepareSensorSources,
    required this._startRecorderEvents,
    required this._now,
  });

  final LiveRecordingSession _session;
  final RecordingPermissionGate _permissions;
  final RecordingPointBatcher _batcher;
  final RecordingSensorSession _sensors;
  final RecordingSessionRecovery _recovery;

  /// Resolves each paired sensor's device id for the native recorder (and frees
  /// the Dart-side BLE connection) at recording start, keyed by sensor kind.
  /// Empty when native sensor capture is not in use (e.g. iOS keeps the Dart
  /// BLE connection and streams readings in instead).
  final Map<RecordedSensorKind, Future<String?> Function()>
  _prepareSensorSources;
  final void Function() _startRecorderEvents;
  final DateTime Function() _now;

  /// The localized text of the notification that keeps location tracking alive
  /// in the background.
  BackgroundLocationConfig? background;

  /// The localized spoken announcements of the native recorder.
  AudioAnnouncementConfig? announcements;

  /// When the recorder pauses and resumes on its own.
  MovementAutoPauseConfig autoPause = const MovementAutoPauseConfig();

  /// Whether an iPhone reads heart rate from Apple Health.
  bool healthHeartRateEnabled = false;

  /// Starts recording [activityType] as [sessionId]. A start that fails shows
  /// in the session's state.
  Future<void> run({
    required ActivityType activityType,
    required String sessionId,
    required String? connectionOrigin,
    required String? connectionProfileId,
  }) async {
    _session.recordBreadcrumb(
      DiagnosticsEvents.activityStartRequested,
      details: {'activityType': activityType.name},
    );
    final locationError = await _permissions.locationError();
    if (locationError != null) {
      _refuse(activityType, locationError);
      return;
    }
    final startedAt = _now();
    _session.adopt(
      id: sessionId,
      connectionOrigin: connectionOrigin,
      connectionProfileId: connectionProfileId,
    );
    _begin(activityType, startedAt);
    _startRecorderEvents();
    final sensorDeviceIds = await _handOffSensors();
    await _startRecorder(
      ActivityRecorderStartRequest(
        localSessionId: sessionId,
        activityType: activityType,
        startedAt: startedAt,
        connectionOrigin: connectionOrigin,
        connectionProfileId: connectionProfileId,
        backgroundConfig: background,
        audioAnnouncementConfig: announcements,
        heartRateDeviceId: sensorDeviceIds[RecordedSensorKind.heartRate],
        powerDeviceId: sensorDeviceIds[RecordedSensorKind.power],
        cadenceDeviceId: sensorDeviceIds[RecordedSensorKind.cadence],
        autoPauseConfig: autoPause,
        healthHeartRateEnabled: healthHeartRateEnabled,
      ),
    );
  }

  void _refuse(ActivityType activityType, ActivityRecordingError reason) {
    _session.recordBreadcrumb(
      DiagnosticsEvents.activityStartFailed,
      details: {'reason': reason.name, 'activityType': activityType.name},
    );
    _session.emit(
      ActivityRecordingState(
        status: ActivityRecordingStatus.failed,
        activityType: activityType,
        lastError: reason,
      ),
    );
  }

  /// Shows the recording as running, from [startedAt], with an empty track.
  void _begin(ActivityType activityType, DateTime startedAt) {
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
  }

  /// Hands each paired sensor off to the native recorder (Android), resolving
  /// its device id and releasing the Dart-side BLE link. A handoff failure for
  /// any kind must never block the recording start.
  Future<Map<RecordedSensorKind, String?>> _handOffSensors() async {
    final deviceIds = <RecordedSensorKind, String?>{};
    for (final entry in _prepareSensorSources.entries) {
      try {
        deviceIds[entry.key] = await entry.value();
      } catch (_) {
        deviceIds[entry.key] = null;
      }
    }
    return deviceIds;
  }

  Future<void> _startRecorder(ActivityRecorderStartRequest request) async {
    try {
      await _recovery.startRecorder(request);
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
}
