import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/time_span.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/models/stored_activity_file.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_gpx_builder.dart';
import 'package:endurain/features/activity/services/activity_track_metrics_calculator.dart';
import 'package:endurain/features/activity/services/local_activity_summary_builder.dart';
import 'package:endurain/features/activity/services/track_samples.dart';

/// Turns a completed recording into a stored, upload-pending local activity:
/// writes the GPX (or, for a recording without a route, the TCX), builds the
/// summary and persists the record.
///
/// Shared by the phone recorder (`FinishedRecordingController`) and the watch
/// ingestion so both finalise activities identically.
///
/// A stored recording is handed to the `queueHealthSave` callback unless it
/// is in Health already, so it is also saved to Apple Health or Health
/// Connect.
class ActivityFinalizer {
  ActivityFinalizer({
    required LocalActivityRepository repository,
    required LocalActivitySummaryBuilder summaryBuilder,
    ActivityGpxBuilder gpxBuilder = const ActivityGpxBuilder(),
    ActivityTrackMetricsCalculator metricsCalculator =
        const ActivityTrackMetricsCalculator(),
    Future<void> Function(LocalActivityRecord record)? queueHealthSave,
    DateTime Function()? now,
  }) : _repository = repository,
       _summaryBuilder = summaryBuilder,
       _gpxBuilder = gpxBuilder,
       _metricsCalculator = metricsCalculator,
       _queueHealthSave = queueHealthSave,
       _now = now ?? DateTime.now;

  final LocalActivityRepository _repository;
  final LocalActivitySummaryBuilder _summaryBuilder;
  final ActivityGpxBuilder _gpxBuilder;
  final ActivityTrackMetricsCalculator _metricsCalculator;

  /// Queues a stored recording for saving to Health. It never throws: the
  /// recording is stored whether or not it can be queued.
  final Future<void> Function(LocalActivityRecord record)? _queueHealthSave;
  final DateTime Function() _now;

  /// Streams the GPX document of [state] to storage for [id], reading the
  /// points from [pages] (the track [ActivityRecordingState.track] was built
  /// from), and returns the stored file and the metrics of the track in it.
  ///
  /// Throws an `AppException` with `activityLocalSaveFailed` when the file
  /// cannot be stored, and any other error when the points cannot be read or
  /// the document built; callers map that to their own failure (the recorder
  /// keeps the session for a retry, the watch leaves the handoff queued).
  Future<StoredActivityFile> writeGpx({
    required ActivityRecordingState state,
    required Stream<List<TrackRun>> pages,
    required String id,
  }) async {
    final samples = TrackSamples();
    final fileName = await _repository.writeGpxChunks(
      id: id,
      chunks: _gpxBuilder.chunks(state: state, pages: pages, samples: samples),
    );
    return StoredActivityFile(
      fileName: fileName,
      metrics: _metricsCalculator.calculate(
        samples,
        state.activityType ?? ActivityType.other,
      ),
    );
  }

  /// Builds the summary from [state] and persists the pending record for [id],
  /// whose activity file is stored as [file], with [laps], then queues it for
  /// Health unless [saveToHealth] is off (a watch that saves its workouts
  /// itself).
  ///
  /// [laps] default to [ActivityRecordingState.recordingLaps]; a recording
  /// without a route passes its own, as its track holds no distance for them.
  Future<LocalActivityRecord> persist({
    required ActivityRecordingState state,
    required String id,
    required StoredActivityFile file,
    List<RecordingLap>? laps,
    String? connectionOrigin,
    String? connectionProfileId,
    bool saveToHealth = true,
  }) async {
    final createdAt = _now().toUtc();
    final record = _summaryBuilder
        .build(state: state, id: id, file: file, createdAt: createdAt)
        .copyWith(
          connectionOrigin: connectionOrigin,
          connectionProfileId: connectionProfileId,
        );
    await _repository.upsertWithLaps(record, laps ?? state.recordingLaps);
    if (saveToHealth) {
      await _queueHealthSave?.call(record);
    }
    return record;
  }

  /// [writeGpx] followed by [persist].
  Future<LocalActivityRecord> finalize({
    required ActivityRecordingState state,
    required Stream<List<TrackRun>> pages,
    required String id,
    String? connectionOrigin,
    String? connectionProfileId,
    bool saveToHealth = true,
  }) async => persist(
    state: state,
    id: id,
    file: await writeGpx(state: state, pages: pages, id: id),
    connectionOrigin: connectionOrigin,
    connectionProfileId: connectionProfileId,
    saveToHealth: saveToHealth,
  );

