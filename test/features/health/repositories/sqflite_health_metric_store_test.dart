import 'dart:io';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/sqlite_database_handle.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/repositories/health_import_database.dart';
import 'package:endurain/features/health/repositories/sqflite_health_import_store.dart';
import 'package:endurain/features/health/repositories/sqflite_health_metric_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  const profile = 'profile-a';
  const otherProfile = 'profile-b';
  final updatedAt = DateTime.utc(2026, 12, 29, 9, 36);

  late Directory dir;
  late String path;
  late SqliteDatabaseHandle database;
  late SqfliteHealthMetricStore store;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('health_metric_store_');
    path = '${dir.path}${Platform.pathSeparator}health_import.db';
    database = healthImportDatabase(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: path,
    );
    store = SqfliteHealthMetricStore(database: database);
  });

  tearDown(() async {
    await database.close();
    await dir.delete(recursive: true);
  });

  HealthMetricEntry entry(
    int day, {
    HealthMetricKind kind = HealthMetricKind.steps,
    String app = 'com.example.app',
    String? name = 'Example',
    double value = 5000,
    AppErrorCode? error,
  }) => HealthMetricEntry(
    key: (kind: kind, day: CalendarDay(2026, 12, day), originApp: app),
    originName: name,
    value: value,
    hash: 'hash-$value',
    updatedAt: updatedAt,
    error: error,
  );

  List<String> describe(List<HealthMetricEntry> entries) => [
    for (final entry in entries)
      '${entry.day} ${entry.kind.name} ${entry.key.originApp}',
  ];

  test('keeps everything of an entry', () async {
    await store.save(profile, [
      entry(1, name: null, value: 70.4),
      entry(2, error: AppErrorCode.healthDataRefused),
    ]);

    final [refused, taken] = await store.list(profile, offset: 0, limit: 10);

    expect(taken.key, (
      kind: HealthMetricKind.steps,
      day: CalendarDay(2026, 12, 1),
      originApp: 'com.example.app',
    ));
    expect(taken.originName, isNull);
    expect(taken.value, 70.4);
    expect(taken.hash, 'hash-70.4');
    expect(taken.updatedAt, updatedAt);
    expect(taken.error, isNull);
    expect(refused.originName, 'Example');
    expect(refused.error, AppErrorCode.healthDataRefused);
  });

  test('replaces what it knew of the same record only', () async {
    await store.save(profile, [
      entry(1, error: AppErrorCode.healthDataRefused),
      entry(1, app: 'com.example.other'),
      entry(1, kind: HealthMetricKind.weight),
    ]);

    await store.save(profile, [entry(1, value: 6000)]);

    final entries = await store.list(profile, offset: 0, limit: 10);
    expect(entries, hasLength(3));
    expect(entries.first.value, 6000);
    expect(entries.first.error, isNull);
  });

  test('knows whether the server refused anything', () async {
    await store.save(profile, [entry(1)]);
    expect(await store.hasRefused(profile), isFalse);

    await store.save(profile, [
      entry(2, error: AppErrorCode.healthDataRefused),
    ]);
    expect(await store.hasRefused(profile), isTrue);
    expect(await store.hasRefused('another'), isFalse);

    await store.save(profile, [entry(2)]);
    expect(await store.hasRefused(profile), isFalse);
  });

  test('lists the newest days first, page by page', () async {
    await store.save(profile, [
      for (final day in [3, 1, 2]) entry(day),
      entry(2, kind: HealthMetricKind.sleep),
    ]);

    expect(describe(await store.list(profile, offset: 0, limit: 2)), [
      '2026-12-03 steps com.example.app',
      '2026-12-02 sleep com.example.app',
    ]);
    expect(describe(await store.list(profile, offset: 2, limit: 2)), [
      '2026-12-02 steps com.example.app',
      '2026-12-01 steps com.example.app',
    ]);
  });

  test('finds the entries of some days, the first and last included', () async {
    await store.save(profile, [for (var day = 1; day <= 5; day++) entry(day)]);

    final entries = await store.entries(
      profile,
      first: CalendarDay(2026, 12, 2),
      last: CalendarDay(2026, 12, 4),
    );

    expect(entries.map((entry) => entry.day.day), unorderedEquals([2, 3, 4]));
  });

  test('forgets one record', () async {
    await store.save(profile, [entry(1), entry(2)]);

    await store.delete(profile, entry(1).key);

    expect(describe(await store.list(profile, offset: 0, limit: 9)), [
      '2026-12-02 steps com.example.app',
    ]);
  });

  test('keeps how far an import came', () async {
    expect(await store.syncState(profile), (lastImportAt: null, walk: null));

    final walk = (
      first: CalendarDay(2026, 10, 1),
      last: CalendarDay(2026, 12, 22),
      kinds: {HealthMetricKind.sleep, HealthMetricKind.weight},
    );
    await store.setSyncState(profile, (lastImportAt: updatedAt, walk: walk));

    final state = await store.syncState(profile);
    expect(state.lastImportAt, updatedAt);
    expect(state.walk?.first, walk.first);
    expect(state.walk?.last, walk.last);
    expect(state.walk?.kinds, walk.kinds);

    await store.setSyncState(profile, (lastImportAt: null, walk: null));
    expect(await store.syncState(profile), (lastImportAt: null, walk: null));
  });

  test('keeps profiles apart, and forgets them together', () async {
    await store.save(profile, [entry(1)]);
    await store.save(otherProfile, [entry(2)]);
    await store.setSyncState(otherProfile, (
      lastImportAt: updatedAt,
      walk: null,
    ));

    expect(await store.list(profile, offset: 0, limit: 9), hasLength(1));
    expect((await store.syncState(profile)).lastImportAt, isNull);
    await store.delete(profile, entry(2).key);
    expect(await store.list(otherProfile, offset: 0, limit: 9), hasLength(1));

    await store.deleteAll();

    expect(await store.list(profile, offset: 0, limit: 9), isEmpty);
    expect(await store.list(otherProfile, offset: 0, limit: 9), isEmpty);
    expect((await store.syncState(otherProfile)).lastImportAt, isNull);
  });

  test('skips a row of a kind this version does not know', () async {
    await store.save(profile, [entry(1), entry(2)]);
    final db = await database.open();
    await db.update(
      healthMetricDaysTable,
      {'kind': 'mood'},
      where: 'day = ?',
      whereArgs: ['2026-12-01'],
    );

    expect(await store.list(profile, offset: 0, limit: 9), hasLength(1));
  });

  test('is added to the database of an earlier version', () async {
    // What version 4 had: these tables, without those of the daily data.
    final workouts = SqfliteHealthImportStore(database: database);
    await workouts.markImported(
      profileId: profile,
      sourceId: 'workout-1',
      localActivityId: 'local-1',
    );
    final db = await database.open();
    await db.execute('DROP TABLE $healthMetricDaysTable');
    await db.execute('DROP TABLE $healthMetricSyncTable');
    await db.setVersion(4);
    await database.close();

    await store.save(profile, [entry(1)]);

    expect(await store.list(profile, offset: 0, limit: 9), hasLength(1));
    expect(
      await workouts.isImported(profileId: profile, sourceId: 'workout-1'),
      isTrue,
    );
  });
}
