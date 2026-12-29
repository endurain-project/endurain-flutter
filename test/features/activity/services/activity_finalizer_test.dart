import 'dart:io';
import 'dart:math' as math;

import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_finalizer.dart';
import 'package:endurain/features/activity/services/local_activity_summary_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/local_activity_listing.dart';
import '../../../helpers/recorded_track_builders.dart';
import '../../../helpers/server_track_metrics_vectors.dart';
import '../../../helpers/sqlite_local_activity_repository.dart';

void main() {
  late Directory directory;
  late LocalActivityRepository repository;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('endurain_finalizer_');
    repository = createTestLocalActivityRepository(directory);
  });

  tearDown(() async {
    if (directory.existsSync()) {
      await directory.delete(recursive: true);
    }
  });

  List<ActivityTrackPoint> points(int count) {
    final start = DateTime.utc(2026, 6, 3, 9);
    return [
      for (var i = 0; i < count; i++)
        ActivityTrackPoint(
          latitude: 41 + i * 0.0001,
          longitude: -8,
          timestamp: start.add(Duration(seconds: i)),
        ),
    ];
  }

  ActivityRecordingState completedState(List<ActivityTrackPoint> points) {
    final start = DateTime.utc(2026, 6, 3, 9);
    return ActivityRecordingState(
      status: ActivityRecordingStatus.completed,
      activityType: ActivityType.run,
      startedAt: start,
      endedAt: start.add(Duration(seconds: points.length)),
      elapsedDurationSeconds: points.length,
      track: trackOfPoints(points, activityType: ActivityType.run),
    );
  }

  /// [points] as pages of [pageSize], as a recorder store yields them.
  Stream<List<TrackRun>> pagesOf(
    List<ActivityTrackPoint> points, {
    int pageSize = 3,
  }) => Stream.fromIterable([
    for (var i = 0; i < points.length; i += pageSize)
      [TrackRun(points.sublist(i, math.min(points.length, i + pageSize)))],
  ]);

  ActivityFinalizer finalizer() => ActivityFinalizer(
    repository: repository,
    summaryBuilder: const LocalActivitySummaryBuilder(),
    now: () => DateTime.utc(2026, 6, 3, 10),
  );

  test('finalize stores the GPX and a pending record', () async {
    final track = points(5);
    final record = await finalizer().finalize(
      state: completedState(track),
      pages: pagesOf(track),
      id: 'a1',
      connectionOrigin: 'https://example.test',
      connectionProfileId: 'p1',
    );

    expect(record.uploadStatus, LocalActivityUploadStatus.pending);
    expect(record.pointCount, 5);
    expect(record.connectionOrigin, 'https://example.test');
    expect(record.createdAt, DateTime.utc(2026, 6, 3, 10));
    expect(await repository.get('a1'), isNotNull);
    final gpx = await repository.readActivityFileContents(record);
    expect(RegExp('<trkpt').allMatches(gpx), hasLength(5));
    expect(gpx, endsWith('</gpx>\n'));
  });

  test('finalize stores the laps of the recording with it', () async {
    final track = points(10);
    final mark = RecordingLapMark(
      at: DateTime.utc(2026, 6, 3, 9, 0, 4),
      elapsedSeconds: 4,
    );
    // As the recorder rebuilds it on Stop: the stored points read with the
    // lap times known.
    final state = completedState(track).copyWith(
      laps: [mark],
      track: RecordedTrack(
        activityType: ActivityType.run,
        lapTimes: [mark.at],
      ).append([TrackRun(track)]),
    );
    final distanceAtMark = trackOfPoints(
      track.sublist(0, 4),
      activityType: ActivityType.run,
    ).stats.distanceMeters;

    await finalizer().finalize(state: state, pages: pagesOf(track), id: 'a1');

    final laps = await repository.getLaps('a1');
    expect([for (final lap in laps) lap.durationSeconds], [4, 6]);
    expect(laps.first.distanceMeters, closeTo(distanceAtMark, 1e-9));
    expect(laps.last.startedAt, mark.at);
  });

  test('finalize stores the pauses of the recording with it', () async {
    final track = points(10);
    final pause = (
      start: DateTime.utc(2026, 6, 3, 9, 0, 4),
      end: DateTime.utc(2026, 6, 3, 9, 0, 6),
    );

    await finalizer().finalize(
      state: completedState(track).copyWith(pauses: [pause]),
      pages: pagesOf(track),
      id: 'a1',
    );
    await finalizer().finalize(
      state: completedState(track),
      pages: pagesOf(track),
      id: 'unknown',
    );

    expect((await repository.get('a1'))?.pauses, [pause]);
    expect((await repository.get('unknown'))?.pauses, isNull);
  });

  test('finalize stores no laps for a recording without a press', () async {
    final track = points(5);

    await finalizer().finalize(
      state: completedState(track),
      pages: pagesOf(track),
      id: 'a1',
    );

    expect(await repository.getLaps('a1'), isEmpty);
  });

  group('finalizeWithoutRoute', () {
    final start = DateTime.utc(2026, 6, 3, 9);
    ActivityRecordingState routeless({DateTime? endedAt}) =>
        ActivityRecordingState(
          status: ActivityRecordingStatus.completed,
          activityType: ActivityType.run,
          startedAt: start,
          endedAt: endedAt ?? start.add(const Duration(seconds: 60)),
          elapsedDurationSeconds: 50,
          track: trackOfPoints(const [], activityType: ActivityType.run),
        );

    DateTime at(int seconds) => start.add(Duration(seconds: seconds));

    List<TcxTrackPoint> segment(List<(int, int)> readings) => [
      for (final (seconds, bpm) in readings)
        TcxTrackPoint(
          time: start.add(Duration(seconds: seconds)),
          heartRate: bpm,
        ),
    ];

    test('stores a TCX file and a pending record', () async {
      final record = await finalizer().finalizeWithoutRoute(
        state: routeless().copyWith(pauses: [(start: at(25), end: at(35))]),
        heartRate: segment([(10, 100), (20, 120), (30, 130), (40, 140)]),
        distanceMeters: 150.4,
        id: 'indoor',
        connectionOrigin: 'https://example.test',
      );

      expect(record.uploadStatus, LocalActivityUploadStatus.pending);
      expect(record.activityFileName, endsWith('.tcx'));
      expect(record.pointCount, 0);
      expect(record.distanceMeters, 150);
      expect(record.movingDurationSeconds, 50);
      expect(record.elapsedDurationSeconds, 60);
      expect(record.averageHeartRateBpm, 126);
      expect(record.pauses, [(start: at(25), end: at(35))]);
      expect(record.endedAt, start.add(const Duration(seconds: 60)));
      expect(record.connectionOrigin, 'https://example.test');
      expect(await repository.get('indoor'), isNotNull);
      final tcx = await repository.readActivityFileContents(record);
      expect('<Track>'.allMatches(tcx), hasLength(2));
      expect(tcx, contains('<Value>140</Value>'));
      expect(tcx, isNot(contains('<Value>130</Value>')));
      expect(tcx, contains('<TotalTimeSeconds>50</TotalTimeSeconds>'));
    });

    test(
      'clamps, merges and drops empty pauses into the active spans',
      () async {
        final record = await finalizer().finalizeWithoutRoute(
          state: routeless().copyWith(
            pauses: [
              (start: at(40), end: at(50)),
              (start: at(-10), end: at(5)),
              (start: at(45), end: at(55)),
              (start: at(20), end: at(20)),
              (start: at(58), end: at(80)),
            ],
          ),
          heartRate: const [],
          id: 'pauses',
        );

        final tcx = await repository.readActivityFileContents(record);
        // Active 5-40 and 55-58 of 0-60.
        expect('<Track>'.allMatches(tcx), hasLength(2));
        for (final second in ['05', '40', '55', '58']) {
          expect(tcx, contains('<Time>2026-06-03T09:00:$second.000Z</Time>'));
        }
        expect('<Trackpoint>'.allMatches(tcx), hasLength(4));
      },
    );

    test('writes the lap values the metrics hold', () async {
      final record = await finalizer().finalizeWithoutRoute(
        state: routeless().copyWith(elapsedDurationSeconds: 1800),
        heartRate: const [],
        distanceMeters: 5013.46,
        id: 'rounded',
      );

      final tcx = await repository.readActivityFileContents(record);
      expect(tcx, contains('<DistanceMeters>5013.5</DistanceMeters>'));
      expect(record.distanceMeters, 5014);
    });

    test('spans the activity when there are no readings', () async {
      final record = await finalizer().finalizeWithoutRoute(
        state: routeless(),
        heartRate: const [],
        id: 'bare',
      );

      expect(record.distanceMeters, 0);
      final tcx = await repository.readActivityFileContents(record);
      expect('<Trackpoint>'.allMatches(tcx), hasLength(2));
    });

    group('with laps', () {
      RecordingLapMark mark(int seconds, {double? meters}) => RecordingLapMark(
        at: at(seconds),
        elapsedSeconds: seconds,
        distanceMeters: meters,
      );

      test('stores the laps with the marks distances', () async {
        final record = await finalizer().finalizeWithoutRoute(
          state: routeless().copyWith(
            laps: [mark(20, meters: 41.5), mark(40)],
            elapsedDurationSeconds: 55,
          ),
          heartRate: const [],
          distanceMeters: 120.6,
          id: 'laps',
        );

        final laps = await repository.getLaps('laps');
        expect([for (final lap in laps) lap.durationSeconds], [20, 20, 15]);
        expect(
          [for (final lap in laps) lap.distanceMeters],
          [41.5, 0, closeTo(79.1, 1e-9)],
        );
        expect(laps[1].startedAt, at(20));
        expect(record.distanceMeters, 121);
      });

      test('never gives a lap a negative distance', () async {
        await finalizer().finalizeWithoutRoute(
          state: routeless().copyWith(
            laps: [mark(20, meters: 100)],
            elapsedDurationSeconds: 50,
          ),
          heartRate: const [],
          distanceMeters: 80,
          id: 'short',
        );

        final laps = await repository.getLaps('short');
        expect([for (final lap in laps) lap.distanceMeters], [100, 0]);
      });

      test('writes one TCX lap each, the tracks split at the marks', () async {
        final record = await finalizer().finalizeWithoutRoute(
          state: routeless().copyWith(
            laps: [mark(20, meters: 41.5), mark(40)],
            elapsedDurationSeconds: 55,
            pauses: [(start: at(35), end: at(45))],
          ),
          heartRate: segment([(10, 100), (30, 130), (50, 150)]),
          distanceMeters: 120.6,
          id: 'tcx',
        );

        final tcx = await repository.readActivityFileContents(record);
        expect('<Lap '.allMatches(tcx), hasLength(3));
        expect(tcx, contains('<Lap StartTime="2026-06-03T09:00:20.000Z">'));
        expect(tcx, contains('<TotalTimeSeconds>20</TotalTimeSeconds>'));
        expect(tcx, contains('<DistanceMeters>41.5</DistanceMeters>'));
        expect(tcx, contains('<DistanceMeters>79.1</DistanceMeters>'));
        // Lap 1 0-20, lap 2 20-35 (active until the pause), lap 3 45-60.
        expect('<Track>'.allMatches(tcx), hasLength(3));
        for (final bpm in [100, 130, 150]) {
          expect('<Value>$bpm</Value>'.allMatches(tcx), hasLength(1));
        }
      });

      test('writes a lap inside a pause without a track', () async {
        final record = await finalizer().finalizeWithoutRoute(
          state: routeless().copyWith(
            laps: [mark(20), mark(30)],
            elapsedDurationSeconds: 30,
            pauses: [(start: at(20), end: at(30))],
          ),
          heartRate: const [],
          id: 'gap',
        );

        final tcx = await repository.readActivityFileContents(record);
        expect('<Lap '.allMatches(tcx), hasLength(3));
        expect('<Track>'.allMatches(tcx), hasLength(2));
      });
    });

    test('queues the recording for Health unless it is in Health', () async {
      final queued = <String>[];
      final finalizer = ActivityFinalizer(
        repository: repository,
        summaryBuilder: const LocalActivitySummaryBuilder(),
        queueHealthSave: (record) async => queued.add(record.id),
      );

      await finalizer.finalizeWithoutRoute(
        state: routeless(),
        heartRate: const [],
        id: 'phone',
      );
      await finalizer.finalizeWithoutRoute(
        state: routeless(),
        heartRate: const [],
        id: 'in-health',
        saveToHealth: false,
      );

      expect(queued, ['phone']);
    });
  });

  test('queues a stored recording for Health', () async {
    final queued = <String>[];
    final track = points(3);
    final finalizer = ActivityFinalizer(
      repository: repository,
      summaryBuilder: const LocalActivitySummaryBuilder(),
      queueHealthSave: (record) async => queued.add(record.id),
    );

    await finalizer.finalize(
      state: completedState(track),
      pages: pagesOf(track),
      id: 'phone',
    );
    await finalizer.finalize(
      state: completedState(track),
      pages: pagesOf(track),
      id: 'in-health',
      saveToHealth: false,
    );

    expect(queued, ['phone']);
  });

  test('writes the same GPX however the points are paged', () async {
    final track = points(40);
    final state = completedState(track);

    final single = await finalizer().writeGpx(
      state: state,
      pages: pagesOf(track, pageSize: 40),
      id: 'single',
    );
    final paged = await finalizer().writeGpx(
      state: state,
      pages: pagesOf(track, pageSize: 7),
      id: 'paged',
    );

    String contents(String fileName) => directory
        .listSync(recursive: true)
        .whereType<File>()
        .singleWhere((file) => file.path.endsWith('/$fileName'))
        .readAsStringSync();
    expect(contents(paged.fileName), contents(single.fileName));
    expect(
      RegExp('<trkpt').allMatches(contents(paged.fileName)),
      hasLength(40),
    );
  });

  test('stores the metrics the server computes from the GPX', () async {
    final vector = ServerTrackMetricsVector.load().singleWhere(
      (vector) => vector.name == 'run standing at a light in the middle',
    );
    final track = vector.segments.single;

    await finalizer().finalize(
      state: completedState(track),
      pages: pagesOf(track),
      id: 'a1',
    );

    vector.expectRecordMatches((await repository.get('a1'))!);
  });

  test('leaves no GPX behind when the points cannot be read', () async {
    final failing = Stream<List<TrackRun>>.error(StateError('store'));

    await expectLater(
      finalizer().writeGpx(
        state: completedState(points(3)),
        pages: failing,
        id: 'broken',
      ),
      throwsStateError,
    );

    final files = directory
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => file.path)
        .where((path) => path.contains('broken'));
    expect(files, isEmpty);
  });
}
