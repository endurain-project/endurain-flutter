import 'dart:io';

import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_store.dart';

/// Test-only listing and reading helpers; production code pages through `listPage` or uses
/// the upload-queue query.
extension LocalActivityStoreListing on LocalActivityStore {
  /// Every record of every account, newest-first.
  Future<List<LocalActivityRecord>> list() => listAll();

  /// Every record whose upload status is in [statuses], oldest-first.
  Future<List<LocalActivityRecord>> listByUploadStatus(
    Set<LocalActivityUploadStatus> statuses,
  ) async {
    final records = await list();
    return records.where((r) => statuses.contains(r.uploadStatus)).toList()
      ..sort((a, b) => a.endedAt.compareTo(b.endedAt));
  }
}

extension LocalActivityRepositoryListing on LocalActivityRepository {
  /// The text of [record]'s stored activity file.
  Future<String> readActivityFileContents(LocalActivityRecord record) async =>
      File(await readActivityFilePath(record)).readAsString();

  /// Every record of every account, newest-first.
  Future<List<LocalActivityRecord>> list() => listAll();

  /// Every record whose upload status is in [statuses], oldest-first.
  Future<List<LocalActivityRecord>> listByUploadStatus(
    Set<LocalActivityUploadStatus> statuses,
  ) async {
    final records = await list();
    return records.where((r) => statuses.contains(r.uploadStatus)).toList()
      ..sort((a, b) => a.endedAt.compareTo(b.endedAt));
  }
}
