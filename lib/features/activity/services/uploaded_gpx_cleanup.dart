import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';

/// Deletes the GPX of an uploaded activity when the user does not keep
/// uploaded files and nothing else still reads it.
class UploadedGpxCleanup {
  const UploadedGpxCleanup({this.isGpxStillNeeded});

  /// Whether another feature still reads the GPX of the record with this id
  /// (a save to Health that has not run yet). While it does, the file stays
  /// and its cleanup stays pending.
  final Future<bool> Function(String recordId)? isGpxStillNeeded;

  /// Deletes the GPX of the uploaded [record] unless it is retained or still
  /// needed. Never throws: a failed deletion is returned as the outcome's
  /// [UploadedGpxCleanupOutcome.error].
  Future<UploadedGpxCleanupOutcome> run({
    required LocalActivityRecord record,
    required LocalActivityRepository repository,
    ActivityRetentionSettingsRepository? retentionRepository,
  }) async {
    try {
      if (await retentionRepository?.isRetainUploadedGpxEnabled() ?? true) {
        return const UploadedGpxCleanupOutcome.done();
      }
      if (await isGpxStillNeeded?.call(record.id) ?? false) {
        return const UploadedGpxCleanupOutcome.pending();
      }
      await repository.deleteGpx(record);
      return const UploadedGpxCleanupOutcome.done();
    } catch (error) {
      return UploadedGpxCleanupOutcome.pending(
        AppException(AppErrorCode.activityGpxCleanupFailed, cause: error),
      );
    }
  }
}

/// What became of an uploaded record's GPX.
class UploadedGpxCleanupOutcome {
  /// The file is gone, or it is kept for good.
  const UploadedGpxCleanupOutcome.done() : isPending = false, error = null;

  /// The file is still on the device and must be deleted later.
  const UploadedGpxCleanupOutcome.pending([this.error]) : isPending = true;

  /// Whether the file must be deleted later.
  final bool isPending;

  /// Why the deletion failed, when it did.
  final AppException? error;
}
