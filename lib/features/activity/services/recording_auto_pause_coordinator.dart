import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/live_recording_session.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';
import 'package:endurain/features/activity/services/recording_sensor_session.dart';

/// Bridges the native recorder's autonomous auto-pause and auto-resume events
/// (its movement detector, not an explicit pause or resume call) into the live
/// recording state, and holds the auto-pause configuration snapshotted into
/// the next recording.
class RecordingAutoPauseCoordinator {
  RecordingAutoPauseCoordinator({
    required this._session,
    required this._sensors,
    required this._now,
  });

  final LiveRecordingSession _session;
  final RecordingSensorSession _sensors;
  final DateTime Function() _now;

  /// The auto-pause configuration to snapshot into the next recording's
  /// session.
  MovementAutoPauseConfig config = const MovementAutoPauseConfig();

  /// Applies a recorder event when it is an auto-pause or auto-resume.
  /// Returns whether [event] was one of those two.
  bool handle(ActivityRecorderEvent event) {
    switch (event.type) {
      case ActivityRecorderEventType.autoPaused:
        _handleAutoPaused(event);
        return true;
      case ActivityRecorderEventType.autoResumed:
        _handleAutoResumed(event);
        return true;
      default:
        return false;
    }
  }

  /// Guarded to only act while actively recording so a duplicate or
  /// out-of-order event can never clobber a state the controller already
  /// knows about. Prefers the recorder's own elapsed-time computation (from
  /// `event.session`) over recomputing locally: the recorder timestamps the
  /// pause from the fix that triggered it, which stays correct even if the
  /// Dart isolate's own timer was throttled while backgrounded.
  ///
  /// The recorder has already saved the session as paused, so it rejects
  /// further sensor samples: capture stops here and restarts on auto-resume.
  void _handleAutoPaused(ActivityRecorderEvent event) {
    if (!_session.isRecording) {
      return;
    }
    _sensors.stopCapture();
    final elapsedDurationSeconds = _session.clock.freeze(
      elapsedSeconds: event.session?.elapsedDurationSeconds,
    );
    _session.emit(
      _session.state.copyWith(
        status: ActivityRecordingStatus.paused,
        elapsedDurationSeconds: elapsedDurationSeconds,
        isAutoPaused: true,
      ),
    );
    _session.recordProgress(DiagnosticsEvents.activityAutoPaused);
  }

  /// Starts a new track segment as required.
  ///
  /// Guarded to only act while auto-paused: in particular, a manually paused
  /// recording (`isAutoPaused == false`) never transitions here, which is the
  /// state-side half of "manual pause never auto-resumes" (the recorder-side
  /// half is that a manual pause stops monitoring location entirely).
  void _handleAutoResumed(ActivityRecorderEvent event) {
    final paused = _session.state;
    if (paused.status != ActivityRecordingStatus.paused ||
        !paused.isAutoPaused) {
      return;
    }
    _session.clock.beginSegment(event.session?.resumedAt ?? _now());
    _session.emit(
      paused.startNewSegment().copyWith(
        status: ActivityRecordingStatus.recording,
        isAutoPaused: false,
        // The segment can have started a while ago, when the event was held.
        elapsedDurationSeconds: _session.clock.currentSeconds,
      ),
    );
    _session
      ..recordProgress(DiagnosticsEvents.activityAutoResumed)
      ..startTicker();
    _sensors.startCapture(_session.id);
  }
}
