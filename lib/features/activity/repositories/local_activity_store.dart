import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';

/// Abstraction over the activity-metadata backing store.
abstract interface class LocalActivityStore {
  Future<LocalActivityRecord?> get(String id);
  Future<List<LocalActivityRecord>> getByIds(Set<String> ids);
  Future<void> upsert(LocalActivityRecord record);

  /// Stores [record] and replaces its laps with [laps] in one transaction, so
  /// a recording is never stored without the laps it was recorded with.
  Future<void> upsertWithLaps(
    LocalActivityRecord record,
    List<RecordingLap> laps,
  );

  /// The laps of the record [id] in order, or none.
  Future<List<RecordingLap>> getLaps(String id);

  /// Updates [record] only when it still exists. This prevents an asynchronous
  /// upload completion from recreating metadata removed by the user.
  Future<bool> updateIfPresent(LocalActivityRecord record);

  /// Removes the record [id] and its laps.
  Future<void> delete(String id);

  /// Removes every record and every lap.
  Future<void> deleteAll();

  /// Returns at most [limit] of the records [profile] may see
  /// ([LocalActivityRecord.isVisibleTo]) ordered newest-first, skipping the
  /// first [offset] of them. Used for incremental history loading.
  Future<List<LocalActivityRecord>> listPage({
    required int offset,
    required int limit,
    required ConnectionProfile? profile,
  });

  /// Returns the records the durable upload queue must act on, ordered
  /// oldest-first: every `pending` record, every `failed` one still
  /// [LocalActivityRecord.autoRetryEligible], and any record whose post-upload
  /// file cleanup was deferred ([LocalActivityRecord.fileCleanupPending]) or
  /// whose server type is still to be set
  /// ([LocalActivityRecord.pendingServerTypeActivityId]).
  ///
  /// Filters in the store so a drain never loads the uploaded history.
  Future<List<LocalActivityRecord>> listUploadQueueCandidates();

  /// Returns the total number of stored records.
  Future<int> count();

  /// Every record of every account, newest-first. The app reads history
  /// through [listPage] only, so one account never lists another's; this is
  /// for tests, through `LocalActivityRepository.listAll`.
  Future<List<LocalActivityRecord>> listAll();

  /// Assigns [origin]/[profileId] to every record that has no connection yet
  /// (recorded in guest mode, before a server was connected), stamping
  /// [updatedAt]. Returns the number of records bound.
  ///
  /// Lets the durable upload queue finally upload activities captured offline
  /// once the user signs in, without affecting records already bound to a
  /// connection.
  Future<int> bindUnassignedToProfile({
    required String origin,
    required String profileId,
    required DateTime updatedAt,
  });

  /// Assigns [origin]/[profileId] to the single record [id] when it has no
  /// connection yet, stamping [updatedAt]. Returns the number of records bound
  /// (0 when the record is missing or already bound).
  Future<int> bindRecordToProfile({
    required String id,
    required String origin,
    required String profileId,
    required DateTime updatedAt,
  });

  /// Returns the distinct connection profile ids of the records bound to
  /// [origin].
  Future<List<String>> listConnectionProfileIds({required String origin});

  /// Moves every record bound to [origin]/[fromProfileId] onto [toProfileId],
  /// stamping [updatedAt]. Record ids and idempotency keys are kept, so an
  /// upload retried afterwards still de-duplicates on the server. Returns the
  /// number of records moved.
  Future<int> rebindConnectionProfile({
    required String origin,
    required String fromProfileId,
    required String toProfileId,
    required DateTime updatedAt,
  });
}
