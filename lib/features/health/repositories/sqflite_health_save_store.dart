import 'package:endurain/core/utils/sqlite_database_handle.dart';
import 'package:endurain/core/utils/sqlite_migration_runner.dart';
import 'package:endurain/features/health/models/health_pending_save.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

/// The recordings waiting to be saved to Health, in `health_save.db`.
///
/// Kept apart from `activity.db` because the upload service rewrites whole
/// activity rows: a save state stored in them could be overwritten by an
/// older copy of the row. A row exists only while a save is pending.
class SqfliteHealthSaveStore {
  SqfliteHealthSaveStore({
    DatabaseFactory? databaseFactory,
    String? databasePath,
    DateTime Function()? now,
  }) : _databaseFactory = databaseFactory,
       _databasePath = databasePath,
       _now = now ?? DateTime.now;

  static const int _schemaVersion = 2;
  static const String _dbFileName = 'health_save.db';

  /// Created by the first migration and dropped by version 2: sqflite's own
  /// version is the one the migrations follow.
  static const String _tableVersion = 'schema_version';
  static const String _tablePending = 'pending_saves';

  final DatabaseFactory? _databaseFactory;
  final String? _databasePath;
  final DateTime Function() _now;

  late final SqliteDatabaseHandle _database = SqliteDatabaseHandle(
    fileName: _dbFileName,
    schemaVersion: _schemaVersion,
    migrationRunner: SqliteMigrationRunner(
      migrations: {1: _migrateToV1, 2: _migrateToV2},
    ),
    databaseFactory: _databaseFactory,
    databasePath: _databasePath,
  );

  /// Closes the underlying database; a later call reopens it.
  @visibleForTesting
  Future<void> close() => _database.close();

  Future<void> _migrateToV1(Database db) async {
    await db.execute('''
      CREATE TABLE $_tableVersion (
        id      INTEGER PRIMARY KEY,
        version INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $_tablePending (
        activity_id     TEXT PRIMARY KEY,
        attempt_count   INTEGER NOT NULL DEFAULT 0,
        next_attempt_at TEXT,
        created_at      TEXT NOT NULL
      )
    ''');
  }

  Future<void> _migrateToV2(Database db) async {
    await db.execute('DROP TABLE IF EXISTS $_tableVersion');
  }

  /// Adds [activityId] as pending; a recording already pending keeps its
  /// state.
  Future<void> add(String activityId) async {
    final db = await _database.open();
    await db.insert(_tablePending, {
      'activity_id': activityId,
      'attempt_count': 0,
      'created_at': _now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<bool> contains(String activityId) async {
    final db = await _database.open();
    final rows = await db.query(
      _tablePending,
      columns: ['activity_id'],
      where: 'activity_id = ?',
      whereArgs: [activityId],
    );
    return rows.isNotEmpty;
  }

  /// The pending saves, oldest first.
  Future<List<HealthPendingSave>> list() async {
    final db = await _database.open();
    final rows = await db.query(_tablePending, orderBy: 'created_at ASC');
    return [
      for (final row in rows)
        HealthPendingSave(
          activityId: row['activity_id']! as String,
          attemptCount: row['attempt_count']! as int,
          nextAttemptAt: switch (row['next_attempt_at']) {
            final String value => DateTime.parse(value),
            _ => null,
          },
        ),
    ];
  }

  /// Records a failed attempt of [activityId]: [attemptCount] failures so
  /// far, retried no earlier than [nextAttemptAt].
  Future<void> recordFailure(
    String activityId, {
    required int attemptCount,
    required DateTime nextAttemptAt,
  }) async {
    final db = await _database.open();
    await db.update(
      _tablePending,
      {
        'attempt_count': attemptCount,
        'next_attempt_at': nextAttemptAt.toUtc().toIso8601String(),
      },
      where: 'activity_id = ?',
      whereArgs: [activityId],
    );
  }

  Future<void> remove(String activityId) async {
    final db = await _database.open();
    await db.delete(
      _tablePending,
      where: 'activity_id = ?',
      whereArgs: [activityId],
    );
  }

  Future<void> deleteAll() async {
    final db = await _database.open();
    await db.delete(_tablePending);
  }
}
