import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/services/activity_duration.dart';

class LocalActivitySummaryBuilder {
  const LocalActivitySummaryBuilder();

  LocalActivityRecord build({
    required ActivityRecordingState state,
    required String id,
    required String gpxFileName,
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

    final stats = track.stats;
    final elapsedDurationSeconds = reportedActivityDurationSeconds(
      statsDurationSeconds: stats.durationSeconds,
      elapsedDurationSeconds: state.elapsedDurationSeconds,
    );

    return LocalActivityRecord(
      id: id,
      activityType: state.activityType ?? ActivityType.other,
      startedAt: startedAt.toUtc(),
      endedAt: endedAt.toUtc(),
      elapsedDurationSeconds: elapsedDurationSeconds,
      distanceMeters: stats.distanceMeters,
      averageSpeedMetersPerSecond: stats.averageSpeedMetersPerSecond,
      maxSpeedMetersPerSecond: stats.maxSpeedMetersPerSecond,
      elevationGainMeters: stats.elevationGainMeters,
      pointCount: track.pointCount,
      gpxFileName: gpxFileName,
      uploadStatus: LocalActivityUploadStatus.pending,
      createdAt: createdAt.toUtc(),
      updatedAt: createdAt.toUtc(),
    );
  }
}
