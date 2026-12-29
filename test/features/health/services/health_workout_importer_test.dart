import 'dart:io';

import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/repositories/sqflite_activity_store.dart';
import 'package:endurain/features/health/models/health_route_point.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/repositories/health_import_repository.dart';
import 'package:endurain/features/health/services/health_workout_file_builder.dart';
import 'package:endurain/features/health/services/health_workout_importer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_health_import_store.dart';

void main() {
  const profile = ConnectionProfile(
    id: 'profile-1',
    origin: 'https://example.test',
    kind: ConnectionKind.selfHosted,
  );
  final start = DateTime.utc(2025, 6, 1, 9);
  final end = DateTime.utc(2025, 6, 1, 10);
  sqfliteFfiInit();

  late Directory tempDir;
  late LocalActivityRepository localActivities;
  late HealthImportRepository importRepository;
  late HealthWorkoutImporter importer;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('health_importer_test_');
    localActivities = LocalActivityRepository(
      supportDirectoryProvider: () async => tempDir,
      store: SqfliteActivityStore(
        databaseFactory: databaseFactoryFfiNoIsolate,
        databasePath: '${tempDir.path}${Platform.pathSeparator}activity.db',
      ),
    );
    importRepository = HealthImportRepository(store: FakeHealthImportStore());
    importer = HealthWorkoutImporter(
      importRepository: importRepository,
      localActivities: localActivities,
      fileBuilder: const HealthWorkoutFileBuilder(),
      isRecordedElsewhere: (_) async => false,
      now: () => end,
    );
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  Future<LocalActivityRecord> importedRecord(HealthWorkout workout) async {
    await importer.persist(profile, workout);
    final id = await importRepository.localActivityIdFor(
      profileId: profile.id,
      sourceId: workout.sourceId,
    );
    return (await localActivities.get(id!))!;
  }

  test('stores a workout without a route as a TCX activity', () async {
    final record = await importedRecord(
      HealthWorkout(
        sourceId: 'w1',
        type: ActivityType.run,
        startedAt: start,
        endedAt: end,
        route: const [],
        distanceMeters: 5000,
        activeDurationSeconds: 3000,
        heartRate: [
          TcxTrackPoint(
            time: start.add(const Duration(minutes: 10)),
            heartRate: 120,
          ),
          TcxTrackPoint(
            time: start.add(const Duration(minutes: 20)),
            heartRate: 140,
          ),
        ],
      ),
    );

    expect(record.activityFileName, endsWith('.tcx'));
    expect(record.pointCount, 0);
    expect(record.distanceMeters, 5000);
    expect(record.elapsedDurationSeconds, 3600);
    expect(record.movingDurationSeconds, 3000);
    expect(record.averageSpeedMetersPerSecond, closeTo(5000 / 3000, 1e-9));
    expect(record.maxSpeedMetersPerSecond, isNull);
    expect(record.elevationGainMeters, isNull);
    expect(record.averageHeartRateBpm, inInclusiveRange(120, 140));
  });

  test('keeps the app that recorded the workout for its upload', () async {
    final record = await importedRecord(
      HealthWorkout(
        sourceId: 'w3',
        type: ActivityType.run,
        startedAt: start,
        endedAt: end,
        route: const [],
        originApp: 'com.sec.android.app.shealth',
        originName: 'Samsung Health',
      ),
    );

    expect(record.originApp, 'com.sec.android.app.shealth');
    expect(record.originName, 'Samsung Health');
  });

  test('stores a workout with a route as a GPX activity', () async {
    final record = await importedRecord(
      HealthWorkout(
        sourceId: 'w2',
        type: ActivityType.run,
        startedAt: start,
        endedAt: end,
        route: [
          HealthRoutePoint(latitude: 38.0, longitude: -9.0, time: start),
          HealthRoutePoint(
            latitude: 38.001,
            longitude: -9.0,
            time: start.add(const Duration(minutes: 1)),
          ),
        ],
      ),
    );

    expect(record.activityFileName, endsWith('.gpx'));
    expect(record.pointCount, 2);
  });
}
