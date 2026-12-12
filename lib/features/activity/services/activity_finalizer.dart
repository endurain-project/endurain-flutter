import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/models/stored_gpx.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_gpx_builder.dart';
import 'package:endurain/features/activity/services/activity_track_metrics_calculator.dart';
import 'package:endurain/features/activity/services/gpx_track_samples.dart';
import 'package:endurain/features/activity/services/local_activity_summary_builder.dart';

/// Turns a completed recording into a stored, upload-pending local activity:
/// writes the GPX, builds the summary and persists the record.
///
/// Shared by the phone recorder (`ActivityRecordingController`) and the watch
/// ingestion so both finalise activities identically.
class ActivityFinalizer {
  ActivityFinalizer({
    required LocalActivityRepository repository,
    required LocalActivitySummaryBuilder summaryBuilder,
    ActivityGpxBuilder gpxBuilder = const ActivityGpxBuilder(),
    ActivityTrackMetricsCalculator metricsCalculator =
        const ActivityTrackMetricsCalculator(),
    DateTime Function()? now,
  }) : _repository = repository,
       _summaryBuilder = summaryBuilder,
       _gpxBuilder = gpxBuilder,
       _metricsCalculator = metricsCalculator,
       _now = now ?? DateTime.now;

  final LocalActivityRepository _repository;
  final LocalActivitySummaryBuilder _summaryBuilder;
  final ActivityGpxBuilder _gpxBuilder;
  final ActivityTrackMetricsCalculator _metricsCalculator;
  final DateTime Function() _now;

  /// Streams the GPX document of [state] to storage for [id], reading the
  /// points from [pages] (the track [ActivityRecordingState.track] was built
  /// from), and returns the stored file and the metrics of the track in it.
  ///
  /// Throws an `AppException` with `activityLocalSaveFailed` when the file
  /// cannot be stored, and any other error when the points cannot be read or
  /// the document built; callers map that to their own failure (the recorder
  /// keeps the session for a retry, the watch leaves the handoff queued).
  Future<StoredGpx> writeGpx({
    required ActivityRecordingState state,
    required Stream<List<TrackRun>> pages,
    required String id,
  }) async {
    final samples = GpxTrackSamples();
    final fileName = await _repository.writeGpxChunks(
      id: id,
      chunks: _gpxBuilder.chunks(state: state, pages: pages, samples: samples),
    );
    return StoredGpx(
      fileName: fileName,
      metrics: _metricsCalculator.calculate(
        samples,
        state.activityType ?? ActivityType.other,
      ),
    );
  }

  /// Builds the summary from [state] and persists the pending record for
  /// [id], whose GPX is stored as [gpx].
  Future<LocalActivityRecord> persist({
    required ActivityRecordingState state,
    required String id,
    required StoredGpx gpx,
    String? connectionOrigin,
    String? connectionProfileId,
  }) async {
    final createdAt = _now().toUtc();
    final record = _summaryBuilder
        .build(state: state, id: id, gpx: gpx, createdAt: createdAt)
        .copyWith(
          connectionOrigin: connectionOrigin,
          connectionProfileId: connectionProfileId,
        );
    await _repository.upsert(record);
    return record;
  }

  /// [writeGpx] followed by [persist].
  Future<LocalActivityRecord> finalize({
    required ActivityRecordingState state,
    required Stream<List<TrackRun>> pages,
    required String id,
    String? connectionOrigin,
    String? connectionProfileId,
  }) async => persist(
    state: state,
    id: id,
    gpx: await writeGpx(state: state, pages: pages, id: id),
    connectionOrigin: connectionOrigin,
    connectionProfileId: connectionProfileId,
  );
}