  /// Stores [state], a completed recording without a route, as a TCX file
  /// holding [heartRate] and persists it as [persist] does.
  ///
  /// The file spans [ActivityRecordingState.startedAt] to
  /// [ActivityRecordingState.endedAt] with one track for each stretch between
  /// the [ActivityRecordingState.pauses] (which are clamped to that span,
  /// merged where they overlap and dropped when empty); readings taken in a
  /// pause are left out. Its moving time is [ActivityRecordingState.elapsedDurationSeconds].
  /// [distanceMeters] is the distance the device measured, if any.
  ///
  /// The recording's [ActivityRecordingState.laps] become the laps of the
  /// record and of the file, one TCX `Lap` each with its moving time and
  /// distance, the tracks split at each lap's start. A lap's distance is the
  /// difference of its marks' `distanceMeters`, the last lap ending at
  /// [distanceMeters]; a mark without one keeps the distance of the mark
  /// before it, so its lap has none and the next is not counted twice.
  ///
  /// Throws an `AppException` with `activityLocalRecordInvalid` when [state]
  /// has no start, and with `activityLocalSaveFailed` when the file cannot be
  /// stored.
  Future<LocalActivityRecord> finalizeWithoutRoute({
    required ActivityRecordingState state,
    required List<TcxTrackPoint> heartRate,
    required String id,
    double? distanceMeters,
    String? connectionOrigin,
    String? connectionProfileId,
    bool saveToHealth = true,
  }) async {
    final startedAt = state.startedAt;
    if (startedAt == null) {
      throw const AppException(AppErrorCode.activityLocalRecordInvalid);
    }
    // The end the summary builder gives the record.
    var endedAt = state.endedAt ?? startedAt;
    if (endedAt.isBefore(startedAt)) {
      endedAt = startedAt;
    }
    final type = state.activityType ?? ActivityType.other;
    final pauses = state.pauses ?? const <TimeSpan>[];
    final spans = _activeSpans((start: startedAt, end: endedAt), pauses);
    final tracks = tcxTracksSpanning(spans: spans, readings: heartRate);
    final samples = TrackSamples();
    for (final track in tracks) {
      samples.startSegment();
      track.forEach(samples.addTimedPoint);
    }
    final metrics = _metricsCalculator.calculateWithoutRoute(
      samples,
      type,
      movingSeconds: state.elapsedDurationSeconds.toDouble(),
      distanceMeters: distanceMeters,
    );
    final laps = _lapsWithoutRoute(state, startedAt, distanceMeters ?? 0);
    final tcxLaps = laps.isEmpty
        ? [
            TcxLap(
              startedAt: startedAt,
              totalTimeSeconds: metrics.movingDurationSeconds,
              distanceMeters: distanceMeters ?? 0,
              tracks: tracks,
            ),
          ]
        : [
            for (final (index, lap) in laps.indexed)
              TcxLap(
                startedAt: lap.startedAt,
                totalTimeSeconds: lap.durationSeconds.toDouble(),
                distanceMeters: lap.distanceMeters,
                tracks: tcxTracksSpanning(
                  spans: _clipSpans(
                    spans,
                    lap.startedAt,
                    index + 1 < laps.length
                        ? laps[index + 1].startedAt
                        : endedAt,
                  ),
                  readings: heartRate,
                ),
              ),
          ];
    final fileName = await _repository.writeActivityFile(
      id: id,
      format: ActivityFileFormat.tcx,
      contents: buildLappedTcxDocument(
        sport: type.tcxSport,
        startedAt: startedAt,
        laps: tcxLaps,
      ),
    );
    return persist(
      state: state,
      id: id,
      file: StoredActivityFile(fileName: fileName, metrics: metrics),
      laps: laps,
      connectionOrigin: connectionOrigin,
      connectionProfileId: connectionProfileId,
      saveToHealth: saveToHealth,
    );
  }

  /// The laps of [state] when its track holds no distance: from the marks'
  /// own `distanceMeters`, the last lap ending at [totalDistanceMeters].
  static List<RecordingLap> _lapsWithoutRoute(
    ActivityRecordingState state,
    DateTime startedAt,
    double totalDistanceMeters,
  ) {
    var known = 0.0;
    final markDistances = <double>[];
    for (final mark in state.laps) {
      known = mark.distanceMeters ?? known;
      markDistances.add(known);
    }
    return RecordingLap.fromMarks(
      startedAt: startedAt,
      marks: state.laps,
      markDistances: markDistances,
      totalSeconds: state.displayDurationSeconds,
      totalDistanceMeters: totalDistanceMeters,
    );
  }

  /// [spans] clipped to [start] to [end], dropping what is left empty.
  static List<TimeSpan> _clipSpans(
    List<TimeSpan> spans,
    DateTime start,
    DateTime end,
  ) => [
    for (final span in spans)
      if ((
            start: span.start.isBefore(start) ? start : span.start,
            end: span.end.isAfter(end) ? end : span.end,
          )
          case final clipped when clipped.end.isAfter(clipped.start))
        clipped,
  ];

  /// The stretches of [whole] outside [pauses], in time order: each pause is
  /// clamped to [whole], an empty one is dropped and overlapping ones merge.
  static List<TimeSpan> _activeSpans(TimeSpan whole, List<TimeSpan> pauses) {
    final clamped =
        [
            for (final pause in pauses)
              (
                start: pause.start.isBefore(whole.start)
                    ? whole.start
                    : pause.start,
                end: pause.end.isAfter(whole.end) ? whole.end : pause.end,
              ),
          ].where((pause) => pause.end.isAfter(pause.start)).toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final spans = <TimeSpan>[];
    var from = whole.start;
    for (final pause in clamped) {
      if (pause.start.isAfter(from)) {
        spans.add((start: from, end: pause.start));
      }
      if (pause.end.isAfter(from)) {
        from = pause.end;
      }
    }
    if (from.isBefore(whole.end) || spans.isEmpty) {
      spans.add((start: from, end: whole.end));
    }
    return spans;
  }
}
