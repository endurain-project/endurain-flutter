import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/models/health_metric_sync_state.dart';
import 'package:endurain/features/health/repositories/health_metric_store.dart';

/// What was imported of the daily health data, over a [HealthMetricStore].
///
/// Storage failures become [AppException] with
/// [AppErrorCode.healthImportFailed].
class HealthMetricRepository {
  const HealthMetricRepository({required this._store});

  final HealthMetricStore _store;

  /// The records among [records] the server does not have as they are now: not
  /// sent yet, or changed since. One the server refused counts as sent until
  /// it changes.
  ///
  /// All of [records] must be of the days from [first] to [last].
  Future<List<HealthMetricRecord>> notSent(
    String profileId,
    List<HealthMetricRecord> records, {
    required CalendarDay first,
    required CalendarDay last,
  }) => _run(() async {
    final entries = await _store.entries(profileId, first: first, last: last);
    final hashes = {for (final entry in entries) entry.key: entry.hash};
    return [
      for (final record in records)
        if (hashes[record.key] != record.hash) record,
    ];
  });

  Future<List<HealthMetricEntry>> list(
    String profileId, {
    required int offset,
    required int limit,
  }) => _run(() => _store.list(profileId, offset: offset, limit: limit));

  /// Whether the server refused a record that has not changed since.
  Future<bool> hasRefused(String profileId) =>
      _run(() => _store.hasRefused(profileId));

  Future<void> save(String profileId, List<HealthMetricEntry> entries) =>
      _run(() => _store.save(profileId, entries));

  Future<void> delete(String profileId, HealthMetricKey key) =>
      _run(() => _store.delete(profileId, key));

  Future<HealthMetricSyncState> syncState(String profileId) =>
      _run(() => _store.syncState(profileId));

  /// Remembers when an import of [profileId] last finished.
  Future<void> setLastImportAt(String profileId, DateTime at) => _run(() async {
    final state = await _store.syncState(profileId);
    await _store.setSyncState(profileId, (lastImportAt: at, walk: state.walk));
  });

  /// Remembers the days an unfinished import of [profileId] went through, or
  /// forgets them.
  Future<void> setWalk(String profileId, HealthMetricWalk? walk) =>
      _run(() async {
        final state = await _store.syncState(profileId);
        await _store.setSyncState(profileId, (
          lastImportAt: state.lastImportAt,
          walk: walk,
        ));
      });

  Future<void> deleteAll() => _run(_store.deleteAll);

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } catch (error) {
      throw AppException(AppErrorCode.healthImportFailed, cause: error);
    }
  }
}
