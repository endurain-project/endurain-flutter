import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/sqlite_database_handle.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/models/health_metric_sync_state.dart';
import 'package:endurain/features/health/repositories/health_import_database.dart';
import 'package:endurain/features/health/repositories/health_metric_store.dart';
import 'package:sqflite/sqflite.dart';

/// SQLite-backed [HealthMetricStore], in the database of the health imports
/// (see [healthImportDatabase]).
class SqfliteHealthMetricStore implements HealthMetricStore {
  const SqfliteHealthMetricStore({required this._database});

  final SqliteDatabaseHandle _database;

  @override
  Future<List<HealthMetricEntry>> entries(
    String profileId, {
    required CalendarDay first,
    required CalendarDay last,
  }) async {
    final db = await _database.open();
    final rows = await db.query(
      healthMetricDaysTable,
      where: 'profile_id = ? AND day BETWEEN ? AND ?',
      whereArgs: [profileId, '$first', '$last'],
    );
    return _entries(rows);
  }

  @override
  Future<List<HealthMetricEntry>> list(
    String profileId, {
    required int offset,
    required int limit,
  }) async {
    final db = await _database.open();
    final rows = await db.query(
      healthMetricDaysTable,
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'day DESC, kind, origin_app',
      offset: offset,
      limit: limit,
    );
    return _entries(rows);
  }

  @override
  Future<bool> hasRefused(String profileId) async {
    final db = await _database.open();
    final rows = await db.query(
      healthMetricDaysTable,
      columns: ['day'],
      where: 'profile_id = ? AND error_code IS NOT NULL',
      whereArgs: [profileId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  @override
  Future<void> save(String profileId, List<HealthMetricEntry> entries) async {
    final db = await _database.open();
    final batch = db.batch();
    for (final entry in entries) {
      batch.insert(healthMetricDaysTable, {
        'profile_id': profileId,
        'kind': entry.kind.name,
        'day': '${entry.day}',
        'origin_app': entry.key.originApp,
        'origin_name': entry.originName,
        'value': entry.value,
        'hash': entry.hash,
        'error_code': entry.error?.name,
        'updated_at': entry.updatedAt.toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> delete(String profileId, HealthMetricKey key) async {
    final db = await _database.open();
    await db.delete(
      healthMetricDaysTable,
      where: 'profile_id = ? AND day = ? AND kind = ? AND origin_app = ?',
      whereArgs: [profileId, '${key.day}', key.kind.name, key.originApp],
    );
  }

  @override
  Future<HealthMetricSyncState> syncState(String profileId) async {
    final db = await _database.open();
    final rows = await db.query(
      healthMetricSyncTable,
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );
    if (rows.isEmpty) return (lastImportAt: null, walk: null);
    final row = rows.single;
    final first = CalendarDay.tryParse(row['walked_first']);
    final last = CalendarDay.tryParse(row['walked_last']);
    final names = (row['walked_kinds'] as String? ?? '').split(',');
    return (
      lastImportAt: DateTime.tryParse(row['last_import_at'] as String? ?? ''),
      walk: first == null || last == null
          ? null
          : (
              first: first,
              last: last,
              kinds: {
                for (final kind in HealthMetricKind.values)
                  if (names.contains(kind.name)) kind,
              },
            ),
    );
  }

  @override
  Future<void> setSyncState(
    String profileId,
    HealthMetricSyncState state,
  ) async {
    final db = await _database.open();
    final walk = state.walk;
    await db.insert(healthMetricSyncTable, {
      'profile_id': profileId,
      'last_import_at': state.lastImportAt?.toUtc().toIso8601String(),
      'walked_first': walk == null ? null : '${walk.first}',
      'walked_last': walk == null ? null : '${walk.last}',
      'walked_kinds': walk?.kinds.map((kind) => kind.name).join(','),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> deleteAll() async {
    final db = await _database.open();
    await db.transaction((txn) async {
      await txn.delete(healthMetricDaysTable);
      await txn.delete(healthMetricSyncTable);
    });
  }

  /// [rows] as entries, without those this version cannot read (written by a
  /// newer one that knows more kinds): they are only sent again.
  static List<HealthMetricEntry> _entries(List<Map<String, Object?>> rows) => [
    for (final row in rows)
      if ((
            HealthMetricKind.values.asNameMap()[row['kind']],
            CalendarDay.tryParse(row['day']),
          )
          case (final kind?, final day?))
        HealthMetricEntry(
          key: (kind: kind, day: day, originApp: row['origin_app']! as String),
          originName: row['origin_name'] as String?,
          value: (row['value']! as num).toDouble(),
          hash: row['hash']! as String,
          updatedAt: DateTime.parse(row['updated_at']! as String),
          error: appErrorCodeByName(row['error_code']),
        ),
  ];
}
