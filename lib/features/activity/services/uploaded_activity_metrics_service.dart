import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/features/activity/models/activity_track_metrics.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';

/// Reads the server activity [activityId] (`GET /activities/{activity_id}`).
///
/// In production this wraps `ApiClient.getJsonObject` (token-refreshing,
/// profile-scoped).
typedef ServerActivityFetcher = Future<Map<String, dynamic>> Function(
  String activityId, {
  String? expectedOrigin,
  String? expectedProfileId,
});

/// What [UploadedActivityMetricsService.refresh] made of an uploaded record:
/// the record, and the server activity it read when it could.
typedef UploadedActivityRefresh = ({
  LocalActivityRecord record,
  Map<String, dynamic>? activity,
});

/// Stores the metrics the server has for an uploaded activity.
///
/// They equal the ones computed on the device unless the server already had a
/// better recording of the same effort: it then attaches the upload to that
/// activity and keeps its values.
class UploadedActivityMetricsService {
  const UploadedActivityMetricsService({
    required ServerActivityFetcher fetchActivity,
    DiagnosticsRecorder diagnostics = const NoopDiagnosticsRecorder(),
  }) : _fetch = fetchActivity,
       _diagnostics = diagnostics;

  final ServerActivityFetcher _fetch;
  final DiagnosticsRecorder _diagnostics;

  /// Stores the metrics of the activity [serverActivityId] in the uploaded
  /// [record] and returns it with the activity read, so no one reads it again.
  ///
  /// Never throws: the upload succeeded, so on a failure the record keeps the
  /// metrics computed on the device and is returned as it is, with the activity
  /// when it was read but had no metrics.
  Future<UploadedActivityRefresh> refresh({
    required LocalActivityRecord record,
    required String serverActivityId,
    required LocalActivityRepository repository,
    required DateTime Function() now,
  }) async {
    Map<String, dynamic>? activity;
    try {
      activity = await _fetch(
        serverActivityId,
        expectedOrigin: record.connectionOrigin,
        expectedProfileId: record.connectionProfileId,
      );
      final refreshed = record
          .withMetrics(_metricsOf(activity))
          .copyWith(updatedAt: now().toUtc());
      await repository.updateIfPresent(refreshed);
      return (record: refreshed, activity: activity);
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.activityServerMetricsFailed,
        details: {'id': record.id, ...diagnosticErrorDetails(error)},
      );
      return (record: record, activity: activity);
    }
  }

  static ActivityTrackMetrics _metricsOf(Map<String, dynamic> activity) {
    final distanceMeters = jsonDouble(activity['distance']);
    final elapsedSeconds = jsonDouble(activity['total_elapsed_time']);
    if (distanceMeters == null || elapsedSeconds == null) {
      throw const FormatException('Activity without a distance or a duration');
    }
    final timerSeconds = jsonDouble(activity['total_timer_time']);
    return ActivityTrackMetrics(
      distanceMeters: distanceMeters,
      elapsedSeconds: elapsedSeconds,
      movingDurationSeconds: timerSeconds == null || timerSeconds == 0
          ? elapsedSeconds
          : timerSeconds,
      averageSpeedMetersPerSecond: jsonDouble(activity['average_speed']),
      maxSpeedMetersPerSecond: jsonDouble(activity['max_speed']),
      elevationGainMeters: jsonDouble(activity['elevation_gain']),
      averageHeartRateBpm: jsonInt(activity['average_hr']),
      averagePowerWatts: jsonInt(activity['average_power']),
      averageCadenceRpm: jsonInt(activity['average_cad']),
    );
  }
}
