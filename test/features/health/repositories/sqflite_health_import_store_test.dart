import 'dart:io';

import 'package:endurain/core/utils/connection_identity.dart';
import 'package:endurain/features/health/repositories/health_import_database.dart';
import 'package:endurain/features/health/repositories/sqflite_health_import_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  const profileA = 'profile-a';
  const profileB = 'profile-b';

  setUpAll(sqfliteFfiInit);

  SqfliteHealthImportStore makeStore({DateTime Function()? now}) =>
      SqfliteHealthImportStore(
        database: healthImportDatabase(
          databaseFactory: databaseFactoryFfi,
          databasePath: inMemoryDatabasePath,
        ),
        now: now,
      );

  group('SqfliteHealthImportStore', () {
    test('isImported returns false for unknown sourceId', () async {
      final store = makeStore();
      expect(
        await store.isImported(profileId: profileA, sourceId: 'unknown-uuid'),
        isFalse,
      );
    });

    test('markImported + isImported round-trip', () async {
      final store = makeStore();
      await store.markImported(
        profileId: profileA,
        sourceId: 'uuid-1',
        localActivityId: 'local-a',
      );
      expect(
        await store.isImported(profileId: profileA, sourceId: 'uuid-1'),
        isTrue,
      );
      expect(
        await store.isImported(profileId: profileA, sourceId: 'uuid-2'),
        isFalse,
      );
      expect(
        await store.isImported(profileId: profileB, sourceId: 'uuid-1'),
        isFalse,
      );
    });

    test('markImported is idempotent', () async {
      final store = makeStore();
      await store.markImported(
        profileId: profileA,
        sourceId: 'uuid-1',
        localActivityId: 'local-a',
      );
      // Second call must not throw.
      await expectLater(
        store.markImported(
          profileId: profileA,
          sourceId: 'uuid-1',
          localActivityId: 'local-a',
        ),
        completes,
      );
      expect(
        await store.isImported(profileId: profileA, sourceId: 'uuid-1'),
        isTrue,
      );
    });

    test('removeByLocalActivityId makes a workout importable again', () async {
      final store = makeStore();
      await store.markImported(
        profileId: profileA,
        sourceId: 'uuid-1',
        localActivityId: 'local-a',
      );

      await store.removeByLocalActivityId('local-a');

      expect(
        await store.isImported(profileId: profileA, sourceId: 'uuid-1'),
        isFalse,
      );
    });

    test('clearForProfile leaves another profile intact', () async {
      final store = makeStore();
      await store.markImported(
        profileId: profileA,
        sourceId: 'uuid-1',
        localActivityId: 'local-a',
      );
      await store.markImported(
        profileId: profileB,
        sourceId: 'uuid-1',
        localActivityId: 'local-b',
      );

      await store.clearForProfile(profileA);

      expect(
        await store.isImported(profileId: profileA, sourceId: 'uuid-1'),
        isFalse,
      );
      expect(
        await store.isImported(profileId: profileB, sourceId: 'uuid-1'),
        isTrue,
      );
    });

    test('re-keys an import from one profile to another', () async {
      final store = makeStore();
      await store.markImported(
        profileId: profileA,
        sourceId: 'uuid-reassign',
        localActivityId: 'local-reassign',
      );

      expect(await store.importsForSource('uuid-reassign'), [
        (profileId: profileA, localActivityId: 'local-reassign'),
      ]);

      await store.reassignImportProfile(
        sourceId: 'uuid-reassign',
        fromProfileId: profileA,
        toProfileId: profileB,
      );

      expect(
        await store.localActivityIdFor(
          profileId: profileA,
          sourceId: 'uuid-reassign',
        ),
        isNull,
      );
      expect(
        await store.localActivityIdFor(
          profileId: profileB,
          sourceId: 'uuid-reassign',
        ),
        'local-reassign',
      );
    });

    test('isolates imports across origins that share an account id', () async {
      // Regression guard for the cross-instance identity fix: a self-hosted
      // connection and the managed service can both assign server account id
      // "1", and health workout ids are device-global, so provenance must key
      // on the origin-qualified profile id, never the raw account id.
      final store = makeStore();
      final selfHosted = ConnectionIdentity.profileId(
        origin: 'https://home.example',
        accountId: '1',
      );
      final managed = ConnectionIdentity.profileId(
        origin: 'https://app.endurain.example',
        accountId: '1',
      );

      await store.markImported(
        profileId: selfHosted,
        sourceId: 'shared-workout',
        localActivityId: 'local-self-hosted',
      );

      // The same device workout is not considered imported for the managed
      // connection despite the shared account id.
      expect(
        await store.isImported(profileId: managed, sourceId: 'shared-workout'),
        isFalse,
      );
      expect(
        await store.localActivityIdFor(
          profileId: selfHosted,
          sourceId: 'shared-workout',
        ),
        'local-self-hosted',
      );
      expect(
        await store.localActivityIdFor(
          profileId: managed,
          sourceId: 'shared-workout',
        ),
        isNull,
      );
    });

    test('lists imported workouts newest-first with pagination', () async {
      // Isolated on-disk database + monotonic clock so import timestamps are
      // strictly increasing and independent of rows other tests leave in the
      // shared in-memory database, keeping the newest-first ordering
      // deterministic without a wall-clock delay.
      final tempDir = await Directory.systemTemp.createTemp(
        'health_import_order_',
      );
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });
      var tick = DateTime.utc(2026, 6, 2, 10);
      final store = SqfliteHealthImportStore(
        database: healthImportDatabase(
          databaseFactory: databaseFactoryFfi,
          databasePath:
              '${tempDir.path}${Platform.pathSeparator}health_import.db',
        ),
        now: () {
          tick = tick.add(const Duration(seconds: 1));
          return tick;
        },
      );
      await store.markImported(
        profileId: profileA,
        sourceId: 'uuid-1',
        localActivityId: 'local-1',
      );
      await store.markImported(
        profileId: profileA,
        sourceId: 'uuid-2',
        localActivityId: 'local-2',
      );
      await store.markImported(
        profileId: profileB,
        sourceId: 'uuid-other',
        localActivityId: 'local-other',
      );

      final first = await store.listImported(
        profileId: profileA,
        offset: 0,
        limit: 1,
      );
      final second = await store.listImported(
        profileId: profileA,
        offset: 1,
        limit: 1,
      );

      expect(first.map((entry) => entry.sourceId), ['uuid-2']);
      expect(second.map((entry) => entry.sourceId), ['uuid-1']);
    });

    test('lastSyncAt returns null when never set', () async {
      final store = makeStore();
      expect(await store.lastSyncAt(profileA), isNull);
    });

    test('setLastSyncAt + lastSyncAt round-trip', () async {
      final store = makeStore();
      final ts = DateTime.utc(2025, 6, 1, 12, 0, 0);
      await store.setLastSyncAt(profileA, ts);
      final result = await store.lastSyncAt(profileA);
      expect(result, ts);
      expect(await store.lastSyncAt(profileB), isNull);
    });

    test('setLastSyncAt overwrites previous value', () async {
      final store = makeStore();
      final ts1 = DateTime.utc(2025, 6, 1);
      final ts2 = DateTime.utc(2025, 6, 2);
      await store.setLastSyncAt(profileA, ts1);
      await store.setLastSyncAt(profileA, ts2);
      expect(await store.lastSyncAt(profileA), ts2);
    });

    test(
      'fresh install builds the v3 schema with profile_id columns',
      () async {
        final dir = await Directory.systemTemp.createTemp('health_store_v3');
        addTearDown(() => dir.delete(recursive: true));
        final dbPath = '${dir.path}/health_import.db';
        final store = SqfliteHealthImportStore(
          database: healthImportDatabase(
            databaseFactory: databaseFactoryFfi,
            databasePath: dbPath,
          ),
        );
        // Force the database open + migrations by issuing a query.
        await store.isImported(profileId: profileA, sourceId: 'any');

        final db = await databaseFactoryFfi.openDatabase(dbPath);
        addTearDown(db.close);
        expect(await db.getVersion(), 5);
        expect(
          await db.query(
            'sqlite_master',
            where: 'name = ?',
            whereArgs: ['schema_version'],
          ),
          isEmpty,
        );
        for (final table in const ['imported_workouts', 'sync_state']) {
          final columns = await db.rawQuery('PRAGMA table_info($table)');
          final names = columns.map((column) => column['name']).toSet();
          expect(names, contains('profile_id'));
          expect(names, isNot(contains('origin')));
        }
      },
    );

    test('upgrades a v2 database to v3, preserving data', () async {
      final dir = await Directory.systemTemp.createTemp('health_store_v2');
      addTearDown(() => dir.delete(recursive: true));
      final dbPath = '${dir.path}/health_import.db';

      // Build a v2-schema database (origin columns) with a scoped row and a
      // last-sync timestamp, exactly as a shipped v2 build would leave it.
      final legacy = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: 2,
          onCreate: (db, version) async {
            await db.execute(
              'CREATE TABLE schema_version '
              '(id INTEGER PRIMARY KEY, version INTEGER NOT NULL)',
            );
            await db.execute(
              'INSERT OR REPLACE INTO schema_version (id, version) '
              'VALUES (1, 2)',
            );
            await db.execute(
              'CREATE TABLE imported_workouts ('
              'origin TEXT NOT NULL, source_id TEXT NOT NULL, '
              'local_activity_id TEXT NOT NULL, imported_at TEXT NOT NULL, '
              'PRIMARY KEY (origin, source_id))',
            );
            await db.execute(
              'CREATE INDEX imported_workouts_local_id_idx '
              'ON imported_workouts (local_activity_id)',
            );
            await db.execute(
              'CREATE TABLE sync_state '
              '(origin TEXT PRIMARY KEY, last_sync_at TEXT NOT NULL)',
            );
            await db.insert('imported_workouts', {
              'origin': profileA,
              'source_id': 'uuid-1',
              'local_activity_id': 'local-a',
              'imported_at': '2026-01-01T00:00:00.000Z',
            });
            await db.insert('sync_state', {
              'origin': profileA,
              'last_sync_at': '2026-01-02T00:00:00.000Z',
            });
          },
        ),
      );
      await legacy.close();

      // Opening through the store runs the v3 upgrade.
      final store = SqfliteHealthImportStore(
        database: healthImportDatabase(
          databaseFactory: databaseFactoryFfi,
          databasePath: dbPath,
        ),
      );
      expect(
        await store.localActivityIdFor(profileId: profileA, sourceId: 'uuid-1'),
        'local-a',
      );
      expect(await store.lastSyncAt(profileA), DateTime.utc(2026, 1, 2));

      final db = await databaseFactoryFfi.openDatabase(dbPath);
      addTearDown(db.close);
      expect(await db.getVersion(), 5);
      final columns = await db.rawQuery('PRAGMA table_info(imported_workouts)');
      final names = columns.map((column) => column['name']).toSet();
      expect(names, contains('profile_id'));
      expect(names, isNot(contains('origin')));
    });
  });

  group('deleteAll', () {
    test('removes every import and sync state of every profile', () async {
      final store = makeStore();
      await store.markImported(
        profileId: profileA,
        sourceId: 'uuid-1',
        localActivityId: 'local-a',
      );
      await store.markImported(
        profileId: profileB,
        sourceId: 'uuid-2',
        localActivityId: 'local-b',
      );
      await store.setLastSyncAt(profileA, DateTime.utc(2026, 1, 2));

      await store.deleteAll();

      expect(await store.listProfileIds(), isEmpty);
      expect(
        await store.isImported(profileId: profileA, sourceId: 'uuid-1'),
        isFalse,
      );
      expect(await store.lastSyncAt(profileA), isNull);
    });
  });

  group('profile re-keying', () {
    test('listProfileIds covers imports and sync state', () async {
      final store = makeStore();
      await store.markImported(
        profileId: 'rekey-1-a',
        sourceId: 'uuid-1',
        localActivityId: 'local-a',
      );
      await store.setLastSyncAt('rekey-1-b', DateTime.utc(2026, 1, 1));

      // The in-memory database is shared across this file's tests.
      expect(
        await store.listProfileIds(),
        containsAll(<String>['rekey-1-a', 'rekey-1-b']),
      );
    });

    test('reassignProfile moves every import and the sync state', () async {
      final store = makeStore();
      await store.markImported(
        profileId: 'rekey-2-a',
        sourceId: 'uuid-1',
        localActivityId: 'local-1',
      );
      await store.markImported(
        profileId: 'rekey-2-a',
        sourceId: 'uuid-2',
        localActivityId: 'local-2',
      );
      final syncedAt = DateTime.utc(2026, 3, 1, 12);
      await store.setLastSyncAt('rekey-2-a', syncedAt);

      await store.reassignProfile(
        fromProfileId: 'rekey-2-a',
        toProfileId: 'rekey-2-b',
      );

      expect(
        await store.localActivityIdFor(
          profileId: 'rekey-2-b',
          sourceId: 'uuid-1',
        ),
        'local-1',
      );
      expect(
        await store.localActivityIdFor(
          profileId: 'rekey-2-b',
          sourceId: 'uuid-2',
        ),
        'local-2',
      );
      expect(
        await store.isImported(profileId: 'rekey-2-a', sourceId: 'uuid-1'),
        isFalse,
      );
      expect(await store.lastSyncAt('rekey-2-b'), syncedAt);
      expect(await store.lastSyncAt('rekey-2-a'), isNull);
    });

    test(
      'reassignProfile replaces a conflicting target row and keeps the later '
      'sync time',
      () async {
        final store = makeStore();
        await store.markImported(
          profileId: 'rekey-3-a',
          sourceId: 'uuid-1',
          localActivityId: 'original',
        );
        await store.markImported(
          profileId: 'rekey-3-b',
          sourceId: 'uuid-1',
          localActivityId: 'reimported',
        );
        await store.markImported(
          profileId: 'rekey-3-b',
          sourceId: 'uuid-9',
          localActivityId: 'only-b',
        );
        await store.setLastSyncAt('rekey-3-a', DateTime.utc(2026, 1, 1));
        final later = DateTime.utc(2026, 2, 1);
        await store.setLastSyncAt('rekey-3-b', later);

        await store.reassignProfile(
          fromProfileId: 'rekey-3-a',
          toProfileId: 'rekey-3-b',
        );

        expect(
          await store.localActivityIdFor(
            profileId: 'rekey-3-b',
            sourceId: 'uuid-1',
          ),
          'original',
        );
        expect(
          await store.localActivityIdFor(
            profileId: 'rekey-3-b',
            sourceId: 'uuid-9',
          ),
          'only-b',
        );
        expect(await store.lastSyncAt('rekey-3-b'), later);
      },
    );
  });
}
