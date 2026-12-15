import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/health/services/health_workout_save_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2026, 6, 3, 9);

  LocalActivityRecord record({double distanceMeters = 1234}) =>
      LocalActivityRecord(
        id: 'local-1',
        activityType: ActivityType.ride,
        startedAt: start,
        endedAt: start.add(const Duration(minutes: 30)),
        elapsedDurationSeconds: 1500,
        distanceMeters: distanceMeters,
        pointCount: 3,
        activityFileName: 'local-1.gpx',
        uploadStatus: LocalActivityUploadStatus.pending,
        createdAt: start,
        updatedAt: start,
      );

  GpxTrackPoint point(int minute, {int? heartRate}) => GpxTrackPoint(
    latitude: 41,
    longitude: -8,
    time: start.add(Duration(minutes: minute)),
    heartRate: heartRate,
  );

  test('builds the workout of a recording', () {
    final save = const HealthWorkoutSaveBuilder().build(
      record: record(),
      segments: [
        [point(0, heartRate: 120), point(10)],
        [point(15, heartRate: 0), point(20, heartRate: 140)],
        [point(29)],
      ],
    );

    expect(save.id, 'local-1');
    expect(save.activityType, 'ride');
    expect(save.start, start);
    expect(save.end, start.add(const Duration(minutes: 30)));
    expect(save.distanceMeters, 1234);
    expect(save.route, hasLength(5));
    expect(
      [for (final pause in save.pauses) (pause.start, pause.end)],
      [
        (
          start.add(const Duration(minutes: 10)),
          start.add(const Duration(minutes: 15)),
        ),
        (
          start.add(const Duration(minutes: 20)),
          start.add(const Duration(minutes: 29)),
        ),
      ],
    );
    expect([for (final sample in save.heartRate) sample.bpm], [120, 140]);
    expect(save.withoutHeartRate().heartRate, isEmpty);
    expect(save.withoutHeartRate().route, hasLength(5));
  });

  test('leaves out a zero distance', () {
    final save = const HealthWorkoutSaveBuilder().build(
      record: record(distanceMeters: 0),
      segments: [
        [point(0)],
      ],
    );

    expect(save.distanceMeters, isNull);
    expect(save.pauses, isEmpty);
  });

  group('buildWithoutRoute', () {
    TcxTrackPoint tcxPoint(int minute, {int? heartRate}) => TcxTrackPoint(
      time: start.add(Duration(minutes: minute)),
      heartRate: heartRate,
    );

    test('builds a workout without a route from the TCX tracks', () {
      final save = const HealthWorkoutSaveBuilder().buildWithoutRoute(
        record: record(),
        tracks: [
          [tcxPoint(0, heartRate: 120), tcxPoint(10)],
          [tcxPoint(15, heartRate: 0), tcxPoint(20, heartRate: 140)],
          [tcxPoint(29)],
        ],
      );

      expect(save.id, 'local-1');
      expect(save.activityType, 'ride');
      expect(save.start, start);
      expect(save.end, start.add(const Duration(minutes: 30)));
      expect(save.distanceMeters, 1234);
      expect(save.route, isEmpty);
      expect([for (final sample in save.heartRate) sample.bpm], [120, 140]);
      expect(
        [for (final pause in save.pauses) (pause.start, pause.end)],
        [
          (
            start.add(const Duration(minutes: 10)),
            start.add(const Duration(minutes: 15)),
          ),
          (
            start.add(const Duration(minutes: 20)),
            start.add(const Duration(minutes: 29)),
          ),
        ],
      );
    });

    test('takes the pauses from tracks built from spans', () {
      final tracks = tcxTracksSpanning(
        spans: [
          (start: start, end: start.add(const Duration(minutes: 10))),
          (
            start: start.add(const Duration(minutes: 12)),
            end: start.add(const Duration(minutes: 14)),
          ),
          (
            start: start.add(const Duration(minutes: 20)),
            end: start.add(const Duration(minutes: 30)),
          ),
        ],
        readings: [tcxPoint(5, heartRate: 120), tcxPoint(25, heartRate: 140)],
      );

      final save = const HealthWorkoutSaveBuilder().buildWithoutRoute(
        record: record(),
        tracks: tracks,
      );

      expect(
        [for (final pause in save.pauses) (pause.start, pause.end)],
        [
          (
            start.add(const Duration(minutes: 10)),
            start.add(const Duration(minutes: 12)),
          ),
          (
            start.add(const Duration(minutes: 14)),
            start.add(const Duration(minutes: 20)),
          ),
        ],
      );
      expect([for (final sample in save.heartRate) sample.bpm], [120, 140]);
    });

    test('leaves out a zero distance', () {
      final save = const HealthWorkoutSaveBuilder().buildWithoutRoute(
        record: record(distanceMeters: 0),
        tracks: [
          [tcxPoint(0)],
        ],
      );

      expect(save.distanceMeters, isNull);
      expect(save.pauses, isEmpty);
    });
  });
}
