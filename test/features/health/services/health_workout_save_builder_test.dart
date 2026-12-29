import 'dart:async';
import 'dart:io';

import 'package:endurain/core/models/time_span.dart';
import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';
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

  test('takes the pauses stored with the recording, not the gaps', () {
    DateTime at(int minute) => start.add(Duration(minutes: minute));
    List<(DateTime, DateTime)> pausesOf(List<TimeSpan> stored) {
      final save = const HealthWorkoutSaveBuilder().build(
        record: record().copyWith(pauses: stored),
        // The GPS was lost between 10 and 15.
        segments: [
          [point(0), point(10)],
          [point(15), point(29)],
        ],
      );
      return [for (final pause in save.pauses) (pause.start, pause.end)];
    }

    expect(pausesOf(const []), isEmpty);
    expect(pausesOf([(start: at(18), end: at(20))]), [(at(18), at(20))]);
    // Health refuses a pause outside the workout, and two that overlap.
    expect(
      pausesOf([
        (start: at(-5), end: at(2)),
        (start: at(1), end: at(4)),
        (start: at(3), end: at(4)),
        (start: at(28), end: at(35)),
        (start: at(31), end: at(32)),
      ]),
      [(at(0), at(2)), (at(2), at(4)), (at(28), at(30))],
    );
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

  group('buildFromFile', () {
    late Directory directory;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('health_save_builder');
    });

    tearDown(() => directory.delete(recursive: true));

    /// Builds the workout of a file named [name] holding [contents], and
    /// expects the calling isolate, which draws the UI, not to open it.
    Future<HealthWorkoutSave> buildInBackground(
      String name,
      String contents,
    ) async {
      final path = '${directory.path}/$name';
      await File(path).writeAsString(contents);
      final opened = <String>[];
      final save = await IOOverrides.runZoned(
        () => const HealthWorkoutSaveBuilder().buildFromFile(
          record: record().copyWith(activityFileName: name),
          path: path,
        ),
        createFile: (path) {
          opened.add(path);
          return Zone.root.run(() => File(path));
        },
      );
      expect(opened, isEmpty);
      return save;
    }

    test('reads a GPX file off the calling isolate', () async {
      final save = await buildInBackground(
        'local-1.gpx',
        buildGpxDocument(
          name: 'ride',
          type: 'ride',
          segments: [
            [
              GpxTrackPoint(
                latitude: 41.1,
                longitude: -8.6,
                time: start,
                elevationMeters: 12.5,
                heartRate: 120,
              ),
              point(10),
            ],
            [],
            [point(15, heartRate: 140)],
          ],
        ),
      );

      expect(save.id, 'local-1');
      expect(save.route, hasLength(3));
      final first = save.route.first;
      expect(first.latitude, 41.1);
      expect(first.longitude, -8.6);
      expect(first.time, start);
      expect(first.time.isUtc, isTrue);
      expect(first.elevationMeters, 12.5);
      expect(
        [for (final pause in save.pauses) (pause.start, pause.end)],
        [
          (
            start.add(const Duration(minutes: 10)),
            start.add(const Duration(minutes: 15)),
          ),
        ],
      );
      expect([for (final sample in save.heartRate) sample.bpm], [120, 140]);
    });

    test('reads a TCX file off the calling isolate', () async {
      final save = await buildInBackground(
        'local-1.tcx',
        buildTcxDocument(
          sport: TcxSport.biking,
          startedAt: start,
          totalTimeSeconds: 600,
          distanceMeters: 0,
          tracks: [
            [TcxTrackPoint(time: start, heartRate: 120)],
            [
              TcxTrackPoint(
                time: start.add(const Duration(minutes: 5)),
                heartRate: 140,
              ),
            ],
          ],
        ),
      );

      expect(save.route, isEmpty);
      expect(save.pauses, hasLength(1));
      expect([for (final sample in save.heartRate) sample.bpm], [120, 140]);
    });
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
