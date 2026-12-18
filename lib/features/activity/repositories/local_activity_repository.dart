import 'dart:io';

import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/repositories/local_activity_store.dart';
import 'package:endurain/features/activity/repositories/sqflite_activity_store.dart';
import 'package:endurain/features/activity/services/local_activity_file_storage.dart';
import 'package:flutter/foundation.dart';

/// Facade that combines metadata storage (delegated to [LocalActivityStore])
/// with activity file I/O owned by [LocalActivityFileStorage].
class LocalActivityRepository {
  LocalActivityRepository({
    Future<Directory> Function()? supportDirectoryProvider,
    LocalActivityFileStorage? fileStorage,
    LocalActivityStore? store,
  }) : _fileStorage =
           fileStorage ??
           LocalActivityFileStorage(
             supportDirectoryProvider: supportDirectoryProvider,
           ),
       _store = store ?? SqfliteActivityStore();

  final LocalActivityFileStorage _fileStorage;
  final LocalActivityStore _store;

  Future<LocalActivityRecord?> get(String id) => _store.get(id);

  Future<List<LocalActivityRecord>> getByIds(Set<String> ids) =>
      _store.getByIds(ids);

  /// Writes [contents] as the [format] activity file for [id] and returns the
  /// stored file name.
  Future<String> writeActivityFile({
    required String id,
    required ActivityFileFormat format,
    required String contents,
  }) => _fileStorage.write(id: id, format: format, contents: contents);

  /// Writes the GPX document [chunks] yields; see
  /// [LocalActivityFileStorage.writeChunks].
  Future<String> writeGpxChunks({
    required String id,
    required Stream<String> chunks,
  }) => _fileStorage.writeChunks(
    id: id,
    format: ActivityFileFormat.gpx,
    chunks: chunks,
  );

  Future<String> readActivityFilePath(LocalActivityRecord record) =>
      _fileStorage.readFilePath(record.activityFileName);

  Future<String> readActivityFileContents(LocalActivityRecord record) =>
      _fileStorage.read(record.activityFileName);

  Future<bool> hasActivityFile(LocalActivityRecord record) =>
      _fileStorage.exists(record.activityFileName);

  Future<void> deleteActivityFile(LocalActivityRecord record) =>
      _fileStorage.delete(record.activityFileName);

  Future<void> upsert(LocalActivityRecord record) => _store.upsert(record);

  /// See [LocalActivityStore.upsertWithLaps].
  Future<void> upsertWithLaps(
    LocalActivityRecord record,
    List<RecordingLap> laps,
  ) => _store.upsertWithLaps(record, laps);

  /// See [LocalActivityStore.getLaps].
  Future<List<RecordingLap>> getLaps(String id) => _store.getLaps(id);

  Future<bool> updateIfPresent(LocalActivityRecord record) =>
      _store.updateIfPresent(record);

  /// See [LocalActivityStore.listPage].
  Future<List<LocalActivityRecord>> listPage({
    required int offset,
    required int limit,
    required ConnectionProfile? profile,
  }) => _store.listPage(offset: offset, limit: limit, profile: profile);

  /// See [LocalActivityStore.listUploadQueueCandidates].
  Future<List<LocalActivityRecord>> listUploadQueueCandidates() =>
      _store.listUploadQueueCandidates();

  @visibleForTesting
  Future<int> count() => _store.count();

  /// See [LocalActivityStore.listAll].
  @visibleForTesting
  Future<List<LocalActivityRecord>> listAll() => _store.listAll();

  Future<int> bindUnassignedToProfile({
    required String origin,
    required String profileId,
    required DateTime updatedAt,
  }) => _store.bindUnassignedToProfile(
    origin: origin,
    profileId: profileId,
    updatedAt: updatedAt,
  );

  Future<int> bindRecordToProfile({
    required String id,
    required String origin,
    required String profileId,
    required DateTime updatedAt,
  }) => _store.bindRecordToProfile(
    id: id,
    origin: origin,
    profileId: profileId,
    updatedAt: updatedAt,
  );

  Future<List<String>> listConnectionProfileIds({required String origin}) =>
      _store.listConnectionProfileIds(origin: origin);

  Future<int> rebindConnectionProfile({
    required String origin,
    required String fromProfileId,
    required String toProfileId,
    required DateTime updatedAt,
  }) => _store.rebindConnectionProfile(
    origin: origin,
    fromProfileId: fromProfileId,
    toProfileId: toProfileId,
    updatedAt: updatedAt,
  );

  Future<void> delete(String id) async {
    final record = await _store.get(id);
    if (record == null) {
      return;
    }
    await _fileStorage.delete(record.activityFileName);
    await _store.delete(id);
  }

  /// Deletes every record and every activity file.
  ///
  /// The records go first: an activity file left by a failed file delete is no
  /// longer listed anywhere, whereas a record left without its file would
  /// show an activity that cannot be opened.
  Future<void> deleteAll() async {
    await _store.deleteAll();
    await _fileStorage.deleteAll();
  }
}
