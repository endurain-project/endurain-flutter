import 'package:endurain/core/utils/sqlite_migration_runner.dart';
import 'package:sqflite/sqflite.dart';

/// The schema of `activity.db`: its tables, its version and the migrations
/// that build it.
abstract final class ActivityDatabaseSchema {
  static const int version = 19;

  /// The table of local activity metadata.
  static const String activityTable = 'local_activity';

  /// The manual laps of a local activity, one row per lap.
  static const String lapTable = 'activity_laps';

  /// Created by the first migration and dropped by version 14: sqflite's
  /// own version is the one the migrations follow.
  static const String _tableVersion = 'schema_version';

  /// Ordered schema migrations keyed by the version they upgrade the database
  /// **to**. Migration `n` transforms a database at version `n - 1` into
  /// version `n`.
  ///
  /// Both fresh installs (`onCreate`) and existing databases (`onUpgrade`) run
  /// the same migration steps, so the schema is built by exactly one code path.
  /// To evolve the schema:
  ///   1. add a new entry keyed by the next integer (e.g. `14: _migrateToV14`),
  ///   2. bump [version] to match,
  ///   3. implement the migration with additive, idempotent-friendly DDL
  ///      (e.g. `ALTER TABLE ... ADD COLUMN`).
  /// Never edit a shipped migration — only append new ones. A missing migration
  /// for the target version fails loudly (see [SqliteMigrationRunner]).
  static const SqliteMigrationRunner migrations = SqliteMigrationRunner(
    migrations: {
      1: _migrateToV1,
      2: _migrateToV2,
      3: _migrateToV3,
      4: _migrateToV4,
      5: _migrateToV5,
      6: _migrateToV6,
      7: _migrateToV7,
      8: _migrateToV8,
      9: _migrateToV9,
      10: _migrateToV10,
      11: _migrateToV11,
      12: _migrateToV12,
      13: _migrateToV13,
      14: _migrateToV14,
      15: _migrateToV15,
      16: _migrateToV16,
      17: _migrateToV17,
      18: _migrateToV18,
      19: _migrateToV19,
    },
  );

