import 'dart:io';

import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_store.dart';
import 'package:endurain/features/activity/repositories/sqflite_activity_store.dart';
import 'package:endurain/features/activity/services/local_activity_gpx_storage.dart';
import 'package:flutter/foundation.dart';

/// Facade that combines metadata storage (delegated to [LocalActivityStore])
/// with GPX file I/O owned by [LocalActivityGpxStorage].
class LocalActivityRepository {
  LocalActivityRepository({
    Future<Directory> Function()? supportDirectoryProvider,
    LocalActivityGpxStorage? gpxStorage,
    LocalActivityStore? store,
  }) : _gpxStorage =
           gpxStorage ??
           LocalActivityGpxStorage(
             supportDirectoryProvider: supportDirectoryProvider,
           ),
       _store = store ?? SqfliteActivityStore();

  final LocalActivityGpxStorage _gpxStorage;
  final LocalActivityStore _store;

  Future<LocalActivityRecord?> get(String id) => _store.get(id);

  Future<List<LocalActivityRecord>> getByIds(Set<String> ids) =>
      _store.getByIds(ids);

  Future<String> writeGpx({required String id, required String gpx}) =>
      _gpxStorage.write(id: id, gpx: gpx);

  /// Writes the GPX document [chunks] yields; see
  /// [LocalActivityGpxStorage.writeChunks].
  Future<String> writeGpxChunks({
    required String id,
    required Stream<String> chunks,
  }) => _gpxStorage.writeChunks(id: id, chunks: chunks);

  Future<String> readGpxFilePath(LocalActivityRecord record) =>
      _gpxStorage.readFilePath(record.gpxFileName);

  Future<String> readGpxContents(LocalActivityRecord record) =>
      _gpxStorage.read(record.gpxFileName);

  Future<bool> hasGpx(LocalActivityRecord record) =>
      _gpxStorage.exists(record.gpxFileName);

  Future<void> deleteGpx(LocalActivityRecord record) =>
      _gpxStorage.delete(record.gpxFileName);

  Future<void> upsert(LocalActivityRecord record) => _store.upsert(record);

  Future<bool> updateIfPresent(LocalActivityRecord record) =>
      _store.updateIfPresent(record);

  Future<List<LocalActivityRecord>> listPage({
    required int offset,
    required int limit,
  }) => _store.listPage(offset: offset, limit: limit);

  /// See [LocalActivityStore.listUploadQueueCandidates].
  Future<List<LocalActivityRecord>> listUploadQueueCandidates() =>
      _store.listUploadQueueCandidates();

  @visibleForTesting
  Future<int> count() => _store.count();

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
    await _gpxStorage.delete(record.gpxFileName);
    await _store.delete(id);
  }

  /// Deletes every record and every GPX file.
  ///
  /// The records go first: a GPX file left by a failed file delete is no
  /// longer listed anywhere, whereas a record left without its file would
  /// show an activity that cannot be opened.
  Future<void> deleteAll() async {
    await _store.deleteAll();
    await _gpxStorage.deleteAll();
  }
}
