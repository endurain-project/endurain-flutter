import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/recorded_track_builders.dart';

void main() {
  group('ActivityRecordingState', () {
    test('copyWith updates state and keeps existing values', () {
      final startedAt = DateTime.utc(2026, 5, 30, 10);
      final state = ActivityRecordingState(
        status: ActivityRecordingStatus.recording,
        activityType: ActivityType.run,
        startedAt: startedAt,
      );

      final updated = state.copyWith(status: ActivityRecordingStatus.paused);

      expect(updated.status, ActivityRecordingStatus.paused);
      expect(updated.activityType, ActivityType.run);
      expect(updated.startedAt, startedAt);
      expect(updated.endedAt, isNull);
      expect(updated.elapsedDurationSeconds, 0);
      expect(updated.track.pointCount, 0);
    });

    test('copyWith shares the track when it is not replaced', () {
      final state = ActivityRecordingState(
        status: ActivityRecordingStatus.recording,
        track: trackOfPoints([_point()]),
      );

      final ticked = state.copyWith(elapsedDurationSeconds: 1);

      expect(identical(ticked.track, state.track), isTrue);

      final grown = state.appendTrackRuns([
        TrackRun([_point(latitude: 42)]),
      ]);
      expect(identical(grown.track, state.track), isFalse);
      expect(grown.track.pointCount, 2);
      expect(state.track.pointCount, 1);
    });

    test('appendTrackRuns grows the last segment and opens new ones', () {
      final state = ActivityRecordingState(
        status: ActivityRecordingStatus.recording,
        track: trackOf([
          [_point(latitude: 1)],
          [_point(latitude: 2)],
        ]),
      );

      final grown = state.appendTrackRuns([
        TrackRun([_point(latitude: 3), _point(latitude: 4)]),
        TrackRun([_point(latitude: 5)], startsNewSegment: true),
      ]);

      expect(grown.track.segmentCount, 3);
      expect(grown.track.pointCount, 5);
      expect(
        [
          for (final chunk in grown.track.route)
            [for (final c in chunk) c.latitude],
        ],
        [
          [1],
          [2, 3, 4],
          [5],
        ],
      );
      // The source state is an unchanged snapshot.
      expect(state.track.pointCount, 2);
      expect(identical(state.appendTrackRuns(const []), state), isTrue);
    });

    test('copyWith can update elapsed duration', () {
      final state = ActivityRecordingState(
        status: ActivityRecordingStatus.recording,
        elapsedDurationSeconds: 4,
      );

      final updated = state.copyWith(elapsedDurationSeconds: 5);

      expect(updated.elapsedDurationSeconds, 5);
    });

    test('the live speed is the average until there is a current speed', () {
      final started = ActivityRecordingState(
        status: ActivityRecordingStatus.recording,
      );
      expect(started.liveSpeedMetersPerSecond, isNull);

      final onePoint = started.appendTrackRuns([
        TrackRun([_point()]),
      ]);
      expect(onePoint.track.stats.currentSpeedMetersPerSecond, isNull);
      expect(onePoint.liveSpeedMetersPerSecond, 0);
    });

    group('live sensor values', () {
      ActivityRecordingState recordingWith(List<ActivityTrackPoint> points) =>
          ActivityRecordingState(
            status: ActivityRecordingStatus.recording,
            track: trackOfPoints(points),
          );

      test('are null, and no tile shows, without a reading', () {
        final state = recordingWith([_point()]);

        for (final kind in RecordedSensorKind.values) {
          expect(state.currentSensorValue(kind), isNull);
        }
        expect(state.hasPower, isFalse);
        expect(state.hasCadence, isFalse);
      });

      test('come from the newest point, across segments', () {
        final state = ActivityRecordingState(
          status: ActivityRecordingStatus.recording,
          track: trackOf([
            [_point(heartRate: 100, power: 200, cadence: 80)],
            [_point(heartRate: 160, power: 300, cadence: 90)],
          ]),
        );

        expect(state.currentHeartRateBpm, 160);
        expect(state.currentPowerWatts, 300);
        expect(state.currentCadenceRpm, 90);
      });

      test('treat a zero heart rate as no reading, but not a zero power or '
          'cadence', () {
        final fromPoint = recordingWith([
          _point(heartRate: 0, power: 0, cadence: 0),
        ]);
        final streamed = recordingWith([])
            .withCurrentSensorValue(RecordedSensorKind.heartRate, 0)
            .withCurrentSensorValue(RecordedSensorKind.power, 0)
            .withCurrentSensorValue(RecordedSensorKind.cadence, 0);

        for (final state in [fromPoint, streamed]) {
          expect(state.currentHeartRateBpm, isNull);
          expect(state.currentPowerWatts, 0);
          expect(state.currentCadenceRpm, 0);
        }
      });

      test('prefer a streamed reading, and let no point bring it back once it '
          'timed out', () {
        final streamed = recordingWith([_point()])
            .withCurrentSensorValue(RecordedSensorKind.heartRate, 150);
        expect(streamed.currentHeartRateBpm, 150);

        final later = streamed
            .copyWith(elapsedDurationSeconds: 10)
            .appendTrackRuns([
              TrackRun([_point(heartRate: 150, power: 200)]),
            ]);
        expect(later.currentHeartRateBpm, isNull);
        // No power was streamed, so the point still supplies it.
        expect(later.currentPowerWatts, 200);
      });

      test('time out when no point arrives', () {
        final state = recordingWith([_point(heartRate: 140)]);

        expect(
          state.copyWith(elapsedDurationSeconds: 9).currentHeartRateBpm,
          140,
        );
        expect(
          state.copyWith(elapsedDurationSeconds: 10).currentHeartRateBpm,
          isNull,
        );
      });

      test('clear while paused and stay once the recording is over', () {
        final state = recordingWith([_point(power: 200)])
            .withCurrentSensorValue(RecordedSensorKind.heartRate, 150);

        final paused = state.copyWith(status: ActivityRecordingStatus.paused);
        expect(paused.currentHeartRateBpm, isNull);
        expect(paused.currentPowerWatts, isNull);
        expect(paused.hasPower, isTrue);

        final completed = state.copyWith(
          status: ActivityRecordingStatus.completed,
          elapsedDurationSeconds: 60,
        );
        expect(completed.currentHeartRateBpm, 150);
        expect(completed.currentPowerWatts, 200);
      });

      test('do not come back, nor does the speed, when a new segment starts '
          'after a pause', () {
        final state = recordingWith([_point(power: 200)])
            .withCurrentSensorValue(RecordedSensorKind.cadence, 88);

        final resumed = state.startNewSegment();

        expect(resumed.currentPowerWatts, isNull);
        expect(resumed.currentCadenceRpm, isNull);
        expect(resumed.liveSpeedMetersPerSecond, isNull);
        expect(resumed.hasPower, isTrue);
        expect(resumed.hasCadence, isTrue);
      });

      test('time out from the moment a held reading arrived', () {
        final state = recordingWith([])
            .copyWith(elapsedDurationSeconds: 20)
            .withCurrentSensorValue(
              RecordedSensorKind.heartRate,
              150,
              const Duration(seconds: 7),
            );

        expect(
          state.copyWith(elapsedDurationSeconds: 22).currentHeartRateBpm,
          150,
        );
        expect(
          state.copyWith(elapsedDurationSeconds: 23).currentHeartRateBpm,
          isNull,
        );
      });

      test('keep the state when a reading repeats within a second', () {
        final state = recordingWith([_point()])
            .withCurrentSensorValue(RecordedSensorKind.heartRate, 150);

        expect(
          state.withCurrentSensorValue(RecordedSensorKind.heartRate, 150),
          same(state),
        );
      });
    });

    test('copyWith can clear nullable fields', () {
      final state = ActivityRecordingState(
        activityType: ActivityType.ride,
        startedAt: DateTime.utc(2026),
        endedAt: DateTime.utc(2026, 5, 30),
        lastError: ActivityRecordingError.localSaveFailed,
      );

      final updated = state.copyWith(
        activityType: null,
        startedAt: null,
        endedAt: null,
        lastError: null,
      );

      expect(updated.activityType, isNull);
      expect(updated.startedAt, isNull);
      expect(updated.endedAt, isNull);
      expect(updated.lastError, isNull);
    });

    test('tells one occurrence of an error from the next', () {
      const error = ActivityRecordingError.locationServiceDisabled;
      final first = ActivityRecordingState(lastError: error);

      expect(first.errorOccurrence, isNotNull);
      expect(
        first.copyWith(elapsedDurationSeconds: 5).errorOccurrence,
        same(first.errorOccurrence),
      );
      expect(
        first.copyWith(lastError: error).errorOccurrence,
        isNot(same(first.errorOccurrence)),
      );
      expect(first.copyWith(lastError: null).errorOccurrence, isNull);
      expect(ActivityRecordingState().errorOccurrence, isNull);
    });

    test('does not expose a mutable route', () {
      final state = ActivityRecordingState(track: trackOfPoints([_point()]));

      expect(state.track.route.clear, throwsUnsupportedError);
      expect(
        () => state.track.route.single.add(state.track.route.single.first),
        throwsUnsupportedError,
      );
    });

    test('supports completed state without points', () {
      final state = ActivityRecordingState(
        status: ActivityRecordingStatus.completed,
        startedAt: DateTime.utc(2026),
        endedAt: DateTime.utc(2026, 5, 30),
      );

      expect(state.status, ActivityRecordingStatus.completed);
      expect(state.track.pointCount, 0);
    });

    test('startNewSegment preserves pause and resume boundaries', () {
      final firstPoint = _point(latitude: 41);
      final secondPoint = _point(latitude: 42);
      final state = ActivityRecordingState()
          .startNewSegment()
          .appendTrackRuns([
            TrackRun([firstPoint]),
          ])
          .startNewSegment()
          .appendTrackRuns([
            TrackRun([secondPoint]),
          ]);

      expect(state.track.pointCount, 2);
      expect(state.track.segmentCount, 2);
      expect(state.track.firstPoint, same(firstPoint));
      expect(state.track.lastPoint, same(secondPoint));
      expect(state.track.route, hasLength(2));
    });
  });
}

ActivityTrackPoint _point({
  double latitude = 41,
  int? heartRate,
  int? power,
  int? cadence,
}) {
  return ActivityTrackPoint(
    latitude: latitude,
    longitude: -8,
    timestamp: DateTime.utc(2026),
    heartRateBpm: heartRate,
    powerWatts: power,
    cadenceRpm: cadence,
  );
}
