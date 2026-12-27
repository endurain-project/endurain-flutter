import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/services/recording_elapsed_clock.dart';

/// The one live recording: its [state], the session it belongs to, its
/// [clock], and how it fails and reports to the diagnostics.
///
/// `ActivityRecordingService` owns it and shares it with the parts of the
/// recording pipeline, so each of them reads and changes the same recording.
class LiveRecordingSession {
  LiveRecordingSession({
    required DateTime Function() now,
    required this._diagnostics,
  }) : clock = RecordingElapsedClock(now);

  final DiagnosticsRecorder _diagnostics;

  /// Counts the time spent recording; [startTicker] shows it live.
  final RecordingElapsedClock clock;

  final StreamController<ActivityRecordingState> _states =
      StreamController<ActivityRecordingState>.broadcast();
  ActivityRecordingState _state = ActivityRecordingState();
  String? _id;
  String? _connectionOrigin;
  String? _connectionProfileId;
  bool _isDisposed = false;

  ActivityRecordingState get state => _state;

  /// Every state given to [emit].
  Stream<ActivityRecordingState> get states => _states.stream;

  /// The id the recorder stores the recording under; `null` without one.
  String? get id => _id;

  /// The account that was signed in when the recording started.
  String? get connectionOrigin => _connectionOrigin;
  String? get connectionProfileId => _connectionProfileId;

  bool get isDisposed => _isDisposed;

  bool get isRecording => _state.status == ActivityRecordingStatus.recording;

  /// Whether [sessionId] is still the recording at hand, for work that waited.
  bool isCurrent(String? sessionId) => !_isDisposed && sessionId == _id;

  /// Takes on the recorder's session [id].
  void adopt({
    required String id,
    required String? connectionOrigin,
    required String? connectionProfileId,
  }) {
    _id = id;
    _connectionOrigin = connectionOrigin;
    _connectionProfileId = connectionProfileId;
  }

  /// Forgets the session, once the recorder no longer holds it.
  void release() {
    _id = null;
    _connectionOrigin = null;
    _connectionProfileId = null;
  }

  void emit(ActivityRecordingState state) {
    _state = state;
    _states.add(state);
  }

  /// Shows [sample], taken [age] ago, as the current value of its kind.
  void showSensorReading(RecordedSensorSample sample, Duration age) {
    final next = _state.withCurrentSensorValue(sample.kind, sample.value, age);
    if (isRecording && !identical(next, _state)) {
      emit(next);
    }
  }

  /// Keeps the elapsed time of [state] going, second by second, while it is
  /// recording.
  void startTicker() => clock.startTicker(_onTick);

  void _onTick() {
    final elapsedDurationSeconds = clock.currentSeconds;
    if (isRecording &&
        elapsedDurationSeconds != _state.elapsedDurationSeconds) {
      emit(_state.copyWith(elapsedDurationSeconds: elapsedDurationSeconds));
    }
  }

  /// Ends the recording in [reason]. What the recorder stored stays with it.
  ///
  /// The recorder can report one failure twice, as an event and as the error
  /// of a command; the second report is not another occurrence of the error.
  void fail(ActivityRecordingError reason) {
    final elapsedDurationSeconds = clock.freeze();
    recordBreadcrumb(
      DiagnosticsEvents.activityFailed,
      details: {'reason': reason.name, 'pointCount': _state.track.pointCount},
    );
    final isKnown =
        _state.status == ActivityRecordingStatus.failed &&
        _state.lastError == reason;
    final failed = _state.copyWith(
      status: ActivityRecordingStatus.failed,
      elapsedDurationSeconds: elapsedDurationSeconds,
    );
    emit(isKnown ? failed : failed.copyWith(lastError: reason));
  }

  /// Reports [error] to the diagnostics and ends the recording in [reason].
  void failWith(
    Object error,
    StackTrace stackTrace,
    ActivityRecordingError reason,
  ) {
    recordError(error, stackTrace);
    fail(reason);
  }

  void recordError(Object error, StackTrace stackTrace) {
    _diagnostics.recordErrorSync(
      error,
      stackTrace,
      source: DiagnosticsSources.activityRecorder,
    );
  }

  void recordBreadcrumb(
    String event, {
    Map<String, Object?> details = const {},
  }) {
    _diagnostics.recordBreadcrumbSync(event, details: details);
  }

  /// Records [event] with how far the recording has come.
  void recordProgress(String event) {
    recordBreadcrumb(
      event,
      details: {
        'elapsedSeconds': _state.elapsedDurationSeconds,
        'pointCount': _state.track.pointCount,
        'segmentCount': _state.track.segmentCount,
      },
    );
  }

  void dispose() {
    _isDisposed = true;
    clock.cancelTicker();
    unawaited(_states.close());
  }
}
