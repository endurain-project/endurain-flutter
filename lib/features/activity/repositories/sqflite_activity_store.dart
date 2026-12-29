import 'dart:convert';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/time_span.dart';
import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/core/utils/sqlite_database_handle.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/repositories/activity_database_schema.dart';
import 'package:endurain/features/activity/repositories/local_activity_store.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

/// SQLite-backed [LocalActivityStore] implemented with sqflite.
///
/// Inject a custom databaseFactory and databasePath in tests:
/// ```dart
/// SqfliteActivityStore(
///   databaseFactory: databaseFactoryFfi,
///   databasePath: inMemoryDatabasePath,
/// )
/// ```
class SqfliteActivityStore implements LocalActivityStore {
  SqfliteActivityStore({DatabaseFactory? databaseFactory, String? databasePath})
    : _databaseFactory = databaseFactory,
      _databasePath = databasePath;

  static const String _dbFileName = 'activity.db';
  static const String _tableActivity = ActivityDatabaseSchema.activityTable;
  static const String _tableLaps = ActivityDatabaseSchema.lapTable;

  final DatabaseFactory? _databaseFactory;
  final String? _databasePath;

  late final SqliteDatabaseHandle _database = SqliteDatabaseHandle(
    fileName: _dbFileName,
    schemaVersion: ActivityDatabaseSchema.version,
    migrationRunner: ActivityDatabaseSchema.migrations,
    databaseFactory: _databaseFactory,
    databasePath: _databasePath,
  );

  Future<Database> _open() => _database.open();

