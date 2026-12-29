import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/recorded_track_reader.dart';
import 'package:endurain/features/watch/models/watch_session_handoff.dart';
import 'package:endurain/features/watch/repositories/watch_ingestion_ledger.dart';
import 'package:endurain/features/watch/services/watch_session_ingestion_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/local_activity_listing.dart';
import '../../../helpers/recording_controller_factory.dart';
import '../../../helpers/sqlite_local_activity_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory supportDirectory;
  late LocalActivityRepository repository;
  late WatchIngestionLedger ledger;
  late WatchSessionIngestionService service;

  WatchSessionHandoff buildHandoff({
    String sessionId = 'watch_session_1',
    bool isComplete = true,
    WatchSource source = WatchSource.wearOs,
    int version = WatchSessionHandoff.currentPayloadVersion,
    List<Object?>? points,
    List<Object?>? heartRate,
    List<Object?>? pauses,
    double? distanceMeters,
    Map<String, Object?> sessionOverrides = const {},
    String? healthWorkoutId,
  }) {
    return WatchSessionHandoff.fromJson({
      'version': version,
      'source': source.name,
      'healthWorkoutId': ?healthWorkoutId,
      'heartRate': ?heartRate,
      'pauses': ?pauses,
      'distanceMeters': ?distanceMeters,
      'session': {
        'localSessionId': sessionId,
        'activityType': 'run',
        'status': isComplete ? 'completed' : 'recording',
        'startedAt': '2026-06-03T09:00:00.000Z',
        'endedAt': '2026-06-03T09:00:10.000Z',
        'elapsedDurationSeconds': 10,
        ...sessionOverrides,
      },
      'points':
          points ??
          [
            {
              't': '2026-06-03T09:00:00.000Z',
              'lat': 41.0,
              'lon': -8.0,
              'seg': 0,
              'hr': 120,
            },
            {
              't': '2026-06-03T09:00:05.000Z',
              'lat': 41.001,
              'lon': -8.0,
              'seg': 0,
            },
            {
              't': '2026-06-03T09:00:10.000Z',
              'lat': 41.002,
              'lon': -8.0,
              'seg': 1,
            },
          ],
    });
  }

  setUp(() async {
    supportDirectory = await Directory.systemTemp.createTemp('watch_ingest');
    repository = createTestLocalActivityRepository(supportDirectory);
    ledger = WatchIngestionLedger(preferences: FakePreferencesStore());
    service = WatchSessionIngestionService(
      repository: repository,
      ledger: ledger,
      finalizer: createTestFinalizer(
        repository,
        now: () => DateTime.utc(2026, 6, 3, 10),
      ),
      watchSavesToHealth: false,
    );
  });

  tearDown(() async {
    if (supportDirectory.existsSync()) {
      await supportDirectory.delete(recursive: true);
    }
  });

  test('persists a complete session as a pending local activity', () async {
    final result = await service.ingest(buildHandoff());

    expect(result.outcome, WatchIngestionOutcome.ingested);
    final stored = await repository.get(result.localActivityId!);
    expect(stored, isNotNull);
    expect(stored!.activityType, ActivityType.run);
    expect(stored.uploadStatus, LocalActivityUploadStatus.pending);
    expect(stored.pointCount, 3);
    expect(stored.elapsedDurationSeconds, 10);
    final gpx = await repository.readActivityFileContents(stored);
    // Two segments: the point in segment 1 must not be joined to segment 0.
    expect('<trkseg>'.allMatches(gpx), hasLength(2));
    expect(gpx, contains('<gpxtpx:hr>120</gpxtpx:hr>'));
  });

  /// The envelopes the watch builders write, from
  /// test/fixtures/watch_handoff_payload_vectors.json; the Wear OS
  /// (WatchHandoffBuilderTest) and Apple Watch (PhoneLinkTests.swift) tests
  /// build the same payloads from the same recordings.
  Map<String, dynamic> watchPayload(String name) {
    final vectors = jsonDecode(
      File('test/fixtures/watch_handoff_payload_vectors.json')
          .readAsStringSync(),
    ) as Map<String, dynamic>;
    final payload = (vectors['payloads'] as List)
        .cast<Map<String, dynamic>>()
        .singleWhere((payload) => payload['name'] == name);
    return payload['expected'] as Map<String, dynamic>;
  }

  test(
    'leaves a watch workout without an account to the next sign-in',
    () async {
      final handoff = WatchSessionHandoff.fromJson(
        watchPayload('Wear OS hike with a pause'),
      );

      final result = await service.ingest(handoff);

      final stored = await repository.get(result.localActivityId!);
      expect(stored!.connectionOrigin, isNull);
      expect(stored.connectionProfileId, isNull);
    },
  );

  test('ingests the envelope the Apple Watch app sends', () async {
    final handoff = WatchSessionHandoff.fromJson(
      watchPayload('Apple Watch ride with a pause'),
    );

    final result = await service.ingest(handoff);

    expect(result.outcome, WatchIngestionOutcome.ingested);
    expect(handoff.droppedPointCount, 0);
    expect(
      result.localActivityId,
      'watch_appleWatch_0B8E6C1A-5F2D-4E7B-8A9C-3D1E2F4A5B6C',
    );
    final stored = await repository.get(result.localActivityId!);
    expect(stored!.activityType, ActivityType.ride);
    expect(stored.elapsedDurationSeconds, 60);
    expect(stored.pointCount, 2);
    // The account the phone had signed in when the workout started.
    expect(stored.connectionOrigin, 'https://endurain.example.test');
    expect(
      stored.connectionProfileId,
      'https://endurain.example.test#0b7f1c2e-4d5a-4e6b-8c9d-1f2a3b4c5d6e',
    );
    expect(
      await ledger.containsHealthWorkout(
        '6F1C2B9E-2D4A-4C3B-9E1F-0A7B5C3D2E10',
      ),
      isTrue,
    );
    final gpx = await repository.readActivityFileContents(stored);
    expect('<trkseg>'.allMatches(gpx), hasLength(2));
    expect(gpx, contains('<gpxtpx:hr>151</gpxtpx:hr>'));
  });

  test('ingests the envelope the Wear OS app sends', () async {
    final handoff = WatchSessionHandoff.fromJson(
      watchPayload('Wear OS hike with a pause'),
    );

    final result = await service.ingest(handoff);

    expect(result.outcome, WatchIngestionOutcome.ingested);
    expect(handoff.source, WatchSource.wearOs);
    expect(handoff.healthWorkoutId, isNull);
    expect(handoff.droppedPointCount, 0);
    expect(
      result.localActivityId,
      'watch_wearOs_5d0c6b1e-8f3a-4b7c-9e2d-1a4f6c8b0e3d',
    );
    final stored = await repository.get(result.localActivityId!);
    expect(stored!.activityType, ActivityType.hike);
    expect(stored.elapsedDurationSeconds, 60);
    expect(stored.pointCount, 2);
    final gpx = await repository.readActivityFileContents(stored);
    expect('<trkseg>'.allMatches(gpx), hasLength(2));
    expect(gpx, contains('<gpxtpx:hr>151</gpxtpx:hr>'));
  });

  test('stores the laps of a session with a route', () async {
    final handoff = WatchSessionHandoff.fromJson(
      watchPayload('Wear OS run with laps and a pause'),
    );

    final result = await service.ingest(handoff);

    expect(result.outcome, WatchIngestionOutcome.ingested);
    final laps = await repository.getLaps(result.localActivityId!);
    expect([for (final lap in laps) lap.durationSeconds], [25, 30, 15]);
    // Filtered-track distances, not the watch's 80.5 and 150.25.
    final track =
        RecordedTrack(
          activityType: ActivityType.run,
          lapTimes: [for (final mark in handoff.session.laps) mark.at],
        ).append(
          TrackRunSplitter().split(
            handoff.points,
            segmentHasPoints: false,
            toTrackPoint: (point) => point.toTrackPoint(),
          ),
        );
    final atMarks = track.lapDistancesMeters;
    expect(laps.first.distanceMeters, closeTo(atMarks[0], 1e-9));
    expect(laps[1].distanceMeters, closeTo(atMarks[1] - atMarks[0], 1e-9));
    expect(
      laps.last.distanceMeters,
      closeTo(track.stats.distanceMeters - atMarks[1], 1e-9),
    );
    expect(laps.last.distanceMeters, greaterThan(0));
    expect(laps.last.startedAt, handoff.session.laps.last.at);
  });

  test('stores the laps of a session without a route with the watch '
      'distances', () async {
    final handoff = WatchSessionHandoff.fromJson(
      watchPayload('Apple Watch walk with laps, without a route'),
    );

    final result = await service.ingest(handoff);

    expect(result.outcome, WatchIngestionOutcome.ingested);
    final stored = (await repository.get(result.localActivityId!))!;
    final laps = await repository.getLaps(stored.id);
    expect([for (final lap in laps) lap.durationSeconds], [30, 40, 20]);
    expect(
      [for (final lap in laps) lap.distanceMeters],
      [41.5, 0, closeTo(79.1, 1e-9)],
    );
    final tcx = await repository.readActivityFileContents(stored);
    expect('<Lap '.allMatches(tcx), hasLength(3));
    expect(tcx, contains('<DistanceMeters>79.1</DistanceMeters>'));
  });

  test('queues a session for Health unless the watch saves it', () async {
    final queued = <String>[];
    WatchSessionIngestionService ingestion({
      required bool watchSavesToHealth,
    }) => WatchSessionIngestionService(
      repository: repository,
      ledger: WatchIngestionLedger(preferences: FakePreferencesStore()),
      finalizer: createTestFinalizer(
        repository,
        queueHealthSave: (record) async => queued.add(record.id),
      ),
      watchSavesToHealth: watchSavesToHealth,
    );

    await ingestion(watchSavesToHealth: true).ingest(buildHandoff());
    expect(queued, isEmpty);

    await repository.deleteAll();
    final result = await ingestion(watchSavesToHealth: false)
        .ingest(buildHandoff());
    expect(queued, [result.localActivityId]);
  });

  test('derives a deterministic id from the source and session id', () {
    final id = WatchSessionIngestionService.localActivityIdFor(
      buildHandoff(sessionId: 'session/../1', source: WatchSource.appleWatch),
    );

    expect(id, 'watch_appleWatch_session_002f_002e_002e_002f1');
    expect(RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(id), isTrue);
  });

  test('keeps a UUID session id readable', () {
    final id = WatchSessionIngestionService.localActivityIdFor(
      buildHandoff(sessionId: '3f2a9c1e-7b4d-4e8a-9f00-1c2d3e4f5a6b'),
    );

    expect(id, 'watch_wearOs_3f2a9c1e-7b4d-4e8a-9f00-1c2d3e4f5a6b');
  });

  test('never maps two distinct session ids to the same id', () {
    String idFor(String sessionId) =>
        WatchSessionIngestionService.localActivityIdFor(
          buildHandoff(sessionId: sessionId),
        );

    expect(idFor('a.b'), isNot(idFor('a_b')));
    expect(idFor('a_b'), isNot(idFor('a_005fb')));
    expect(idFor('a/b'), isNot(idFor('a.b')));
  });

  test(
    'two sessions whose ids differ only in punctuation both ingest',
    () async {
      final first = await service.ingest(buildHandoff(sessionId: 'a.b'));
      final second = await service.ingest(buildHandoff(sessionId: 'a_b'));

      expect(first.outcome, WatchIngestionOutcome.ingested);
      expect(second.outcome, WatchIngestionOutcome.ingested);
      expect(await repository.count(), 2);
    },
  );

  test('re-ingesting the same session reports a duplicate', () async {
    final first = await service.ingest(buildHandoff());
    final second = await service.ingest(buildHandoff());

    expect(first.outcome, WatchIngestionOutcome.ingested);
    expect(second.outcome, WatchIngestionOutcome.duplicate);
    expect(second.localActivityId, first.localActivityId);
    expect(await repository.count(), 1);
  });

  test('does not ingest an incomplete session', () async {
    final result = await service.ingest(buildHandoff(isComplete: false));

    expect(result.outcome, WatchIngestionOutcome.incomplete);
    expect(result.isAcknowledgeable, isFalse);
  });

  test('a re-delivered session stays a duplicate after the local record is '
      'deleted', () async {
    final first = await service.ingest(buildHandoff());
    await repository.delete(first.localActivityId!);

    final second = await service.ingest(buildHandoff());

    expect(second.outcome, WatchIngestionOutcome.duplicate);
    expect(second.isAcknowledgeable, isTrue);
    expect(await repository.count(), 0);
  });

  test('backfills the ledger for a record stored without it', () async {
    final first = await service.ingest(buildHandoff());
    // A fresh ledger simulates a ledger write that never landed.
    final freshLedger = WatchIngestionLedger(
      preferences: FakePreferencesStore(),
    );
    final retry = WatchSessionIngestionService(
      repository: repository,
      ledger: freshLedger,
      finalizer: createTestFinalizer(repository),
      watchSavesToHealth: false,
    );

    final second = await retry.ingest(buildHandoff());

    expect(second.outcome, WatchIngestionOutcome.duplicate);
    expect(await freshLedger.contains(first.localActivityId!), isTrue);
  });

  test('records the health workout id of an ingested session', () async {
    await service.ingest(buildHandoff(healthWorkoutId: 'hk-workout-1'));

    expect(await ledger.containsHealthWorkout('hk-workout-1'), isTrue);
    expect(await ledger.containsHealthWorkout('hk-workout-2'), isFalse);
  });

  test('acknowledges a session that carried nothing at all', () async {
    final result = await service.ingest(
      buildHandoff(
        points: const [],
        sessionOverrides: const {
          'endedAt': '2026-06-03T09:00:00.000Z',
          'elapsedDurationSeconds': 0,
        },
      ),
    );

    expect(result.outcome, WatchIngestionOutcome.empty);
    expect(result.isAcknowledgeable, isTrue);
    expect(await repository.count(), 0);
  });

  test('keeps a session whose points are all unreadable queued', () async {
    final result = await service.ingest(
      buildHandoff(
        points: const [
          {'future_schema': true},
          'not-a-map',
        ],
      ),
    );

    expect(result.outcome, WatchIngestionOutcome.unreadable);
    expect(result.isAcknowledgeable, isFalse);
    expect(await repository.count(), 0);
  });

  group('a session without a route', () {
    final readings = [
      {'t': '2026-06-03T09:00:02.000Z', 'bpm': 100},
      {'t': '2026-06-03T09:00:06.000Z', 'bpm': 110},
      {'t': '2026-06-03T09:00:08.000Z', 'bpm': 130},
    ];

    test('is stored as TCX with its readings and distance', () async {
      final result = await service.ingest(
        buildHandoff(
          points: const [],
          heartRate: readings.reversed.toList(),
          distanceMeters: 42.4,
          sessionOverrides: const {'elapsedDurationSeconds': 9},
        ),
      );

      expect(result.outcome, WatchIngestionOutcome.ingested);
      expect(result.isAcknowledgeable, isTrue);
      final stored = (await repository.get(result.localActivityId!))!;
      expect(stored.activityFileName, endsWith('.tcx'));
      expect(stored.pointCount, 0);
      expect(stored.distanceMeters, 42);
      expect(stored.elapsedDurationSeconds, 10);
      expect(stored.movingDurationSeconds, 9);
      expect(stored.averageHeartRateBpm, isNotNull);
      expect(stored.uploadStatus, LocalActivityUploadStatus.pending);
      final tcx = await repository.readActivityFileContents(stored);
      expect(tcx, contains('Sport="Running"'));
      expect(tcx, contains('<Value>100</Value>'));
      expect(tcx, contains('<Value>110</Value>'));
      expect(tcx, contains('<Value>130</Value>'));
      expect('<Track>'.allMatches(tcx), hasLength(1));
      expect(tcx, contains('<DistanceMeters>42.4</DistanceMeters>'));
    });

    test('is stored with one track per active span', () async {
      final result = await service.ingest(
        buildHandoff(
          points: const [],
          heartRate: readings,
          pauses: const [
            {
              'start': '2026-06-03T09:00:03.000Z',
              'end': '2026-06-03T09:00:04.000Z',
            },
            {
              'start': '2026-06-03T09:00:05.000Z',
              'end': '2026-06-03T09:00:07.000Z',
            },
          ],
        ),
      );

      expect(result.outcome, WatchIngestionOutcome.ingested);
      final stored = (await repository.get(result.localActivityId!))!;
      expect(stored.pauses, [
        (
          start: DateTime.utc(2026, 6, 3, 9, 0, 3),
          end: DateTime.utc(2026, 6, 3, 9, 0, 4),
        ),
        (
          start: DateTime.utc(2026, 6, 3, 9, 0, 5),
          end: DateTime.utc(2026, 6, 3, 9, 0, 7),
        ),
      ]);
      final tcx = await repository.readActivityFileContents(stored);
      // Active 0-3, 4-5 (no reading) and 7-10; the reading at 6 s was taken
      // in a pause.
      expect('<Track>'.allMatches(tcx), hasLength(3));
      expect(tcx, contains('<Value>100</Value>'));
      expect(tcx, isNot(contains('<Value>110</Value>')));
      expect(tcx, contains('<Value>130</Value>'));
      for (final second in ['03', '04', '05', '07']) {
        expect(tcx, contains('<Time>2026-06-03T09:00:$second.000Z</Time>'));
      }
    });

    test('from a version 1 payload imports as duration only', () async {
      final result = await service.ingest(
        buildHandoff(version: 1, points: const []),
      );

      expect(result.outcome, WatchIngestionOutcome.ingested);
      final stored = (await repository.get(result.localActivityId!))!;
      expect(stored.activityFileName, endsWith('.tcx'));
      expect(stored.distanceMeters, 0);
      expect(stored.movingDurationSeconds, 10);
      expect(stored.pauses, isNull);
      final tcx = await repository.readActivityFileContents(stored);
      expect('<Trackpoint>'.allMatches(tcx), hasLength(2));
      expect(tcx, contains('<DistanceMeters>0</DistanceMeters>'));
    });

    test('with readings but no duration is still stored', () async {
      final result = await service.ingest(
        buildHandoff(
          points: const [],
          heartRate: readings,
          sessionOverrides: const {
            'endedAt': null,
            'elapsedDurationSeconds': 0,
          },
        ),
      );

      expect(result.outcome, WatchIngestionOutcome.ingested);
      final stored = (await repository.get(result.localActivityId!))!;
      expect(stored.endedAt, DateTime.utc(2026, 6, 3, 9, 0, 8));
    });

    test('with unreadable points stays queued', () async {
      final result = await service.ingest(
        buildHandoff(
          points: const ['not-a-map'],
          heartRate: readings,
          distanceMeters: 10,
        ),
      );

      expect(result.outcome, WatchIngestionOutcome.unreadable);
      expect(await repository.count(), 0);
    });

    test('is saved to Health unless the watch saves it', () async {
      final queued = <String>[];
      WatchSessionIngestionService ingestion({
        required bool watchSavesToHealth,
      }) => WatchSessionIngestionService(
        repository: repository,
        ledger: WatchIngestionLedger(preferences: FakePreferencesStore()),
        finalizer: createTestFinalizer(
          repository,
          queueHealthSave: (record) async => queued.add(record.id),
        ),
        watchSavesToHealth: watchSavesToHealth,
      );

      await ingestion(
        watchSavesToHealth: true,
      ).ingest(buildHandoff(source: WatchSource.appleWatch, points: const []));
      expect(queued, isEmpty);

      await repository.deleteAll();
      final result = await ingestion(watchSavesToHealth: false)
          .ingest(buildHandoff(points: const []));
      expect(queued, [result.localActivityId]);
    });
  });

  test('carries the connection binding from the watch session', () async {
    final result = await service.ingest(
      buildHandoff(
        sessionOverrides: const {
          'connectionOrigin': 'https://endurain.example',
          'connectionProfileId': 'profile-1',
        },
      ),
    );

    final stored = await repository.get(result.localActivityId!);
    expect(stored!.connectionOrigin, 'https://endurain.example');
    expect(stored.connectionProfileId, 'profile-1');
  });
}
