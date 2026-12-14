import 'dart:io';

import 'package:endurain/features/health/repositories/sqflite_health_save_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  var clock = DateTime.utc(2026, 6, 3, 9);
  late SqfliteHealthSaveStore store;

  setUp(() {
    store = SqfliteHealthSaveStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
      now: () => clock,
    );
  });

  tearDown(() => store.close());

  test('lists pending saves oldest first', () async {
    clock = DateTime.utc(2026, 6, 3, 10);
    await store.add('b');
    clock = DateTime.utc(2026, 6, 3, 9);
    await store.add('a');

    final pending = await store.list();

    expect([for (final save in pending) save.activityId], ['a', 'b']);
    expect(pending.first.attemptCount, 0);
    expect(pending.first.nextAttemptAt, isNull);
  });

  test('adding a pending save again keeps its state', () async {
    await store.add('a');
    final retryAt = DateTime.utc(2026, 6, 3, 12);
    await store.recordFailure('a', attemptCount: 2, nextAttemptAt: retryAt);

    await store.add('a');

    final save = (await store.list()).single;
    expect(save.attemptCount, 2);
    expect(save.nextAttemptAt, retryAt);
  });

  test('removes one save or all of them', () async {
    await store.add('a');
    await store.add('b');
    await store.add('c');

    await store.remove('a');
    expect(await store.contains('a'), isFalse);
    expect(await store.contains('b'), isTrue);

    await store.deleteAll();
    expect(await store.list(), isEmpty);
  });

  test('drops the schema_version table a version 1 database has', () async {
    final dir = await Directory.systemTemp.createTemp('health_save_v1');
    addTearDown(() => dir.delete(recursive: true));
    final dbPath = '${dir.path}/health_save.db';
    final legacy = await databaseFactoryFfi.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute(
            'CREATE TABLE schema_version '
            '(id INTEGER PRIMARY KEY, version INTEGER NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE pending_saves ('
            'activity_id TEXT PRIMARY KEY, '
            'attempt_count INTEGER NOT NULL, '
            'next_attempt_at TEXT, '
            'created_at TEXT NOT NULL)',
          );
          await db.insert('pending_saves', {
            'activity_id': 'a',
            'attempt_count': 0,
            'created_at': '2026-06-03T09:00:00.000Z',
          });
        },
      ),
    );
    await legacy.close();
    final upgraded = SqfliteHealthSaveStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: dbPath,
    );
    addTearDown(upgraded.close);

    expect(await upgraded.contains('a'), isTrue);

    final db = await databaseFactoryFfi.openDatabase(dbPath);
    addTearDown(db.close);
    expect(await db.getVersion(), 2);
    expect(
      await db.query(
        'sqlite_master',
        where: 'name = ?',
        whereArgs: ['schema_version'],
      ),
      isEmpty,
    );
  });
}
