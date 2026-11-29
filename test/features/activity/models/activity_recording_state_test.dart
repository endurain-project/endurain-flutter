import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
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

ActivityTrackPoint _point({double latitude = 41}) {
  return ActivityTrackPoint(
    latitude: latitude,
    longitude: -8,
    timestamp: DateTime.utc(2026),
  );
}
