import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/uploaded_activity_metrics_service.dart';
import 'package:endurain/features/activity/services/uploaded_activity_type_service.dart';
import 'package:endurain/features/activity/services/uploaded_file_cleanup.dart';

/// Completes what an uploaded activity still needs from the device after the
/// server accepted it: the server's metrics, the server's type and the
/// deletion of its activity file.
///
/// Each step is best effort and keeps its own pending mark on the record, so a
/// step that fails is retried without uploading again.
class UploadedActivityFinisher {
  const UploadedActivityFinisher({
    required UploadedFileCleanup fileCleanup,
    UploadedActivityMetricsService? metrics,
    UploadedActivityTypeService? type,
  }) : _fileCleanup = fileCleanup,
       _metrics = metrics,
       _type = type;

  final UploadedFileCleanup _fileCleanup;
  final UploadedActivityMetricsService? _metrics;
  final UploadedActivityTypeService? _type;

  /// Stores the server's metrics in the just-uploaded [record], then sets the
  /// type of its server activity [serverActivityId] when it needs it, with the
  /// one read of the activity serving both. Returns the record as it ends up.
  Future<LocalActivityRecord> finishUpload({
    required LocalActivityRecord record,
    required String? serverActivityId,
    required LocalActivityRepository repository,
    required DateTime Function() now,
  }) async {
    final metrics = _metrics;
    if (serverActivityId == null || metrics == null) {
      return _applyType(record, repository, now);
    }
    final refreshed = await metrics.refresh(
      record: record,
      serverActivityId: serverActivityId,
      repository: repository,
      now: now,
    );
    return _applyType(
      refreshed.record,
      repository,
      now,
      activity: refreshed.activity,
    );
  }

  /// Retries what the already uploaded [record] waits for, in this order: the
  /// deletion of its activity file, then the setting of its server type.
  Future<LocalActivityRecord> finishPending({
    required LocalActivityRecord record,
    required LocalActivityRepository repository,
    required ActivityRetentionSettingsRepository? retentionRepository,
    required DateTime Function() now,
  }) async {
    return _applyType(
      record.fileCleanupPending
          ? await _retryFileCleanup(
              record,
              repository,
              retentionRepository,
              now,
            )
          : record,
      repository,
      now,
    );
  }

  Future<LocalActivityRecord> _retryFileCleanup(
    LocalActivityRecord record,
    LocalActivityRepository repository,
    ActivityRetentionSettingsRepository? retentionRepository,
    DateTime Function() now,
  ) async {
    final cleanup = await _fileCleanup.run(
      record: record,
      repository: repository,
      retentionRepository: retentionRepository,
    );
    final updated = record.copyWith(
      updatedAt: now().toUtc(),
      fileCleanupPending: cleanup.isPending,
      lastUploadErrorCode: cleanup.error?.code,
    );
    await repository.updateIfPresent(updated);
    return updated;
  }

  Future<LocalActivityRecord> _applyType(
    LocalActivityRecord record,
    LocalActivityRepository repository,
    DateTime Function() now, {
    Map<String, dynamic>? activity,
  }) async =>
      await _type?.apply(
        record: record,
        repository: repository,
        now: now,
        activity: activity,
      ) ??
      record;
}
