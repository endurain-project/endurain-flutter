import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/time_span.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/live_recording_session.dart';
import 'package:endurain/features/activity/services/recording_sensor_session.dart';
import 'package:endurain/features/activity/services/recording_session_recovery.dart';

/// Stops an active recording: stores the last sensor readings, completes the
/// recorder's session and rebuilds the track from the stored points. A
/// recording without any point is discarded.
class RecordingStopSequence {
  RecordingStopSequence({
    required this._session,
    required this._sensors,
    required this._recovery,
    required this._recorder,
    required this._runRecorderCommand,
    required this._now,
  });

  final LiveRecordingSession _session;
  final RecordingSensorSession _sensors;
  final RecordingSessionRecovery _recovery;
  final ActivityLocationRecorder _recorder;

  /// Runs a recorder command; `false` when it threw, which fails the recording.
  final Future<bool> Function(Future<void> Function() command)
  _runRecorderCommand;
  final DateTime Function() _now;

  /// Stops the recording. A stop that fails shows in the session's state.
  Future<void> run() async {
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
    List<TimeSpan>? pauses;
    final stopped = await _runRecorderCommand(
      () async => pauses = (await _recorder.stop())?.pauses,
    );
    if (!stopped) {
      return;
    }

    final state = _session.state.copyWith(pauses: pauses);
    if (!await _recovery.rebuildForCompletion(state)) {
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
}