  @override
  Future<LocalActivityRecord?> get(String id) async {
    final db = await _open();
    final rows = await db.query(
      _tableActivity,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  @override
  Future<List<LocalActivityRecord>> getByIds(Set<String> ids) async {
    if (ids.isEmpty) return const [];
    final db = await _open();
    final placeholders = List.filled(ids.length, '?').join(', ');
    final rows = await db.query(
      _tableActivity,
      where: 'id IN ($placeholders)',
      whereArgs: ids.toList(),
    );
    return rows.map(_fromRow).toList();
  }

  @override
  Future<void> upsert(LocalActivityRecord record) async {
    final db = await _open();
    await db.insert(
      _tableActivity,
      _toRow(record),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> upsertWithLaps(
    LocalActivityRecord record,
    List<RecordingLap> laps,
  ) async {
    final db = await _open();
    await db.transaction((txn) async {
      await txn.insert(
        _tableActivity,
        _toRow(record),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete(
        _tableLaps,
        where: 'record_id = ?',
        whereArgs: [record.id],
      );
      for (final (index, lap) in laps.indexed) {
        await txn.insert(_tableLaps, {
          'record_id': record.id,
          'lap_index': index,
          'started_at': lap.startedAt.toUtcIso8601(),
          'duration_seconds': lap.durationSeconds,
          'distance_meters': lap.distanceMeters,
        });
      }
    });
  }

  @override
  Future<List<RecordingLap>> getLaps(String id) async {
    final db = await _open();
    final rows = await db.query(
      _tableLaps,
      where: 'record_id = ?',
      whereArgs: [id],
      orderBy: 'lap_index ASC',
    );
    return [
      for (final row in rows)
        RecordingLap(
          number: (row['lap_index']! as int) + 1,
          startedAt: jsonDateTime(row['started_at'])!,
          durationSeconds: row['duration_seconds']! as int,
          distanceMeters: (row['distance_meters']! as num).toDouble(),
        ),
    ];
  }

  @override
  Future<bool> updateIfPresent(LocalActivityRecord record) async {
    final db = await _open();
    return await db.update(
          _tableActivity,
          _toRow(record),
          where: 'id = ?',
          whereArgs: [record.id],
        ) >
        0;
  }

  @override
  Future<void> delete(String id) async {
    final db = await _open();
    await db.transaction((txn) async {
      await txn.delete(_tableLaps, where: 'record_id = ?', whereArgs: [id]);
      await txn.delete(_tableActivity, where: 'id = ?', whereArgs: [id]);
    });
  }

  @override
  Future<void> deleteAll() async {
    final db = await _open();
    await db.transaction((txn) async {
      await txn.delete(_tableLaps);
      await txn.delete(_tableActivity);
    });
  }

  @override
  Future<List<LocalActivityRecord>> listPage({
    required int offset,
    required int limit,
    required ConnectionProfile? profile,
  }) async {
    final db = await _open();
    // Mirrors [LocalActivityRecord.isVisibleTo].
    const unassigned =
        'connection_origin IS NULL AND connection_profile_id IS NULL';
    final rows = await db.query(
      _tableActivity,
      where: profile == null
          ? unassigned
          : '($unassigned) OR '
                '(connection_origin = ? AND connection_profile_id = ?)',
      whereArgs: profile == null ? null : [profile.origin, profile.id],
      orderBy: 'ended_at DESC',
      limit: limit,
      offset: offset,
    );
    return rows.map(_fromRow).toList();
  }

  @override
  Future<List<LocalActivityRecord>> listAll() async {
    final db = await _open();
    final rows = await db.query(_tableActivity, orderBy: 'ended_at DESC');
    return rows.map(_fromRow).toList();
  }

  @override
  Future<int> count() async {
    final db = await _open();
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM $_tableActivity',
    );
    return result.first['c'] as int? ?? 0;
  }

  @override
  Future<int> bindUnassignedToProfile({
    required String origin,
    required String profileId,
    required DateTime updatedAt,
  }) async {
    final db = await _open();
    return db.update(_tableActivity, {
      'connection_origin': origin,
      'connection_profile_id': profileId,
      'updated_at': updatedAt.toUtcIso8601(),
    }, where: 'connection_origin IS NULL AND connection_profile_id IS NULL');
  }

  @override
  Future<int> bindRecordToProfile({
    required String id,
    required String origin,
    required String profileId,
    required DateTime updatedAt,
  }) async {
    final db = await _open();
    return db.update(
      _tableActivity,
      {
        'connection_origin': origin,
        'connection_profile_id': profileId,
        'updated_at': updatedAt.toUtcIso8601(),
      },
      where:
          'id = ? AND connection_origin IS NULL '
          'AND connection_profile_id IS NULL',
      whereArgs: [id],
    );
  }

  @override
  Future<List<String>> listConnectionProfileIds({
    required String origin,
  }) async {
    final db = await _open();
    final rows = await db.query(
      _tableActivity,
      distinct: true,
      columns: ['connection_profile_id'],
      where: 'connection_origin = ? AND connection_profile_id IS NOT NULL',
      whereArgs: [origin],
    );
    return [for (final row in rows) row['connection_profile_id']! as String];
  }

  @override
  Future<int> rebindConnectionProfile({
    required String origin,
    required String fromProfileId,
    required String toProfileId,
    required DateTime updatedAt,
  }) async {
    if (fromProfileId == toProfileId) {
      return 0;
    }
    final db = await _open();
    return db.update(
      _tableActivity,
      {
        'connection_profile_id': toProfileId,
        'updated_at': updatedAt.toUtcIso8601(),
      },
      where: 'connection_origin = ? AND connection_profile_id = ?',
      whereArgs: [origin, fromProfileId],
    );
  }

  @override
  Future<List<LocalActivityRecord>> listUploadQueueCandidates() async {
    final db = await _open();
    final rows = await db.query(
      _tableActivity,
      where:
          'upload_status = ? '
          'OR (upload_status = ? AND auto_retry_eligible = 1) '
          'OR gpx_cleanup_pending = 1 '
          'OR pending_type_activity_id IS NOT NULL',
      whereArgs: [
        LocalActivityUploadStatus.pending.toJson(),
        LocalActivityUploadStatus.failed.toJson(),
      ],
      orderBy: 'ended_at ASC',
    );
    return rows.map(_fromRow).toList();
  }

  @visibleForTesting
  Future<void> close() async {
    await _database.close();
  }

  Map<String, Object?> _toRow(LocalActivityRecord r) {
    return {
      'id': r.id,
      'activity_type': r.activityType.apiValue,
      'started_at': r.startedAt.toUtcIso8601(),
      'ended_at': r.endedAt.toUtcIso8601(),
      'elapsed_duration_seconds': r.elapsedDurationSeconds,
      'moving_duration_seconds': r.movingDurationSeconds,
      'distance_meters': r.distanceMeters,
      'average_speed_meters_per_second': r.averageSpeedMetersPerSecond,
      'max_speed_meters_per_second': r.maxSpeedMetersPerSecond,
      'elevation_gain_meters': r.elevationGainMeters,
      'average_heart_rate_bpm': r.averageHeartRateBpm,
      'average_power_watts': r.averagePowerWatts,
      'average_cadence_rpm': r.averageCadenceRpm,
      'point_count': r.pointCount,
      'gpx_file_name': r.activityFileName,
      'upload_status': r.uploadStatus.toJson(),
      'created_at': r.createdAt.toUtcIso8601(),
      'updated_at': r.updatedAt.toUtcIso8601(),
      'uploaded_at': r.uploadedAt?.toUtcIso8601(),
      'last_upload_attempt_at': r.lastUploadAttemptAt?.toUtcIso8601(),
      'last_upload_error_code': r.lastUploadErrorCode?.name,
      'auto_retry_eligible': r.autoRetryEligible ? 1 : 0,
      'gpx_cleanup_pending': r.fileCleanupPending ? 1 : 0,
      'attempt_count': r.uploadAttemptCount,
      'next_attempt_at': r.nextUploadAttemptAt?.toUtcIso8601(),
      'pending_type_activity_id': r.pendingServerTypeActivityId,
      'idempotency_key': r.idempotencyKey,
      'connection_origin': r.connectionOrigin,
      'connection_profile_id': r.connectionProfileId,
      'origin_app': r.originApp,
      'origin_name': r.originName,
      'pauses': switch (r.pauses) {
        final pauses? => jsonEncode(timeSpansToJson(pauses)),
        null => null,
      },
    };
  }

  LocalActivityRecord _fromRow(Map<String, Object?> row) {
    return LocalActivityRecord(
      id: row['id'] as String,
      activityType: ActivityType.fromApiValue(jsonString(row['activity_type'])),
      startedAt: jsonDateTime(row['started_at'])!,
      endedAt: jsonDateTime(row['ended_at'])!,
      elapsedDurationSeconds: row['elapsed_duration_seconds'] as int,
      movingDurationSeconds: (row['moving_duration_seconds'] as num?)
          ?.toDouble(),
      distanceMeters: (row['distance_meters'] as num).toDouble(),
      averageSpeedMetersPerSecond:
          (row['average_speed_meters_per_second'] as num?)?.toDouble(),
      maxSpeedMetersPerSecond: (row['max_speed_meters_per_second'] as num?)
          ?.toDouble(),
      elevationGainMeters: (row['elevation_gain_meters'] as num?)?.toDouble(),
      averageHeartRateBpm: row['average_heart_rate_bpm'] as int?,
      averagePowerWatts: row['average_power_watts'] as int?,
      averageCadenceRpm: row['average_cadence_rpm'] as int?,
      pointCount: row['point_count'] as int,
      activityFileName: row['gpx_file_name'] as String,
      uploadStatus: LocalActivityUploadStatus.fromJson(row['upload_status']),
      createdAt: jsonDateTime(row['created_at'])!,
      updatedAt: jsonDateTime(row['updated_at'])!,
      uploadedAt: jsonDateTime(row['uploaded_at']),
      lastUploadAttemptAt: jsonDateTime(row['last_upload_attempt_at']),
      lastUploadErrorCode: _errorCode(row['last_upload_error_code']),
      autoRetryEligible: (row['auto_retry_eligible'] as int? ?? 1) == 1,
      fileCleanupPending: (row['gpx_cleanup_pending'] as int? ?? 0) == 1,
      uploadAttemptCount: row['attempt_count'] as int? ?? 0,
      nextUploadAttemptAt: jsonDateTime(row['next_attempt_at']),
      pendingServerTypeActivityId: row['pending_type_activity_id'] as String?,
      idempotencyKey: row['idempotency_key'] as String?,
      connectionOrigin: row['connection_origin'] as String?,
      connectionProfileId: row['connection_profile_id'] as String?,
      originApp: row['origin_app'] as String?,
      originName: row['origin_name'] as String?,
      pauses: switch (row['pauses']) {
        final String pauses => timeSpansFromJson(jsonDecode(pauses)),
        _ => null,
      },
    );
  }

  AppErrorCode? _errorCode(Object? value) => appErrorCodeByName(value);
}
