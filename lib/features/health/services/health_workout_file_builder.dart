import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/services/track_samples.dart';
import 'package:endurain/features/health/models/health_route_point.dart';
import 'package:endurain/features/health/models/health_workout.dart';

/// Converts a [HealthWorkout] into the activity file uploaded to the Endurain
/// server: a GPX 1.1 document for a workout with a route, a TCX document for
/// one without.
///
/// The GPX output includes standard track-point extensions for heart rate
/// (`gpxtpx:TrackPointExtension / gpxtpx:hr`) when the route points carry
/// heart rate data. The TCX output holds the workout's heart-rate readings
/// as trackpoints, with its moving time and distance on the lap.
///
/// Throws [AppException] with [AppErrorCode.healthGpxBuildFailed] if the file
/// cannot be built.
class HealthWorkoutFileBuilder {
  const HealthWorkoutFileBuilder();

  /// Builds the file of [workout] and adds its points to [samples], which the
  /// activity's metrics are computed from.
  ///
  /// Throws [AppException] with [AppErrorCode.healthGpxBuildFailed] if the
  /// file cannot be built.
  ({ActivityFileFormat format, String contents}) build(
    HealthWorkout workout, {
    required TrackSamples samples,
  }) {
    try {
      return workout.hasRoute
          ? (
              format: ActivityFileFormat.gpx,
              contents: _buildGpx(workout, samples),
            )
          : (
              format: ActivityFileFormat.tcx,
              contents: _buildTcx(workout, samples),
            );
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(AppErrorCode.healthGpxBuildFailed, cause: e);
    }
  }

  String _buildGpx(HealthWorkout workout, TrackSamples samples) {
    final trackType = workout.type.toActivityType().apiValue;
    final points = workout.route.map(_toGpxPoint).toList(growable: false);
    points.forEach(samples.addPoint);
    return buildGpxDocument(
      name: trackType,
      type: trackType,
      metadataTime: workout.startedAt,
      bounds: GpxBounds.fromPoints(points),
      segments: [points],
    );
  }

  String _buildTcx(HealthWorkout workout, TrackSamples samples) {
    final tracks = tcxTracksSpanning(
      startedAt: workout.startedAt,
      endedAt: workout.endedAt,
      segments: [workout.heartRate],
    );
    for (final track in tracks) {
      samples.startSegment();
      track.forEach(samples.addTimedPoint);
    }
    return buildTcxDocument(
      sport: workout.type.toActivityType().tcxSport,
      startedAt: workout.startedAt,
      totalTimeSeconds: workout.movingSeconds,
      distanceMeters: workout.distanceMeters ?? 0,
      tracks: tracks,
    );
  }

  GpxTrackPoint _toGpxPoint(HealthRoutePoint point) => GpxTrackPoint(
    latitude: point.latitude,
    longitude: point.longitude,
    elevationMeters: point.elevation,
    time: point.time,
    heartRate: point.heartRate,
  );
}
