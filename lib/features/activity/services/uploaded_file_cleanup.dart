import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';

/// Deletes the activity file of an uploaded activity when the user does not
/// keep uploaded files and nothing else still reads it.
class UploadedFileCleanup {
  const UploadedFileCleanup({this.isFileStillNeeded});

  /// Whether another feature still reads the activity file of the record with
  /// this id (a save to Health that has not run yet). While it does, the file
  /// stays and its cleanup stays pending.
  final Future<bool> Function(String recordId)? isFileStillNeeded;

  /// Deletes the activity file of the uploaded [record] unless it is retained
  /// or still needed. Never throws: a failed deletion is returned as the
  /// outcome's [UploadedFileCleanupOutcome.error].
  Future<UploadedFileCleanupOutcome> run({
    required LocalActivityRecord record,
    required LocalActivityRepository repository,
    ActivityRetentionSettingsRepository? retentionRepository,
  }) async {
    try {
      if (await retentionRepository?.isRetainUploadedFilesEnabled() ?? true) {
        return const UploadedFileCleanupOutcome.done();
      }
      if (await isFileStillNeeded?.call(record.id) ?? false) {
        return const UploadedFileCleanupOutcome.pending();
      }
      await repository.deleteActivityFile(record);
      return const UploadedFileCleanupOutcome.done();
    } catch (error) {
      return UploadedFileCleanupOutcome.pending(
        AppException(AppErrorCode.activityGpxCleanupFailed, cause: error),
      );
    }
  }
}

/// What became of an uploaded record's activity file.
class UploadedFileCleanupOutcome {
  /// The file is gone, or it is kept for good.
  const UploadedFileCleanupOutcome.done() : isPending = false, error = null;

  /// The file is still on the device and must be deleted later.
  const UploadedFileCleanupOutcome.pending([this.error]) : isPending = true;

  /// Whether the file must be deleted later.
  final bool isPending;

  /// Why the deletion failed, when it did.
  final AppException? error;
}
