import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/features/activity/models/activity_track_metrics.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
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
  /// [record] and returns it.
  ///
  /// Never throws: the upload succeeded, so on a failure the record keeps the
  /// metrics computed on the device and is returned as it is.
  Future<LocalActivityRecord> refresh({
    required LocalActivityRecord record,
    required String serverActivityId,
    required LocalActivityRepository repository,
    required DateTime Function() now,
  }) async {
    try {
      final activity = await _fetch(
        serverActivityId,
        expectedOrigin: record.connectionOrigin,
        expectedProfileId: record.connectionProfileId,
      );
      final refreshed = record
          .withMetrics(_metricsOf(activity, record))
          .copyWith(updatedAt: now().toUtc());
      await repository.updateIfPresent(refreshed);
      return refreshed;
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.activityServerMetricsFailed,
        details: {'id': record.id, ...diagnosticErrorDetails(error)},
      );
      return record;
    }
  }

  static ActivityTrackMetrics _metricsOf(
    Map<String, dynamic> activity,
    LocalActivityRecord record,
  ) {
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
      // The server doubles the cadence of a run, as it expects the rate of one
      // leg; the record holds the one the sensor reports.
      averageCadenceRpm: record.activityType == ActivityType.run
          ? record.averageCadenceRpm
          : jsonInt(activity['average_cad']),
    );
  }
}
