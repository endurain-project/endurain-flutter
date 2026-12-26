import 'dart:async';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';

/// A finished recording that is stored and waits for its upload.
final savedRecord = LocalActivityRecord(
  id: 'saved',
  activityType: ActivityType.run,
  startedAt: DateTime.utc(2026, 6, 3, 9),
  endedAt: DateTime.utc(2026, 6, 3, 10),
  elapsedDurationSeconds: 3600,
  distanceMeters: 10000,
  pointCount: 2,
  activityFileName: 'saved.gpx',
  uploadStatus: LocalActivityUploadStatus.pending,
  createdAt: DateTime.utc(2026, 6, 3, 10),
  updatedAt: DateTime.utc(2026, 6, 3, 10),
);

/// Holds [savedRecord] without touching any storage.
class SavedRecordRepository extends LocalActivityRepository {
  final List<String> deleted = [];

  /// Thrown by [delete] when set.
  AppException? deleteError;

  @override
  Future<LocalActivityRecord?> get(String id) async =>
      id == savedRecord.id ? savedRecord : null;

  @override
  Future<void> delete(String id) async {
    if (deleteError case final error?) {
      throw error;
    }
    deleted.add(id);
  }
}

/// Finishes an upload when the test completes [result].
class GatedUploadService extends ActivityUploadService {
  Completer<LocalActivityRecord> result = Completer();
  int attempts = 0;

  @override
  Future<LocalActivityRecord> performUploadAttempt({
    required LocalActivityRecord record,
    required LocalActivityRepository repository,
    ActivityRetentionSettingsRepository? retentionRepository,
    DateTime Function()? now,
  }) {
    attempts += 1;
    return result.future;
  }
}
