import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final startedAt = DateTime.utc(2026, 3, 1, 10);
  final marks = [
    RecordingLapMark(
      at: startedAt.add(const Duration(minutes: 2)),
      elapsedSeconds: 120,
    ),
    RecordingLapMark(
      at: startedAt.add(const Duration(minutes: 6)),
      elapsedSeconds: 300,
    ),
  ];

  group('RecordingLap.fromMarks', () {
    test('no mark is no laps', () {
      expect(
        RecordingLap.fromMarks(
          startedAt: startedAt,
          marks: const [],
          markDistances: const [],
          totalSeconds: 600,
          totalDistanceMeters: 2000,
        ),
        isEmpty,
      );
    });

    test('each mark closes a lap and the last one runs to the end', () {
      final laps = RecordingLap.fromMarks(
        startedAt: startedAt,
        marks: marks,
        markDistances: const [600, 1600],
        totalSeconds: 420,
        totalDistanceMeters: 2000,
      );

      expect([for (final lap in laps) lap.number], [1, 2, 3]);
      expect(
        [for (final lap in laps) lap.startedAt],
        [startedAt, marks[0].at, marks[1].at],
      );
      expect([for (final lap in laps) lap.durationSeconds], [120, 180, 120]);
      expect([for (final lap in laps) lap.distanceMeters], [600, 1000, 400]);
      expect(laps[0].averageSpeedMetersPerSecond, 5);
    });

    test('a lap without moving time has no average speed', () {
      final laps = RecordingLap.fromMarks(
        startedAt: startedAt,
        marks: marks,
        markDistances: const [600, 1600],
        totalSeconds: 300,
        totalDistanceMeters: 1600,
      );

      expect(laps.last.durationSeconds, 0);
      expect(laps.last.distanceMeters, 0);
      expect(laps.last.averageSpeedMetersPerSecond, isNull);
    });
  });

  group('RecordingLapMark', () {
    test('round-trips through JSON', () {
      expect(RecordingLapMark.listFromJson([marks[0].toJson()]), [marks[0]]);
    });
  });

  group('ActivityRecordingState laps', () {
    test('withLap adds the mark and recordingLaps follows it', () {
      final state = ActivityRecordingState(
        startedAt: startedAt,
        elapsedDurationSeconds: 200,
      ).withLap(marks[0]);

      expect(state.laps, [marks[0]]);
      final laps = state.recordingLaps;
      expect(laps, hasLength(2));
      expect(laps.last.number, 2);
      expect(laps.last.durationSeconds, 80);
    });

    test('a state that has not started has no laps', () {
      expect(ActivityRecordingState(laps: [marks[0]]).recordingLaps, isEmpty);
    });
  });
}
