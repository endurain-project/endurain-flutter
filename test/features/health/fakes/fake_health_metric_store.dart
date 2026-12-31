import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/models/health_metric_sync_state.dart';
import 'package:endurain/features/health/repositories/health_metric_store.dart';

/// In-memory [HealthMetricStore] of one profile.
class FakeHealthMetricStore implements HealthMetricStore {
  /// Newest day first.
  List<HealthMetricEntry> known = [];

  /// Thrown by every read when set.
  Object? error;

  /// Thrown by [list] only, when set.
  Object? listError;

  void _maybeThrow() {
    if (error case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
  }

  @override
  Future<List<HealthMetricEntry>> entries(
    String profileId, {
    required CalendarDay first,
    required CalendarDay last,
  }) async {
    _maybeThrow();
    return known;
  }

  @override
  Future<List<HealthMetricEntry>> list(
    String profileId, {
    required int offset,
    required int limit,
  }) async {
    _maybeThrow();
    if (listError case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    return known.skip(offset).take(limit).toList();
  }

  @override
  Future<bool> hasRefused(String profileId) async {
    _maybeThrow();
    return known.any((entry) => entry.error != null);
  }

  @override
  Future<void> save(String profileId, List<HealthMetricEntry> entries) async =>
      known = [...entries, ...known];

  @override
  Future<void> delete(String profileId, HealthMetricKey key) async =>
      known = known.where((entry) => entry.key != key).toList();

  @override
  Future<HealthMetricSyncState> syncState(String profileId) async =>
      (lastImportAt: null, walk: null);

  @override
  Future<void> setSyncState(
    String profileId,
    HealthMetricSyncState state,
  ) async {}

  @override
  Future<void> deleteAll() async => known = [];
}
