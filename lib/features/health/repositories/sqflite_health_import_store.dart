import 'package:endurain/core/utils/sqlite_database_handle.dart';
import 'package:endurain/features/health/models/health_imported_workout.dart';
import 'package:endurain/features/health/repositories/health_import_database.dart';
import 'package:endurain/features/health/repositories/health_import_store.dart';
import 'package:sqflite/sqflite.dart';

/// SQLite-backed [HealthImportStore], in the database of the health imports
/// (see [healthImportDatabase]).
class SqfliteHealthImportStore implements HealthImportStore {
  SqfliteHealthImportStore({
    SqliteDatabaseHandle? database,
    DateTime Function()? now,
  }) : _database = database ?? healthImportDatabase(),
       _now = now ?? DateTime.now;

  static const String _tableImported = importedWorkoutsTable;
  static const String _tableSync = workoutSyncStateTable;

  final SqliteDatabaseHandle _database;
  final DateTime Function() _now;

  Future<Database> _open() => _database.open();

  // ── HealthImportStore ───────────────────────────────────────────────────

  @override
  Future<bool> isImported({
    required String profileId,
    required String sourceId,
  }) async {
    return await localActivityIdFor(profileId: profileId, sourceId: sourceId) !=
        null;
  }

  @override
  Future<String?> localActivityIdFor({
    required String profileId,
    required String sourceId,
  }) async {
    final db = await _open();
    final rows = await db.query(
      _tableImported,
      columns: ['local_activity_id'],
      where: 'profile_id = ? AND source_id = ?',
      whereArgs: [profileId, sourceId],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return rows.first['local_activity_id'] as String?;
    }
    return null;
  }

  @override
  Future<List<({String profileId, String localActivityId})>> importsForSource(
    String sourceId,
  ) async {
    final db = await _open();
    final rows = await db.query(
      _tableImported,
      columns: ['profile_id', 'local_activity_id'],
      where: 'source_id = ?',
      whereArgs: [sourceId],
    );
    return [
      for (final row in rows)
        (
          profileId: row['profile_id'] as String,
          localActivityId: row['local_activity_id'] as String,
        ),
    ];
  }

  @override
  Future<void> reassignImportProfile({
    required String sourceId,
    required String fromProfileId,
    required String toProfileId,
  }) async {
    if (fromProfileId == toProfileId) {
      return;
    }
    final db = await _open();
    await db.transaction((txn) async {
      // Clear any stale target row so re-keying can never hit the
      // (profile_id, source_id) primary key constraint.
      await txn.delete(
        _tableImported,
        where: 'profile_id = ? AND source_id = ?',
        whereArgs: [toProfileId, sourceId],
      );
      await txn.update(
        _tableImported,
        {'profile_id': toProfileId},
        where: 'profile_id = ? AND source_id = ?',
        whereArgs: [fromProfileId, sourceId],
      );
    });
  }

  @override
  Future<List<String>> listProfileIds() async {
    final db = await _open();
    final rows = await db.rawQuery(
      'SELECT profile_id FROM $_tableImported '
      'UNION SELECT profile_id FROM $_tableSync',
    );
    return [for (final row in rows) row['profile_id']! as String];
  }

  @override
  Future<void> reassignProfile({
    required String fromProfileId,
    required String toProfileId,
  }) async {
    if (fromProfileId == toProfileId) {
      return;
    }
    final db = await _open();
    await db.transaction((txn) async {
      // Drop the target's rows for the sources being moved, so the re-key can
      // never hit the (profile_id, source_id) primary key.
      await txn.delete(
        _tableImported,
        where:
            'profile_id = ? AND source_id IN '
            '(SELECT source_id FROM $_tableImported WHERE profile_id = ?)',
        whereArgs: [toProfileId, fromProfileId],
      );
      await txn.update(
        _tableImported,
        {'profile_id': toProfileId},
        where: 'profile_id = ?',
        whereArgs: [fromProfileId],
      );

      // Merged in Dart rather than with an UPSERT, which needs SQLite 3.24+
      // (unavailable on Android API 26–27).
      final syncRows = await txn.query(
        _tableSync,
        where: 'profile_id IN (?, ?)',
        whereArgs: [fromProfileId, toProfileId],
      );
      final timestamps = [
        for (final row in syncRows)
          if (DateTime.tryParse(row['last_sync_at']! as String) case final at?)
            at.toUtc(),
      ];
      await txn.delete(
        _tableSync,
        where: 'profile_id IN (?, ?)',
        whereArgs: [fromProfileId, toProfileId],
      );
      if (timestamps.isNotEmpty) {
        final latest = timestamps.reduce((a, b) => a.isAfter(b) ? a : b);
        await txn.insert(_tableSync, {
          'profile_id': toProfileId,
          'last_sync_at': latest.toIso8601String(),
        });
      }
    });
  }

  @override
  Future<void> markImported({
    required String profileId,
    required String sourceId,
    required String localActivityId,
  }) async {
    final db = await _open();
    await db.insert(_tableImported, {
      'profile_id': profileId,
      'source_id': sourceId,
      'local_activity_id': localActivityId,
      'imported_at': _now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> removeByLocalActivityId(String localActivityId) async {
    final db = await _open();
    await db.delete(
      _tableImported,
      where: 'local_activity_id = ?',
      whereArgs: [localActivityId],
    );
  }

  @override
  Future<void> deleteAll() async {
    final db = await _open();
    await db.transaction((txn) async {
      await txn.delete(_tableImported);
      await txn.delete(_tableSync);
    });
  }

  @override
  Future<void> clearForProfile(String profileId) async {
    final db = await _open();
    await db.transaction((txn) async {
      await txn.delete(
        _tableImported,
        where: 'profile_id = ?',
        whereArgs: [profileId],
      );
      await txn.delete(
        _tableSync,
        where: 'profile_id = ?',
        whereArgs: [profileId],
      );
    });
  }

  @override
  Future<List<HealthImportedWorkout>> listImported({
    required String profileId,
    required int offset,
    required int limit,
  }) async {
    final db = await _open();
    final rows = await db.query(
      _tableImported,
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'imported_at DESC',
      offset: offset,
      limit: limit,
    );
    return rows
        .map(
          (row) => HealthImportedWorkout(
            sourceId: row['source_id'] as String,
            localActivityId: row['local_activity_id'] as String,
            importedAt: DateTime.parse(row['imported_at'] as String).toUtc(),
          ),
        )
        .toList();
  }

  @override
  Future<DateTime?> lastSyncAt(String profileId) async {
    final db = await _open();
    final rows = await db.query(
      _tableSync,
      columns: ['last_sync_at'],
      where: 'profile_id = ?',
      whereArgs: [profileId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final raw = rows.first['last_sync_at'] as String?;
    if (raw == null) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  @override
  Future<void> setLastSyncAt(String profileId, DateTime at) async {
    final db = await _open();
    await db.insert(_tableSync, {
      'profile_id': profileId,
      'last_sync_at': at.toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
