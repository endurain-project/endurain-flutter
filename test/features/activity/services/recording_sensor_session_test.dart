import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/live_recording_session.dart';
import 'package:endurain/features/activity/services/native_activity_recorder_channel.dart';
import 'package:endurain/features/activity/services/recording_sensor_session.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/recording_diagnostics.dart';

class _FakeSensorRecorder implements ActivitySensorRecorder {
  final appended = <RecordedSensorSample>[];
  List<RecordedSensorSample> stored = [];
  bool failAppend = false;
  Object? appendError;

  @override
  Future<void> appendSensorSample({
    required String localSessionId,
    required RecordedSensorSample sample,
  }) async {
    if (failAppend) {
      throw StateError('disk full');
    }
    if (appendError case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    appended.add(sample);
  }

  @override
  Future<List<RecordedSensorSample>> drainSensorSamples({
    required String localSessionId,
  }) async => stored;
}

void main() {
  final t0 = DateTime.utc(2026, 1, 1, 12);
  RecordedSensorSample hr(int offsetSeconds, int bpm) => RecordedSensorSample(
    kind: RecordedSensorKind.heartRate,
    timestamp: t0.add(Duration(seconds: offsetSeconds)),
    value: bpm,
  );
  final point = ActivityTrackPoint(latitude: 1, longitude: 1, timestamp: t0);

  late _FakeSensorRecorder recorder;
  late LiveRecordingSession live;
  late List<Object> failures;
  late List<RecordedSensorSample> recorded;
  late List<Duration> ages;
  late RecordingSensorSession session;

  void adopt(String id) =>
      live.adopt(id: id, connectionOrigin: null, connectionProfileId: null);

  void setRecording(bool recording) => live.emit(
    ActivityRecordingState(
      status: recording
          ? ActivityRecordingStatus.recording
          : ActivityRecordingStatus.paused,
    ),
  );

  setUp(() {
    recorder = _FakeSensorRecorder();
    final diagnostics = RecordingDiagnostics();
    failures = diagnostics.errors;
    live = LiveRecordingSession(now: () => t0, diagnostics: diagnostics);
    adopt('s1');
    setRecording(true);
    recorded = [];
    ages = [];
    session = RecordingSensorSession(
      session: live,
      recorder: recorder,
      freshness: const Duration(seconds: 5),
      onSampleRecorded: (sample, age) {
        recorded.add(sample);
        ages.add(age);
      },
    );
  });

  test('persists and buffers readings while capturing', () async {
    session.startCapture('s1');
    session.onReading(hr(0, 140));

    expect(await session.flush(), isTrue);
    expect(recorder.appended, hasLength(1));
    expect(recorded, hasLength(1));
    expect(session.overlay(point, t0).heartRateBpm, 140);
  });

  test(
    'ignores readings before capture starts or while not recording',
    () async {
      session.onReading(hr(0, 140));
      session.startCapture('s1');
      setRecording(false);
      session.onReading(hr(1, 141));

      await session.flush();
      expect(recorder.appended, isEmpty);
      expect(session.overlay(point, t0).heartRateBpm, isNull);
    },
  );

  test('stopCapture stops accepting readings', () async {
    session.startCapture('s1');
    session.stopCapture();
    session.onReading(hr(0, 140));

    await session.flush();
    expect(recorder.appended, isEmpty);
  });

  test('drops a reading whose session is no longer active', () async {
    session.startCapture('s1');
    session.onReading(hr(0, 140));
    adopt('s2');

    await session.flush();
    expect(recorder.appended, isEmpty);
    expect(recorded, isEmpty);
  });

  test('re-checks recording when a queued write runs', () async {
    session.startCapture('s1');
    session.onReading(hr(0, 140));
    // The recording paused before the queued write got its turn.
    setRecording(false);

    expect(await session.flush(), isTrue);
    expect(recorder.appended, isEmpty);
    expect(recorded, isEmpty);
  });

  test('drops a sample the recorder rejects as invalid_state', () async {
    session.startCapture('s1');
    recorder.appendError = PlatformException(
      code: NativeActivityRecorderChannelContract.errorInvalidState,
    );
    session.onReading(hr(0, 140));

    expect(await session.flush(), isTrue);
    expect(failures, isEmpty);
    expect(recorded, isEmpty);
    expect(session.overlay(point, t0).heartRateBpm, isNull);
  });

  test('other platform errors are still write failures', () async {
    session.startCapture('s1');
    recorder.appendError = PlatformException(
      code: NativeActivityRecorderChannelContract.errorStoreWriteFailed,
    );
    session.onReading(hr(0, 140));

    expect(await session.flush(), isFalse);
    expect(failures, hasLength(1));
  });

  test('a write failure is reported once and flush returns false', () async {
    session.startCapture('s1');
    recorder.failAppend = true;
    session.onReading(hr(0, 140));
    session.onReading(hr(1, 141));

    expect(await session.flush(), isFalse);
    expect(failures, hasLength(1));
    expect(recorded, isEmpty);
  });

  group('readings the recorder takes itself', () {
    ActivityRecorderEvent reading(int offsetSeconds, int bpm) =>
        ActivityRecorderEvent.sensorReading(
          hr(offsetSeconds, bpm),
          localSessionId: 's1',
        );

    test('show live without being stored or stamped onto points', () async {
      session.onRecorderReading(reading(0, 140));

      expect(recorded.single.value, 140);
      expect(await session.flush(), isTrue);
      expect(recorder.appended, isEmpty);
      expect(session.overlay(point, t0).heartRateBpm, isNull);
    });

    test('are not held back by samples restored from the sensor log', () async {
      recorder.stored = [hr(0, 140)];
      await session.restore();

      session.onRecorderReading(reading(1, 150));

      expect(recorded.map((sample) => sample.value), [150]);
    });

    test('are not held back by a BLE reading from before a pause', () async {
      session.startCapture('s1');
      session.onReading(hr(0, 140));
      await session.flush();

      session.stopCapture();
      session.startCapture('s1');
      session.onRecorderReading(reading(4, 150));

      expect(recorded.map((sample) => sample.value), [140, 150]);
    });

    test('keep the age they are reported with', () {
      session.onRecorderReading(reading(0, 140));
      session.onRecorderReading(
        reading(1, 141),
        age: const Duration(seconds: 4),
      );

      expect(ages, [Duration.zero, const Duration(seconds: 4)]);
    });

    test('are ignored while not recording or from another session', () {
      setRecording(false);
      session.onRecorderReading(reading(0, 140));
      setRecording(true);
      adopt('s2');
      session.onRecorderReading(reading(1, 141));

      expect(recorded, isEmpty);
    });

    test('give way to a connected BLE sensor of the same kind', () async {
      session.startCapture('s1');
      session.onReading(hr(0, 140));
      await session.flush();

      session.onRecorderReading(reading(5, 150));
      expect(recorded.map((sample) => sample.value), [140]);

      // The BLE sensor has been silent for longer than the freshness window.
      session.onRecorderReading(reading(6, 151));
      expect(recorded.map((sample) => sample.value), [140, 151]);
    });
  });

  test('reset clears the failure flag and buffers', () async {
    session.startCapture('s1');
    recorder.failAppend = true;
    session.onReading(hr(0, 140));
    await session.flush();

    session.reset();
    setRecording(true);
    recorder.failAppend = false;
    session.startCapture('s1');
    session.onReading(hr(1, 141));

    expect(await session.flush(), isTrue);
    // The pre-reset 140 reading sat exactly at t0; only 141 remains.
    expect(session.overlay(point, t0).heartRateBpm, 141);
  });

  test('flush returns false once disposed', () async {
    live.dispose();
    expect(await session.flush(), isFalse);
  });

  test('restore reloads persisted samples in time order', () async {
    recorder.stored = [hr(10, 150), hr(0, 140)];
    await session.restore();

    expect(session.overlay(point, t0).heartRateBpm, 140);
    expect(
      session.overlay(point, t0.add(const Duration(seconds: 10))).heartRateBpm,
      150,
    );
  });

  test('restore is a no-op without a recorder or active session', () async {
    live.release();
    recorder.stored = [hr(0, 140)];
    await session.restore();
    expect(session.overlay(point, t0).heartRateBpm, isNull);
  });

  test('overlay ignores readings outside the freshness window', () async {
    session.startCapture('s1');
    session.onReading(hr(0, 140));
    await session.flush();

    expect(
      session.overlay(point, t0.add(const Duration(seconds: 60))).heartRateBpm,
      isNull,
    );
  });
}