  /// Initial schema (version 1): the schema-version bookkeeping table and the
  /// local activity metadata table.
  static Future<void> _migrateToV1(Database db) async {
    await db.execute('''
      CREATE TABLE $_tableVersion (
        version INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $activityTable (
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
  }

  /// Schema version 2: adds the optional `idempotency_key` column used for
  /// stable server-side upload de-duplication (health imports derive it from
  /// the source workout UUID; GPS recordings leave it null and fall back to
  /// the record id).
  static Future<void> _migrateToV2(Database db) async {
    await db.execute(
      'ALTER TABLE $activityTable ADD COLUMN idempotency_key TEXT',
    );
  }

  static Future<void> _migrateToV3(Database db) async {
    await db.execute(
      'ALTER TABLE $activityTable ADD COLUMN connection_origin TEXT',
    );
  }

  static Future<void> _migrateToV4(Database db) async {
    await db.execute('ALTER TABLE $activityTable RENAME TO local_activity_v3');
    await db.execute('''
      CREATE TABLE $activityTable (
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
        connection_origin                TEXT
      )
    ''');
    await db.execute('''
      INSERT INTO $activityTable (
        id, activity_type, started_at, ended_at,
        elapsed_duration_seconds, distance_meters,
        average_speed_meters_per_second, point_count,
        gpx_file_name, upload_status, created_at, updated_at,
        uploaded_at, last_upload_attempt_at, last_upload_error_code,
        idempotency_key, connection_origin
      )
      SELECT
        id, activity_type, started_at, ended_at,
        elapsed_duration_seconds, distance_meters,
        average_speed_meters_per_second, point_count,
        gpx_file_name, upload_status, created_at, updated_at,
        uploaded_at, last_upload_attempt_at, last_upload_error_code,
        idempotency_key, connection_origin
      FROM local_activity_v3
    ''');
    await db.execute('DROP TABLE local_activity_v3');
  }

  static Future<void> _migrateToV5(Database db) async {
    await db.execute(
      'ALTER TABLE $activityTable ADD COLUMN connection_profile_id TEXT',
    );
  }

  static Future<void> _migrateToV6(Database db) async {
    await db.execute(
      'ALTER TABLE $activityTable '
      'ADD COLUMN auto_retry_eligible INTEGER NOT NULL DEFAULT 1',
    );
  }

  static Future<void> _migrateToV7(Database db) async {
    await db.execute(
      'ALTER TABLE $activityTable '
      'ADD COLUMN gpx_cleanup_pending INTEGER NOT NULL DEFAULT 0',
    );
  }

  /// Schema version 8: adds the optional richer-summary metrics surfaced in the
  /// post-recording summary and activity details — the fastest observed speed
  /// and total ascent. Both are null for activities recorded before this
  /// migration and for imports without the underlying track data.
  static Future<void> _migrateToV8(Database db) async {
    await db.execute(
      'ALTER TABLE $activityTable '
      'ADD COLUMN max_speed_meters_per_second REAL',
    );
    await db.execute(
      'ALTER TABLE $activityTable ADD COLUMN elevation_gain_meters REAL',
    );
  }

  /// Schema version 9: origin-qualifies `connection_profile_id`.
  ///
  /// Earlier versions stored the raw server account id (e.g. `"1"`) here, which
  /// is only unique within one server. This rewrites every scoped row to the
  /// globally-unique `<origin>#<accountId>` form (see `ConnectionIdentity`), so
  /// a self-hosted and a managed connection that happen to share an account id
  /// can never be treated as the same profile. The rewrite is lossless because
  /// both `connection_origin` and the account id are already present, and the
  /// `#` separator can never occur in a normalized origin. Rows recorded in
  /// guest mode (both columns null) are left untouched.
  static Future<void> _migrateToV9(Database db) async {
    await db.execute(
      'UPDATE $activityTable '
      "SET connection_profile_id = connection_origin || '#' || connection_profile_id "
      'WHERE connection_origin IS NOT NULL AND connection_profile_id IS NOT NULL',
    );
  }

  /// Schema version 10: persists the upload queue's retry state. `attempt_count`
  /// counts consecutive transient failures and `next_attempt_at` is the
  /// earliest time the queue may retry the record by itself (null: no backoff).
  /// Existing rows start with no backoff, so they stay immediately eligible.
  static Future<void> _migrateToV10(Database db) async {
    await db.execute(
      'ALTER TABLE $activityTable '
      'ADD COLUMN attempt_count INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute(
      'ALTER TABLE $activityTable ADD COLUMN next_attempt_at TEXT',
    );
  }

  /// Schema version 11: lets the queue try refused uploads once more. Endurain
  /// v0.22 refuses the unquoted `Idempotency-Key` earlier app versions sent,
  /// which they stored as a permanent failure.
  static Future<void> _migrateToV11(Database db) async {
    await db.execute(
      'UPDATE $activityTable SET auto_retry_eligible = 1 '
      "WHERE upload_status = 'failed' "
      "AND last_upload_error_code = 'activityUploadFailed'",
    );
  }

  /// Schema version 12: adds the time spent moving, the duration the server
  /// shows. It is null for activities recorded before this migration.
  static Future<void> _migrateToV12(Database db) async {
    await db.execute(
      'ALTER TABLE $activityTable ADD COLUMN moving_duration_seconds REAL',
    );
  }

  /// Schema version 13: adds the average heart rate, power and cadence of the
  /// summary shown after a recording. They are null for activities recorded
  /// before this migration and for those without the sensor.
  static Future<void> _migrateToV13(Database db) async {
    for (final column in const [
      'average_heart_rate_bpm',
      'average_power_watts',
      'average_cadence_rpm',
    ]) {
      await db.execute('ALTER TABLE $activityTable ADD COLUMN $column INTEGER');
    }
  }

  static Future<void> _migrateToV14(Database db) async {
    await db.execute('DROP TABLE IF EXISTS $_tableVersion');
  }

  /// Indexes the history's paging order (and the upload queue's) and the
  /// lookups by connection profile.
  static Future<void> _migrateToV15(Database db) async {
    await db.execute(
      'CREATE INDEX local_activity_ended_at_idx ON $activityTable (ended_at)',
    );
    await db.execute(
      'CREATE INDEX local_activity_connection_idx '
      'ON $activityTable (connection_origin, connection_profile_id)',
    );
  }

  /// Schema version 16: adds the id of the server activity whose type is still
  /// to be set after a TCX upload (null: nothing pending). Existing rows have
  /// none pending.
  static Future<void> _migrateToV16(Database db) async {
    await db.execute(
      'ALTER TABLE $activityTable ADD COLUMN pending_type_activity_id TEXT',
    );
  }

  /// Schema version 17: the manual laps of a recording, by record id and lap
  /// index. Activities recorded before this migration have none.
  static Future<void> _migrateToV17(Database db) async {
    await db.execute('''
      CREATE TABLE $lapTable (
        record_id        TEXT    NOT NULL,
        lap_index        INTEGER NOT NULL,
        started_at       TEXT    NOT NULL,
        duration_seconds INTEGER NOT NULL,
        distance_meters  REAL    NOT NULL,
        PRIMARY KEY (record_id, lap_index)
      )
    ''');
  }

  /// Schema version 18: when the recording was paused, as a JSON list of
  /// spans. Null, as for activities recorded before this migration, means the
  /// pauses are not known.
  static Future<void> _migrateToV18(Database db) async {
    await db.execute('ALTER TABLE $activityTable ADD COLUMN pauses TEXT');
  }

  /// Schema version 19: the id and the name of the app that recorded an
  /// imported activity. Both are null for Endurain's own recordings and for
  /// activities stored before this migration.
  static Future<void> _migrateToV19(Database db) async {
    for (final column in const ['origin_app', 'origin_name']) {
      await db.execute('ALTER TABLE $activityTable ADD COLUMN $column TEXT');
    }
  }
}
