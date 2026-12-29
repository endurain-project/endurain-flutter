import 'dart:io';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/time_span.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/repositories/sqflite_activity_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/local_activity_listing.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  SqfliteActivityStore makeStore() => SqfliteActivityStore(
    databaseFactory: databaseFactoryFfi,
    databasePath: inMemoryDatabasePath,
  );

  group('SqfliteActivityStore', () {
    test('returns empty list when no records are stored', () async {
      final store = makeStore();
      expect(await store.list(), isEmpty);
      await store.close();
    });

    test('upsert inserts a new record and list returns it', () async {
      final store = makeStore();
      final record = _record(id: 'a1');
      await store.upsert(record);

      final list = await store.list();
      expect(list, hasLength(1));
      expect(list.first.id, 'a1');
      expect(list.first.activityType, ActivityType.run);
      await store.close();
    });

    test('upsert replaces an existing record', () async {
      final store = makeStore();
      final original = _record(id: 'a1');
      await store.upsert(original);

      final updated = original.copyWith(
        uploadStatus: LocalActivityUploadStatus.uploaded,
      );
      await store.upsert(updated);

      final retrieved = await store.get('a1');
      expect(retrieved?.uploadStatus, LocalActivityUploadStatus.uploaded);
      await store.close();
    });

    test('list returns records sorted by endedAt descending', () async {
      final store = makeStore();
      final older = _record(id: 'older', endedAt: DateTime.utc(2026, 6, 1));
      final newer = _record(id: 'newer', endedAt: DateTime.utc(2026, 6, 2));
      await store.upsert(older);
      await store.upsert(newer);

      final list = await store.list();
      expect(list.map((r) => r.id).toList(), ['newer', 'older']);
      await store.close();
    });

    test('get returns null for unknown id', () async {
      final store = makeStore();
      expect(await store.get('nonexistent'), isNull);
      await store.close();
    });

    test('get returns the correct record by id', () async {
      final store = makeStore();
      await store.upsert(_record(id: 'a'));
      await store.upsert(_record(id: 'b'));

      final result = await store.get('b');
      expect(result?.id, 'b');
      await store.close();
    });

    test('getByIds returns matching records and ignores missing ids', () async {
      final store = makeStore();
      await store.upsert(_record(id: 'a'));
      await store.upsert(_record(id: 'b'));
      await store.upsert(_record(id: 'c'));

      final results = await store.getByIds({'a', 'c', 'missing'});

      expect(results.map((record) => record.id).toSet(), {'a', 'c'});
      await store.close();
    });

    test('delete removes a record', () async {
      final store = makeStore();
      await store.upsert(_record(id: 'a1'));
      await store.delete('a1');

      expect(await store.list(), isEmpty);
      await store.close();
    });

    test('delete on unknown id does not throw', () async {
      final store = makeStore();
      await expectLater(store.delete('nonexistent'), completes);
      await store.close();
    });

    test('bindUnassignedToProfile claims only unassigned records', () async {
      final store = makeStore();
      await store.upsert(_record(id: 'guest-1'));
      await store.upsert(_record(id: 'guest-2'));
      await store.upsert(
        _record(id: 'bound').copyWith(
          connectionOrigin: 'https://existing.example',
          connectionProfileId: 'profile-existing',
        ),
      );

      final bound = await store.bindUnassignedToProfile(
        origin: 'https://active.example',
        profileId: 'profile-active',
        updatedAt: DateTime.utc(2026, 6, 3, 9),
      );

      expect(bound, 2);
      expect(
        (await store.get('guest-1'))?.connectionOrigin,
        'https://active.example',
      );
      expect(
        (await store.get('guest-2'))?.connectionProfileId,
        'profile-active',
      );
      // A record already bound to a connection is left untouched.
      expect(
        (await store.get('bound'))?.connectionOrigin,
        'https://existing.example',
      );
      await store.close();
    });

    test('upsert persists all nullable fields', () async {
      final store = makeStore();
      final now = DateTime.utc(2026, 6, 1, 12);
      final record = _record(id: 'r1').copyWith(
        uploadStatus: LocalActivityUploadStatus.uploaded,
        uploadedAt: now,
        connectionOrigin: 'https://example.test',
        connectionProfileId: 'profile-1',
        averageHeartRateBpm: 151,
        averagePowerWatts: 240,
        averageCadenceRpm: 172,
      );
      await store.upsert(record);

      final retrieved = await store.get('r1');
      expect(retrieved?.uploadedAt, now);
      expect(retrieved?.averageHeartRateBpm, 151);
      expect(retrieved?.averagePowerWatts, 240);
      expect(retrieved?.averageCadenceRpm, 172);
      expect(retrieved?.connectionOrigin, 'https://example.test');
      expect(retrieved?.connectionProfileId, 'profile-1');
      await store.close();
    });

    test('null optional fields round-trip as null', () async {
      final store = makeStore();
      await store.upsert(_record(id: 'r2'));

      final retrieved = await store.get('r2');
      expect(retrieved?.uploadedAt, isNull);
      expect(retrieved?.averageSpeedMetersPerSecond, isNull);
      expect(retrieved?.averageHeartRateBpm, isNull);
      expect(retrieved?.averagePowerWatts, isNull);
      expect(retrieved?.averageCadenceRpm, isNull);
      await store.close();
    });
  });

  group('SqfliteActivityStore – pagination', () {
    test('count returns 0 for empty store', () async {
      final store = makeStore();
      expect(await store.count(), 0);
      await store.close();
    });

    test('count returns total number of records', () async {
      final store = makeStore();
      await store.upsert(_record(id: 'p1', endedAt: DateTime.utc(2026, 6, 3)));
      await store.upsert(_record(id: 'p2', endedAt: DateTime.utc(2026, 6, 2)));
      await store.upsert(_record(id: 'p3', endedAt: DateTime.utc(2026, 6, 1)));
      expect(await store.count(), 3);
      await store.close();
    });

    test('listPage returns first page in newest-first order', () async {
      final store = makeStore();
      await store.upsert(_record(id: 'p1', endedAt: DateTime.utc(2026, 6, 3)));
      await store.upsert(_record(id: 'p2', endedAt: DateTime.utc(2026, 6, 2)));
      await store.upsert(_record(id: 'p3', endedAt: DateTime.utc(2026, 6, 1)));

      final page = await store.listPage(offset: 0, limit: 2, profile: null);
      expect(page.map((r) => r.id).toList(), ['p1', 'p2']);
      await store.close();
    });

    test('listPage with offset returns remaining records', () async {
      final store = makeStore();
      await store.upsert(_record(id: 'p1', endedAt: DateTime.utc(2026, 6, 3)));
      await store.upsert(_record(id: 'p2', endedAt: DateTime.utc(2026, 6, 2)));
      await store.upsert(_record(id: 'p3', endedAt: DateTime.utc(2026, 6, 1)));

      final page = await store.listPage(offset: 2, limit: 2, profile: null);
      expect(page.map((r) => r.id).toList(), ['p3']);
      await store.close();
    });

    test('listPage beyond last record returns empty list', () async {
      final store = makeStore();
      await store.upsert(_record(id: 'p1', endedAt: DateTime.utc(2026, 6, 3)));
      await store.upsert(_record(id: 'p2', endedAt: DateTime.utc(2026, 6, 2)));
      await store.upsert(_record(id: 'p3', endedAt: DateTime.utc(2026, 6, 1)));

      final page = await store.listPage(offset: 5, limit: 2, profile: null);
      expect(page, isEmpty);
      await store.close();
    });
  });

  group('SqfliteActivityStore – listPage by account', () {
    const mine = ConnectionProfile(
      id: 'https://a.test#me',
      origin: 'https://a.test',
      kind: ConnectionKind.selfHosted,
    );

    Future<SqfliteActivityStore> seeded() async {
      final store = makeStore();
      for (final (id, origin, profileId) in [
        ('mine', mine.origin, mine.id),
        ('guest', null, null),
        ('same-server-other-account', mine.origin, 'https://a.test#other'),
        ('other-server', 'https://b.test', 'https://b.test#me'),
      ]) {
        await store.upsert(
          _record(
            id: id,
          ).copyWith(connectionOrigin: origin, connectionProfileId: profileId),
        );
      }
      return store;
    }

    test('lists what the account owns and what no account owns', () async {
      final store = await seeded();

      final page = await store.listPage(offset: 0, limit: 10, profile: mine);

      expect(page.map((r) => r.id).toSet(), {'mine', 'guest'});
      await store.close();
    });

    test('lists only what no account owns without one', () async {
      final store = await seeded();

      final page = await store.listPage(offset: 0, limit: 10, profile: null);

      expect(page.map((r) => r.id).toList(), ['guest']);
      await store.close();
    });
  });

  group('SqfliteActivityStore – listByUploadStatus', () {
    test('returns matching records oldest-first', () async {
      final store = makeStore();
      await store.upsert(
        _record(
          id: 'older',
          endedAt: DateTime.utc(2026, 6, 1),
          uploadStatus: LocalActivityUploadStatus.failed,
        ),
      );
      await store.upsert(
        _record(
          id: 'newer',
          endedAt: DateTime.utc(2026, 6, 3),
          uploadStatus: LocalActivityUploadStatus.pending,
        ),
      );
      await store.upsert(
        _record(
          id: 'done',
          endedAt: DateTime.utc(2026, 6, 2),
          uploadStatus: LocalActivityUploadStatus.uploaded,
        ),
      );

      final result = await store.listByUploadStatus({
        LocalActivityUploadStatus.pending,
        LocalActivityUploadStatus.failed,
      });

      expect(result.map((r) => r.id).toList(), ['older', 'newer']);
      await store.close();
    });

    test('returns empty list for empty status set', () async {
      final store = makeStore();
      await store.upsert(
        _record(id: 'x', uploadStatus: LocalActivityUploadStatus.failed),
      );

      expect(await store.listByUploadStatus(const {}), isEmpty);
      await store.close();
    });
  });

  group('SqfliteActivityStore – listUploadQueueCandidates', () {
    test('selects only records the upload queue acts on', () async {
      final store = makeStore();
      final base = DateTime.utc(2026, 6, 1);
      Future<void> add(
        String id,
        int day,
        LocalActivityUploadStatus status, {
        bool autoRetryEligible = true,
        bool fileCleanupPending = false,
      }) => store.upsert(
        _record(
          id: id,
          endedAt: base.add(Duration(days: day)),
          uploadStatus: status,
        ).copyWith(
          autoRetryEligible: autoRetryEligible,
          fileCleanupPending: fileCleanupPending,
        ),
      );

      await add('pending', 5, LocalActivityUploadStatus.pending);
      await add('retryable', 1, LocalActivityUploadStatus.failed);
      await add(
        'terminal',
        2,
        LocalActivityUploadStatus.failed,
        autoRetryEligible: false,
      );
      await add('uploaded', 3, LocalActivityUploadStatus.uploaded);
      await add(
        'cleanup',
        4,
        LocalActivityUploadStatus.uploaded,
        autoRetryEligible: false,
        fileCleanupPending: true,
      );
      await store.upsert(
        _record(
          id: 'type_fix',
          endedAt: base.add(const Duration(days: 6)),
          uploadStatus: LocalActivityUploadStatus.uploaded,
        ).copyWith(autoRetryEligible: false, pendingServerTypeActivityId: 's'),
      );

      final result = await store.listUploadQueueCandidates();

      expect(result.map((r) => r.id).toList(), [
        'retryable',
        'cleanup',
        'pending',
        'type_fix',
      ]);
      await store.close();
    });
  });

  group('SqfliteActivityStore – schema migration', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('endurain_activity_db');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('creates the schema and persists data across reopen', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';

      final first = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      await first.upsert(_record(id: 'persist-1'));
      await first.close();

      // Reopening the same on-disk database must NOT re-run onCreate or wipe
      // existing rows — the recorded schema version short-circuits migrations.
      final second = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final list = await second.list();
      expect(list.map((r) => r.id).toList(), ['persist-1']);
      await second.close();
    });

    test('lists and binds activities through an index', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      await store.list();
      await store.close();

      final db = await databaseFactoryFfi.openDatabase(dbPath);
      addTearDown(db.close);
      Future<String> plan(String query) async =>
          (await db.rawQuery('EXPLAIN QUERY PLAN $query'))
              .map((row) => row['detail'])
              .join('; ');

      expect(
        await plan('SELECT * FROM local_activity ORDER BY ended_at DESC'),
        contains('USING INDEX'),
      );
      expect(
        await plan(
          'SELECT * FROM local_activity '
          "WHERE connection_origin = 'o' AND connection_profile_id = 'p'",
        ),
        contains('USING INDEX'),
      );
    });

    test(
      'is at the current schema version, without a schema_version table',
      () async {
        final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
        final store = SqfliteActivityStore(
          databaseFactory: databaseFactoryFfi,
          databasePath: dbPath,
        );
        // Force the database to open by issuing a query.
        await store.list();

        final db = await databaseFactoryFfi.openDatabase(dbPath);
        expect(await db.getVersion(), 19);
        expect(
          await db.query(
            'sqlite_master',
            where: 'name = ?',
            whereArgs: ['schema_version'],
          ),
          isEmpty,
        );
        final columns = await db.rawQuery('PRAGMA table_info(local_activity)');
        final columnNames = columns.map((column) => column['name']);
        expect(columnNames, isNot(contains('server_activity_id')));
        expect(columnNames, contains('max_speed_meters_per_second'));
        expect(columnNames, contains('elevation_gain_meters'));
        await db.close();
        await store.close();
      },
    );

    test('persists and restores the idempotency key', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final record = _record(id: 'idem-1')
          .copyWith(idempotencyKey: 'health_uuid');
      await store.upsert(record);
      await store.close();

      final reopened = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final restored = await reopened.get('idem-1');
      expect(restored?.idempotencyKey, 'health_uuid');
      expect(restored?.effectiveIdempotencyKey, 'health_uuid');
      await reopened.close();
    });

    test('persists automatic retry eligibility', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      await store.upsert(
        _record(id: 'manual-only').copyWith(autoRetryEligible: false),
      );
      await store.close();

      final reopened = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      expect((await reopened.get('manual-only'))?.autoRetryEligible, isFalse);
      await reopened.close();
    });

    test('persists max speed and elevation gain', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      await store.upsert(
        _record(id: 'metrics')
            .copyWith(maxSpeedMetersPerSecond: 8.5, elevationGainMeters: 240.0),
      );
      await store.close();

      final reopened = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final restored = await reopened.get('metrics');
      expect(restored?.maxSpeedMetersPerSecond, 8.5);
      expect(restored?.elevationGainMeters, 240.0);
      await reopened.close();
    });

    test(
      'upgrades a v1 database by adding the idempotency_key column',
      () async {
        final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
        // Simulate a database created by schema version 1 (no idempotency_key).
        final v1 = await databaseFactoryFfi.openDatabase(
          dbPath,
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, version) async {
              await db.execute(
                'CREATE TABLE schema_version (version INTEGER NOT NULL)',
              );
              await db.insert('schema_version', {'version': 1});
              await db.execute('''
              CREATE TABLE local_activity (
                id                               TEXT PRIMARY KEY,
                activity_type                    TEXT NOT NULL,
                started_at                       TEXT NOT NULL,
                ended_at                         TEXT NOT NULL,
                elapsed_duration_seconds         INTEGER NOT NULL,
                distance_meters                  REAL NOT NULL,
                average_speed_meters_per_second  REAL,
                point_count                      INTEGER NOT NULL,
                gpx_file_name                    TEXT NOT NULL,
                upload_status                    TEXT NOT NULL,
                created_at                       TEXT NOT NULL,
                updated_at                       TEXT NOT NULL,
                uploaded_at                      TEXT,
                last_upload_attempt_at           TEXT,
                last_upload_error_code           TEXT,
                server_activity_id               TEXT
              )
            ''');
            },
          ),
        );
        await v1.close();

        final store = SqfliteActivityStore(
          databaseFactory: databaseFactoryFfi,
          databasePath: dbPath,
        );
        // Opening triggers onUpgrade; a write exercises the new column.
        await store.upsert(
          _record(id: 'upgraded').copyWith(idempotencyKey: 'health_x'),
        );
        final restored = await store.get('upgraded');
        expect(restored?.idempotencyKey, 'health_x');
        await store.close();
      },
    );

    test('v9 origin-qualifies connection_profile_id from the raw account id', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      // Seed a pre-v9 (version 8) database whose scoped row still stores the
      // raw server account id in connection_profile_id.
      final v8 = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: 8,
          onCreate: (db, version) async {
            await db.execute(
              'CREATE TABLE schema_version (version INTEGER NOT NULL)',
            );
            await db.insert('schema_version', {'version': 8});
            await db.execute('''
                CREATE TABLE local_activity (
                  id                               TEXT PRIMARY KEY,
                  activity_type                    TEXT NOT NULL,
                  started_at                       TEXT NOT NULL,
                  ended_at                         TEXT NOT NULL,
                  elapsed_duration_seconds         INTEGER NOT NULL,
                  distance_meters                  REAL NOT NULL,
                  average_speed_meters_per_second  REAL,
                  point_count                      INTEGER NOT NULL,
                  gpx_file_name                    TEXT NOT NULL,
                  upload_status                    TEXT NOT NULL,
                  created_at                       TEXT NOT NULL,
                  updated_at                       TEXT NOT NULL,
                  uploaded_at                      TEXT,
                  last_upload_attempt_at           TEXT,
                  last_upload_error_code           TEXT,
                  idempotency_key                  TEXT,
                  connection_origin                TEXT,
                  connection_profile_id            TEXT,
                  auto_retry_eligible              INTEGER NOT NULL DEFAULT 1,
                  gpx_cleanup_pending              INTEGER NOT NULL DEFAULT 0,
                  max_speed_meters_per_second      REAL,
                  elevation_gain_meters            REAL
                )
              ''');
            await db.insert('local_activity', {
              'id': 'scoped',
              'activity_type': 'run',
              'started_at': '2026-06-02T10:00:00.000Z',
              'ended_at': '2026-06-02T10:05:00.000Z',
              'elapsed_duration_seconds': 300,
              'distance_meters': 1200.0,
              'point_count': 8,
              'gpx_file_name': 'scoped.gpx',
              'upload_status': 'pending',
              'created_at': '2026-06-02T10:05:00.000Z',
              'updated_at': '2026-06-02T10:05:00.000Z',
              'connection_origin': 'https://a.example',
              'connection_profile_id': '1',
            });
            // A guest-mode row left both connection columns null.
            await db.insert('local_activity', {
              'id': 'guest',
              'activity_type': 'run',
              'started_at': '2026-06-02T11:00:00.000Z',
              'ended_at': '2026-06-02T11:05:00.000Z',
              'elapsed_duration_seconds': 300,
              'distance_meters': 500.0,
              'point_count': 4,
              'gpx_file_name': 'guest.gpx',
              'upload_status': 'pending',
              'created_at': '2026-06-02T11:05:00.000Z',
              'updated_at': '2026-06-02T11:05:00.000Z',
            });
          },
        ),
      );
      await v8.close();

      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );

      // The scoped row's profile id is now origin-qualified and globally
      // unique, matching ConnectionIdentity.profileId('https://a.example','1').
      final scoped = await store.get('scoped');
      expect(scoped?.connectionOrigin, 'https://a.example');
      expect(scoped?.connectionProfileId, 'https://a.example#1');

      // Guest rows keep null scoping and are untouched by the migration.
      final guest = await store.get('guest');
      expect(guest?.connectionOrigin, isNull);
      expect(guest?.connectionProfileId, isNull);

      await store.close();
    });

    test('v11 retries uploads refused for good, and only those', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      final seeded = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      LocalActivityRecord failed(String id, AppErrorCode code) =>
          _record(id: id).copyWith(
            uploadStatus: LocalActivityUploadStatus.failed,
            autoRetryEligible: false,
            lastUploadErrorCode: code,
          );
      await seeded.upsert(failed('refused', AppErrorCode.activityUploadFailed));
      await seeded.upsert(
        failed('no-gpx', AppErrorCode.activityLocalGpxMissing),
      );
      await seeded.close();
      // v11 changes rows, not columns, so without the columns of v12, v13, v16
      // and v18, the indexes of v15 and the lap table of v17 the file is back
      // at v10.
      final db = await databaseFactoryFfi.openDatabase(dbPath);
      await db.execute('DROP TABLE activity_laps');
      await db.execute('DROP INDEX local_activity_ended_at_idx');
      await db.execute('DROP INDEX local_activity_connection_idx');
      for (final column in const [
        'moving_duration_seconds',
        'average_heart_rate_bpm',
        'average_power_watts',
        'average_cadence_rpm',
        'pending_type_activity_id',
        'pauses',
        'origin_app',
        'origin_name',
      ]) {
        await db.execute('ALTER TABLE local_activity DROP COLUMN $column');
      }
      await db.setVersion(10);
      await db.close();

      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );

      final candidates = await store.listUploadQueueCandidates();
      expect(candidates.map((record) => record.id), ['refused']);
      await store.close();
    });

    test('v16 adds the pending server type, null for existing rows', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      final seeded = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      await seeded.upsert(
        _record(id: 'kept', uploadStatus: LocalActivityUploadStatus.uploaded),
      );
      await seeded.close();
      final db = await databaseFactoryFfi.openDatabase(dbPath);
      await db.execute('DROP TABLE activity_laps');
      await db.execute(
        'ALTER TABLE local_activity DROP COLUMN pending_type_activity_id',
      );
      await db.execute('ALTER TABLE local_activity DROP COLUMN pauses');
      await db.execute('ALTER TABLE local_activity DROP COLUMN origin_app');
      await db.execute('ALTER TABLE local_activity DROP COLUMN origin_name');
      await db.setVersion(15);
      await db.close();

      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );

      final migrated = await store.get('kept');
      expect(migrated?.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(migrated?.pendingServerTypeActivityId, isNull);
      await store.upsert(migrated!.copyWith(pendingServerTypeActivityId: 's1'));
      expect((await store.get('kept'))?.pendingServerTypeActivityId, 's1');
      await store.close();
    });

    test('v17 adds laps, none for existing rows', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      final seeded = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      await seeded.upsert(_record(id: 'kept'));
      await seeded.close();
      final db = await databaseFactoryFfi.openDatabase(dbPath);
      await db.execute('DROP TABLE activity_laps');
      await db.execute('ALTER TABLE local_activity DROP COLUMN pauses');
      await db.execute('ALTER TABLE local_activity DROP COLUMN origin_app');
      await db.execute('ALTER TABLE local_activity DROP COLUMN origin_name');
      await db.setVersion(16);
      await db.close();

      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );

      expect(await store.get('kept'), isNotNull);
      expect(await store.getLaps('kept'), isEmpty);
      await store.upsertWithLaps((await store.get('kept'))!, [_laps.first]);
      expect(await store.getLaps('kept'), hasLength(1));
      await store.close();
    });

    test('v18 adds the pauses, unknown for existing rows', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      final seeded = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      await seeded.upsert(_record(id: 'kept'));
      await seeded.close();
      final db = await databaseFactoryFfi.openDatabase(dbPath);
      await db.execute('ALTER TABLE local_activity DROP COLUMN pauses');
      await db.execute('ALTER TABLE local_activity DROP COLUMN origin_app');
      await db.execute('ALTER TABLE local_activity DROP COLUMN origin_name');
      await db.setVersion(17);
      await db.close();

      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );

      final migrated = await store.get('kept');
      expect(migrated, isNotNull);
      expect(migrated?.pauses, isNull);
      final pause = (
        start: DateTime.utc(2026, 6, 2, 10, 1),
        end: DateTime.utc(2026, 6, 2, 10, 2, 0, 500),
      );
      await store.upsert(migrated!.copyWith(pauses: [pause]));
      expect((await store.get('kept'))?.pauses, [pause]);
      // Known to have none, which is not the same as unknown.
      await store.upsert(migrated.copyWith(pauses: const <TimeSpan>[]));
      expect((await store.get('kept'))?.pauses, isEmpty);
      await store.close();
    });

    test('v19 adds the app of an import, none for existing rows', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      final seeded = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      await seeded.upsert(_record(id: 'kept'));
      await seeded.close();
      final db = await databaseFactoryFfi.openDatabase(dbPath);
      await db.execute('ALTER TABLE local_activity DROP COLUMN origin_app');
      await db.execute('ALTER TABLE local_activity DROP COLUMN origin_name');
      await db.setVersion(18);
      await db.close();

      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );

      final migrated = await store.get('kept');
      expect(migrated, isNotNull);
      expect(migrated?.originApp, isNull);
      expect(migrated?.originName, isNull);
      await store.upsert(
        migrated!.copyWith(
          originApp: 'com.sec.android.app.shealth',
          originName: 'Samsung Health',
        ),
      );
      final stored = await store.get('kept');
      expect(stored?.originApp, 'com.sec.android.app.shealth');
      expect(stored?.originName, 'Samsung Health');
      await store.close();
    });

    test('v10 adds retry state with no backoff for existing rows', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      final v9 = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: 9,
          onCreate: (db, version) async {
            await db.execute(
              'CREATE TABLE schema_version (version INTEGER NOT NULL)',
            );
            await db.insert('schema_version', {'version': 9});
            await db.execute('''
                CREATE TABLE local_activity (
                  id                               TEXT PRIMARY KEY,
                  activity_type                    TEXT NOT NULL,
                  started_at                       TEXT NOT NULL,
                  ended_at                         TEXT NOT NULL,
                  elapsed_duration_seconds         INTEGER NOT NULL,
                  distance_meters                  REAL NOT NULL,
                  average_speed_meters_per_second  REAL,
                  point_count                      INTEGER NOT NULL,
                  gpx_file_name                    TEXT NOT NULL,
                  upload_status                    TEXT NOT NULL,
                  created_at                       TEXT NOT NULL,
                  updated_at                       TEXT NOT NULL,
                  uploaded_at                      TEXT,
                  last_upload_attempt_at           TEXT,
                  last_upload_error_code           TEXT,
                  idempotency_key                  TEXT,
                  connection_origin                TEXT,
                  connection_profile_id            TEXT,
                  auto_retry_eligible              INTEGER NOT NULL DEFAULT 1,
                  gpx_cleanup_pending              INTEGER NOT NULL DEFAULT 0,
                  max_speed_meters_per_second      REAL,
                  elevation_gain_meters            REAL
                )
              ''');
            await db.insert('local_activity', {
              'id': 'queued',
              'activity_type': 'run',
              'started_at': '2026-06-02T10:00:00.000Z',
              'ended_at': '2026-06-02T10:05:00.000Z',
              'elapsed_duration_seconds': 300,
              'distance_meters': 1200.0,
              'point_count': 8,
              'gpx_file_name': 'queued.gpx',
              'upload_status': 'failed',
              'created_at': '2026-06-02T10:05:00.000Z',
              'updated_at': '2026-06-02T10:05:00.000Z',
            });
          },
        ),
      );
      await v9.close();

      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );

      final migrated = await store.get('queued');
      expect(migrated?.uploadAttemptCount, 0);
      expect(migrated?.nextUploadAttemptAt, isNull);

      final retryAt = DateTime.utc(2026, 6, 3, 12);
      await store.upsert(
        migrated!.copyWith(uploadAttemptCount: 3, nextUploadAttemptAt: retryAt),
      );
      final reloaded = await store.get('queued');
      expect(reloaded?.uploadAttemptCount, 3);
      expect(reloaded?.nextUploadAttemptAt, retryAt);

      await store.close();
    });

    test('upgrades a v1 database with the richer summary metrics', () async {
      final dbPath = '${tempDir.path}${Platform.pathSeparator}activity.db';
      // Simulate a v1 database that predates the summary metric columns.
      final legacy = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute(
              'CREATE TABLE schema_version (version INTEGER NOT NULL)',
            );
            await db.insert('schema_version', {'version': 1});
            await db.execute('''
              CREATE TABLE local_activity (
                id                               TEXT PRIMARY KEY,
                activity_type                    TEXT NOT NULL,
                started_at                       TEXT NOT NULL,
                ended_at                         TEXT NOT NULL,
                elapsed_duration_seconds         INTEGER NOT NULL,
                distance_meters                  REAL NOT NULL,
                average_speed_meters_per_second  REAL,
                point_count                      INTEGER NOT NULL,
                gpx_file_name                    TEXT NOT NULL,
                upload_status                    TEXT NOT NULL,
                created_at                       TEXT NOT NULL,
                updated_at                       TEXT NOT NULL,
                uploaded_at                      TEXT,
                last_upload_attempt_at           TEXT,
                last_upload_error_code           TEXT,
                server_activity_id               TEXT
              )
            ''');
            await db.insert('local_activity', {
              'id': 'legacy',
              'activity_type': 'run',
              'started_at': '2026-06-02T10:00:00.000Z',
              'ended_at': '2026-06-02T10:05:00.000Z',
              'elapsed_duration_seconds': 300,
              'distance_meters': 1200.0,
              'point_count': 8,
              'gpx_file_name': 'legacy.gpx',
              'upload_status': 'pending',
              'created_at': '2026-06-02T10:05:00.000Z',
              'updated_at': '2026-06-02T10:05:00.000Z',
            });
          },
        ),
      );
      await legacy.close();

      final store = SqfliteActivityStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      // Rows written before the migration read back with null metrics.
      final migrated = await store.get('legacy');
      expect(migrated?.maxSpeedMetersPerSecond, isNull);
      expect(migrated?.elevationGainMeters, isNull);

      // New writes exercise the added columns end to end.
      await store.upsert(
        _record(id: 'fresh')
            .copyWith(maxSpeedMetersPerSecond: 6.0, elevationGainMeters: 88.0),
      );
      final fresh = await store.get('fresh');
      expect(fresh?.maxSpeedMetersPerSecond, 6.0);
      expect(fresh?.elevationGainMeters, 88.0);
      await store.close();
    });
  });

  group('connection profile re-keying', () {
    const origin = 'https://a.example';
    const legacy = '$origin#42';
    const current = '$origin#7c9e6679-7425-40de-944b-e07fc1f90ae7';

    LocalActivityRecord bound(String id, String? origin, String? profileId) =>
        _record(id: id)
            .copyWith(connectionOrigin: origin, connectionProfileId: profileId);

    test(
      'listConnectionProfileIds lists the distinct ids of one origin',
      () async {
        final store = makeStore();
        await store.upsert(bound('a', origin, legacy));
        await store.upsert(bound('b', origin, legacy));
        await store.upsert(bound('c', origin, current));
        await store.upsert(
          bound('d', 'https://b.example', 'https://b.example#1'),
        );
        await store.upsert(bound('e', null, null));

        expect((await store.listConnectionProfileIds(origin: origin)).toSet(), {
          legacy,
          current,
        });
        await store.close();
      },
    );

    test(
      'rebindConnectionProfile moves only that origin and profile',
      () async {
        final store = makeStore();
        await store.upsert(
          bound('a', origin, legacy).copyWith(idempotencyKey: 'key-a'),
        );
        await store.upsert(bound('b', 'https://b.example', legacy));
        final at = DateTime.utc(2026, 11, 17, 9);

        final moved = await store.rebindConnectionProfile(
          origin: origin,
          fromProfileId: legacy,
          toProfileId: current,
          updatedAt: at,
        );

        expect(moved, 1);
        final a = (await store.get('a'))!;
        expect(a.connectionProfileId, current);
        expect(a.idempotencyKey, 'key-a');
        expect(a.updatedAt, at);
        expect((await store.get('b'))!.connectionProfileId, legacy);
        await store.close();
      },
    );

    test('deleteAll removes every record and lap', () async {
      final store = makeStore();
      await store.upsertWithLaps(_record(id: 'a'), _laps);
      await store.upsert(_record(id: 'b'));

      await store.deleteAll();

      expect(await store.count(), 0);
      expect(await store.getLaps('a'), isEmpty);
      await store.close();
    });
  });

  group('laps', () {
    test('upsertWithLaps stores the record and its laps in order', () async {
      final store = makeStore();

      await store.upsertWithLaps(_record(id: 'a'), _laps);

      expect(await store.get('a'), isNotNull);
      final laps = await store.getLaps('a');
      expect([for (final lap in laps) lap.number], [1, 2]);
      expect(
        [for (final lap in laps) lap.startedAt],
        [for (final lap in _laps) lap.startedAt],
      );
      expect([for (final lap in laps) lap.durationSeconds], [120, 180]);
      expect([for (final lap in laps) lap.distanceMeters], [600, 1000.5]);
      await store.close();
    });

    test('upsertWithLaps replaces the laps; upsert keeps them', () async {
      final store = makeStore();
      await store.upsertWithLaps(_record(id: 'a'), _laps);

      await store.upsert(
        _record(id: 'a', uploadStatus: LocalActivityUploadStatus.uploaded),
      );
      expect(await store.getLaps('a'), hasLength(2));

      await store.upsertWithLaps(_record(id: 'a'), const []);
      expect(await store.getLaps('a'), isEmpty);
      await store.close();
    });

    test('delete removes the record laps only', () async {
      final store = makeStore();
      await store.upsertWithLaps(_record(id: 'a'), _laps);
      await store.upsertWithLaps(_record(id: 'b'), _laps);

      await store.delete('a');

      expect(await store.getLaps('a'), isEmpty);
      expect(await store.getLaps('b'), hasLength(2));
      await store.close();
    });
  });
}

LocalActivityRecord _record({
  required String id,
  DateTime? endedAt,
  LocalActivityUploadStatus uploadStatus = LocalActivityUploadStatus.pending,
}) {
  final ended = endedAt ?? DateTime.utc(2026, 6, 2, 10);
  return LocalActivityRecord(
    id: id,
    activityType: ActivityType.run,
    startedAt: ended.subtract(const Duration(minutes: 5)),
    endedAt: ended,
    elapsedDurationSeconds: 300,
    distanceMeters: 1200,
    pointCount: 8,
    activityFileName: '$id.gpx',
    uploadStatus: uploadStatus,
    createdAt: ended,
    updatedAt: ended,
  );
}

final _laps = [
  RecordingLap(
    number: 1,
    startedAt: DateTime.utc(2026, 6, 2, 9, 55),
    durationSeconds: 120,
    distanceMeters: 600,
  ),
  RecordingLap(
    number: 2,
    startedAt: DateTime.utc(2026, 6, 2, 9, 57),
    durationSeconds: 180,
    distanceMeters: 1000.5,
  ),
];
