import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/stored_gpx.dart';
import 'package:endurain/features/activity/services/activity_duration.dart';

/// Builds the stored record of a completed recording.
///
/// Its metrics are those of the GPX stored for it, so the activity shows the
/// numbers the server computes from that file.
class LocalActivitySummaryBuilder {
  const LocalActivitySummaryBuilder();

  LocalActivityRecord build({
    required ActivityRecordingState state,
    required String id,
    required StoredGpx gpx,
    required DateTime createdAt,
  }) {
    if (state.status != ActivityRecordingStatus.completed) {
      throw const AppException(AppErrorCode.activityLocalRecordInvalid);
    }

    final track = state.track;
    final startedAt =
        state.startedAt ?? track.firstPoint?.timestamp ?? createdAt;
    var endedAt = state.endedAt ?? track.lastPoint?.timestamp ?? startedAt;
    if (endedAt.isBefore(startedAt)) {
      endedAt = startedAt;
    }

    final elapsedDurationSeconds = reportedActivityDurationSeconds(
      statsDurationSeconds: track.stats.durationSeconds,
      elapsedDurationSeconds: state.elapsedDurationSeconds,
    );

    final metrics = gpx.metrics;
    return LocalActivityRecord(
      id: id,
      activityType: state.activityType ?? ActivityType.other,
      startedAt: startedAt.toUtc(),
      endedAt: endedAt.toUtc(),
      elapsedDurationSeconds: elapsedDurationSeconds,
      movingDurationSeconds: metrics.movingDurationSeconds,
      distanceMeters: metrics.distanceMeters,
      averageSpeedMetersPerSecond: metrics.averageSpeedMetersPerSecond,
      maxSpeedMetersPerSecond: metrics.maxSpeedMetersPerSecond,
      elevationGainMeters: metrics.elevationGainMeters,
      pointCount: track.pointCount,
      gpxFileName: gpx.fileName,
      uploadStatus: LocalActivityUploadStatus.pending,
      createdAt: createdAt.toUtc(),
      updatedAt: createdAt.toUtc(),
    );
  }
}
