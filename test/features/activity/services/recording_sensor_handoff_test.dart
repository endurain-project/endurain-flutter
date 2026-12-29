import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/services/recording_sensor_handoff.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const recordingPhases = [
    ActivityRecordingStatus.recording,
    ActivityRecordingStatus.paused,
    ActivityRecordingStatus.stopping,
  ];

  late int reconnects;

  setUp(() => reconnects = 0);

  RecordingSensorHandoff handoffOn(TargetPlatform platform) =>
      RecordingSensorHandoff(
        platform: platform,
        reconnectSensors: () async => reconnects++,
      );

  /// How often the sensors are looked for when the status goes from
  /// [previous], or the first one when it is `null`, to [current].
  int reconnectsAfter(
    ActivityRecordingStatus? previous,
    ActivityRecordingStatus current,
  ) {
    final handoff = handoffOn(TargetPlatform.android);
    if (previous != null) {
      handoff.onRecordingStatus(previous);
    }
    reconnects = 0;
    handoff.onRecordingStatus(current);
    return reconnects;
  }

  test('only Android hands the sensors to the native recorder', () {
    for (final platform in TargetPlatform.values) {
      expect(
        handoffOn(platform).recorderOwnsSensors,
        platform == TargetPlatform.android,
        reason: '$platform',
      );
    }
  });

  test('looks for the sensors when a recording ends', () {
    for (final previous in recordingPhases) {
      for (final ended in const [
        ActivityRecordingStatus.completed,
        ActivityRecordingStatus.failed,
        ActivityRecordingStatus.idle,
      ]) {
        expect(
          reconnectsAfter(previous, ended),
          1,
          reason: '$previous -> $ended',
        );
      }
    }
  });

  test('looks for the sensors when a recording starts, not on a resume', () {
    for (final previous in const [
      null,
      ActivityRecordingStatus.idle,
      ActivityRecordingStatus.completed,
      ActivityRecordingStatus.failed,
    ]) {
      expect(
        reconnectsAfter(previous, ActivityRecordingStatus.recording),
        1,
        reason: '$previous -> recording',
      );
    }
    expect(
      reconnectsAfter(
        ActivityRecordingStatus.paused,
        ActivityRecordingStatus.recording,
      ),
      0,
    );
  });

  test('leaves the sensors alone between the two ends', () {
    for (final (previous, current) in const [
      (ActivityRecordingStatus.recording, ActivityRecordingStatus.recording),
      (ActivityRecordingStatus.recording, ActivityRecordingStatus.paused),
      (ActivityRecordingStatus.recording, ActivityRecordingStatus.stopping),
      (ActivityRecordingStatus.completed, ActivityRecordingStatus.idle),
      (null, ActivityRecordingStatus.idle),
    ]) {
      expect(
        reconnectsAfter(previous, current),
        0,
        reason: '$previous -> $current',
      );
    }
  });

  test('Android does not reconnect by itself while the recorder holds the '
      'sensors', () {
    final handoff = handoffOn(TargetPlatform.android);
    expect(handoff.canReconnectSensors, isTrue);

    for (final status in recordingPhases) {
      handoff.onRecordingStatus(status);
      expect(handoff.canReconnectSensors, isFalse, reason: '$status');
    }

    handoff.onRecordingStatus(ActivityRecordingStatus.completed);
    expect(handoff.canReconnectSensors, isTrue);
  });

  test('iOS may reconnect all through a recording', () {
    final handoff = handoffOn(TargetPlatform.iOS);
    for (final status in ActivityRecordingStatus.values) {
      handoff.onRecordingStatus(status);
      expect(handoff.canReconnectSensors, isTrue, reason: '$status');
    }
  });
}
