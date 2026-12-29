import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_events.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/services/live_recording_session.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/recording_diagnostics.dart';

void main() {
  final startedAt = DateTime.utc(2026, 6, 3, 9);
  late DateTime now;
  late RecordingDiagnostics diagnostics;
  late LiveRecordingSession session;

  setUp(() {
    now = startedAt;
    diagnostics = RecordingDiagnostics();
    session = LiveRecordingSession(now: () => now, diagnostics: diagnostics);
  });

  void record() {
    session
      ..adopt(
        id: 's1',
        connectionOrigin: 'https://example.test',
        connectionProfileId: 'profile-1',
      )
      ..clock.beginSegment(startedAt)
      ..emit(ActivityRecordingState(status: ActivityRecordingStatus.recording));
  }

  group('LiveRecordingSession', () {
    test('forgets everything about the session it releases', () {
      record();
      expect(session.id, 's1');
      expect(session.connectionOrigin, 'https://example.test');
      expect(session.connectionProfileId, 'profile-1');

      session.release();

      expect(session.id, isNull);
      expect(session.connectionOrigin, isNull);
      expect(session.connectionProfileId, isNull);
    });

    test('work of another session, or after disposal, is not current', () {
      record();
      expect(session.isCurrent('s1'), isTrue);
      expect(session.isCurrent('s0'), isFalse);

      session.dispose();

      expect(session.isCurrent('s1'), isFalse);
    });

    test('a failure keeps the time recorded and says why', () {
      record();
      now = startedAt.add(const Duration(seconds: 90));

      session.failWith(
        StateError('disk full'),
        StackTrace.empty,
        ActivityRecordingError.localSaveFailed,
      );
      now = startedAt.add(const Duration(seconds: 300));

      expect(session.state.status, ActivityRecordingStatus.failed);
      expect(session.state.lastError, ActivityRecordingError.localSaveFailed);
      expect(session.state.elapsedDurationSeconds, 90);
      expect(session.clock.currentSeconds, 90);
      expect(session.id, 's1');
      expect(diagnostics.errors.single, isA<StateError>());
      expect(diagnostics.single(DiagnosticsEvents.activityFailed), {
        'reason': 'localSaveFailed',
        'pointCount': 0,
      });
    });

    test('one failure reported twice is one occurrence of its error', () {
      record();
      session.fail(ActivityRecordingError.localSaveFailed);
      final first = session.state.errorOccurrence;

      session.fail(ActivityRecordingError.localSaveFailed);
      expect(session.state.errorOccurrence, same(first));

      record();
      session.fail(ActivityRecordingError.localSaveFailed);
      expect(session.state.errorOccurrence, isNot(same(first)));
    });

    test('shows a sensor reading only while recording', () {
      void read(int bpm) => session.showSensorReading(
        RecordedSensorSample(
          kind: RecordedSensorKind.heartRate,
          timestamp: startedAt,
          value: bpm,
        ),
        Duration.zero,
      );
      record();
      read(140);
      expect(session.state.currentHeartRateBpm, 140);

      session.emit(
        session.state.copyWith(status: ActivityRecordingStatus.paused),
      );
      final paused = session.state;
      read(150);

      expect(session.state, same(paused));
    });

    test('the elapsed time runs only while recording', () {
      fakeAsync((async) {
        final states = <ActivityRecordingState>[];
        final subscription = session.states.listen(states.add);
        record();
        session.startTicker();
        async.flushMicrotasks();
        states.clear();

        now = startedAt.add(const Duration(seconds: 1));
        async.elapse(const Duration(seconds: 1));
        expect(states.map((state) => state.elapsedDurationSeconds), [1]);

        session.emit(
          session.state.copyWith(status: ActivityRecordingStatus.paused),
        );
        now = startedAt.add(const Duration(seconds: 2));
        async.elapse(const Duration(seconds: 1));
        expect(session.state.elapsedDurationSeconds, 1);

        session.dispose();
        expect(async.periodicTimerCount, 0);
        unawaited(subscription.cancel());
      });
    });
  });
}
