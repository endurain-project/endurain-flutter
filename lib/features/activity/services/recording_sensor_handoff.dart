import 'dart:async';

import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:flutter/foundation.dart';

/// Who holds the links to the paired Bluetooth sensors during a recording, and
/// when the app looks for the remembered sensors again.
///
/// On Android the native recorder takes the sensors over: its foreground
/// service (`FOREGROUND_SERVICE_CONNECTED_DEVICE`) must own the single GATT
/// link to each, so the app releases its own. On iOS the app keeps its links,
/// alive in the background through the bluetooth-central mode, and feeds their
/// readings into the recording.
class RecordingSensorHandoff {
  RecordingSensorHandoff({
    required TargetPlatform platform,
    required this._reconnectSensors,
  }) : recorderOwnsSensors = platform == TargetPlatform.android;

  /// Whether the native recorder takes the paired sensors over for the
  /// duration of a recording.
  final bool recorderOwnsSensors;

  /// Looks for the remembered sensors.
  final Future<void> Function() _reconnectSensors;

  ActivityRecordingStatus? _status;

  /// Whether the app may connect to the remembered sensors by itself now. It
  /// would compete with the native recorder while that holds them.
  bool get canReconnectSensors =>
      !recorderOwnsSensors || !_isRecordingPhase(_status);

  /// Follows the recording's [status], and looks for the remembered sensors at
  /// both ends of a recording.
  ///
  /// At its end the native recorder has released the links. At its start, a
  /// sensor switched on just before is tried at once instead of after the
  /// current pause between attempts; [canReconnectSensors] forbids that where
  /// the recorder looks for the sensors itself.
  void onRecordingStatus(ActivityRecordingStatus status) {
    final previous = _status;
    _status = status;
    final ended = _isRecordingPhase(previous) && !_isRecordingPhase(status);
    final started =
        status == ActivityRecordingStatus.recording &&
        previous != ActivityRecordingStatus.recording &&
        previous != ActivityRecordingStatus.paused;
    if (ended || started) {
      unawaited(_reconnectSensors());
    }
  }

  static bool _isRecordingPhase(ActivityRecordingStatus? status) =>
      switch (status) {
        ActivityRecordingStatus.recording ||
        ActivityRecordingStatus.paused ||
        ActivityRecordingStatus.stopping => true,
        _ => false,
      };
}
