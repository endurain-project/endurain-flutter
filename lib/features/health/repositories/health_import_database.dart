import 'package:endurain/core/utils/sqlite_database_handle.dart';
import 'package:endurain/core/utils/sqlite_migration_runner.dart';
import 'package:sqflite/sqflite.dart';

/// The workouts already imported, one row per profile and workout.
const importedWorkoutsTable = 'imported_workouts';

/// When each profile last imported workouts.
const workoutSyncStateTable = 'sync_state';

/// The daily health data sent, one row per profile, kind, day and app.
const healthMetricDaysTable = 'health_metric_days';

/// When each profile last imported daily health data, and how far back an
/// import that did not finish came.
const healthMetricSyncTable = 'health_metric_sync';

/// Created by the first migration and dropped by version 4: sqflite's own
/// version is the one the migrations follow.
const _versionTable = 'schema_version';
const _legacyProfileId = 'legacy://unassigned';

/// The database of what was imported from Apple Health and Health Connect,
/// shared by the stores of workouts and of daily health data.
///
/// The `profile_id` columns store the connection profile id. Schema v2
/// originally named these columns `origin`; the v3 migration rebuilds the
/// tables to rename them. A rebuild is used rather than `ALTER TABLE ... RENAME
/// COLUMN`, which needs SQLite 3.25+ (unavailable on Android API 26–28).
///
/// Inject a custom `databaseFactory` and `databasePath` in tests:
/// ```dart
/// healthImportDatabase(
///   databaseFactory: databaseFactoryFfi,
///   databasePath: inMemoryDatabasePath,
/// )
/// ```
SqliteDatabaseHandle healthImportDatabase({
  DatabaseFactory? databaseFactory,
  String? databasePath,
}) => SqliteDatabaseHandle(
  fileName: 'health_import.db',
  schemaVersion: 5,
  migrationRunner: const SqliteMigrationRunner(
    migrations: {
      1: _migrateToV1,
      2: _migrateToV2,
      3: _migrateToV3,
      4: _migrateToV4,
      5: _migrateToV5,
    },
  ),
  databaseFactory: databaseFactory,
  databasePath: databasePath,
);

Future<void> _migrateToV1(Database db) async {
  await db.execute('''
    CREATE TABLE $_versionTable (
      id      INTEGER PRIMARY KEY,
      version INTEGER NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE $importedWorkoutsTable (
      source_id           TEXT PRIMARY KEY,
      local_activity_id   TEXT NOT NULL,
      imported_at         TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE key_value (
      key   TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
  ''');
}

Future<void> _migrateToV2(Database db) async {
  await db.execute(
    'ALTER TABLE $importedWorkoutsTable RENAME TO imported_workouts_v1',
  );
  await db.execute('''
    CREATE TABLE $importedWorkoutsTable (
      origin              TEXT NOT NULL,
      source_id           TEXT NOT NULL,
      local_activity_id   TEXT NOT NULL,
      imported_at         TEXT NOT NULL,
      PRIMARY KEY (origin, source_id)
    )
  ''');
  await db.execute(
    '''
    INSERT INTO $importedWorkoutsTable (
      origin, source_id, local_activity_id, imported_at
    )
    SELECT ?, source_id, local_activity_id, imported_at
    FROM imported_workouts_v1
  ''',
    [_legacyProfileId],
  );
  await db.execute('DROP TABLE imported_workouts_v1');
  await db.execute('''
    CREATE TABLE $workoutSyncStateTable (
      origin        TEXT PRIMARY KEY,
      last_sync_at  TEXT NOT NULL
    )
  ''');
  final legacySync = await db.query(
    'key_value',
    columns: ['value'],
    where: 'key = ?',
    whereArgs: ['last_sync_at'],
    limit: 1,
  );
  if (legacySync.isNotEmpty) {
    await db.insert(workoutSyncStateTable, {
      'origin': _legacyProfileId,
      'last_sync_at': legacySync.first['value'],
    });
  }
  await db.execute('DROP TABLE key_value');
  await db.execute(
    'CREATE INDEX imported_workouts_local_id_idx '
    'ON $importedWorkoutsTable (local_activity_id)',
  );
}

/// Renames the `origin` columns — which have always held the connection
/// profile id — to `profile_id` in both tables, removing the historical
/// naming mismatch. Rebuilds the tables (rather than `RENAME COLUMN`) so the
/// migration runs on the SQLite shipped with Android API 26+.
Future<void> _migrateToV3(Database db) async {
  await db.execute(
    'ALTER TABLE $importedWorkoutsTable RENAME TO imported_workouts_v2',
  );
  await db.execute('''
    CREATE TABLE $importedWorkoutsTable (
      profile_id          TEXT NOT NULL,
      source_id           TEXT NOT NULL,
      local_activity_id   TEXT NOT NULL,
      imported_at         TEXT NOT NULL,
      PRIMARY KEY (profile_id, source_id)
    )
  ''');
  await db.execute('''
    INSERT INTO $importedWorkoutsTable (
      profile_id, source_id, local_activity_id, imported_at
    )
    SELECT origin, source_id, local_activity_id, imported_at
    FROM imported_workouts_v2
  ''');
  await db.execute('DROP TABLE imported_workouts_v2');
  await db.execute(
    'CREATE INDEX imported_workouts_local_id_idx '
    'ON $importedWorkoutsTable (local_activity_id)',
  );

  await db.execute(
    'ALTER TABLE $workoutSyncStateTable RENAME TO sync_state_v2',
  );
  await db.execute('''
    CREATE TABLE $workoutSyncStateTable (
      profile_id    TEXT PRIMARY KEY,
      last_sync_at  TEXT NOT NULL
    )
  ''');
  await db.execute('''
    INSERT INTO $workoutSyncStateTable (profile_id, last_sync_at)
    SELECT origin, last_sync_at FROM sync_state_v2
  ''');
  await db.execute('DROP TABLE sync_state_v2');
}

Future<void> _migrateToV4(Database db) async {
  await db.execute('DROP TABLE IF EXISTS $_versionTable');
}

Future<void> _migrateToV5(Database db) async {
  await db.execute('''
    CREATE TABLE $healthMetricDaysTable (
      profile_id   TEXT NOT NULL,
      kind         TEXT NOT NULL,
      day          TEXT NOT NULL,
      origin_app   TEXT NOT NULL,
      origin_name  TEXT,
      value        REAL NOT NULL,
      hash         TEXT NOT NULL,
      error_code   TEXT,
      updated_at   TEXT NOT NULL,
      PRIMARY KEY (profile_id, day, kind, origin_app)
    )
  ''');
  await db.execute('''
    CREATE TABLE $healthMetricSyncTable (
      profile_id      TEXT PRIMARY KEY,
      last_import_at  TEXT,
      walked_first    TEXT,
      walked_last     TEXT,
      walked_kinds    TEXT
    )
  ''');
}
