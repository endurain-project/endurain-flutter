import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/models/health_metric_sync_state.dart';

/// Remembers which daily health data was sent for which profile, so only what
/// changed is sent again and the user can see what was imported.
///
/// Implementations must never log values or any other health data.
abstract interface class HealthMetricStore {
  /// The entries of [profileId] for the days from [first] to [last].
  Future<List<HealthMetricEntry>> entries(
    String profileId, {
    required CalendarDay first,
    required CalendarDay last,
  });

  /// The entries of [profileId], newest day first, [limit] of them after the
  /// first [offset].
  Future<List<HealthMetricEntry>> list(
    String profileId, {
    required int offset,
    required int limit,
  });

  /// Whether any entry of [profileId] has an error.
  Future<bool> hasRefused(String profileId);

  /// Stores [entries], each in place of what is known of the same record.
  Future<void> save(String profileId, List<HealthMetricEntry> entries);

  /// Forgets the record [key].
  Future<void> delete(String profileId, HealthMetricKey key);

  Future<HealthMetricSyncState> syncState(String profileId);
  Future<void> setSyncState(String profileId, HealthMetricSyncState state);

  /// Forgets everything of every profile.
  Future<void> deleteAll();
}
