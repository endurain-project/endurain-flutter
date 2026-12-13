import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/rounding.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/services/activity_track_outlier_filter.dart';
import 'package:endurain/features/activity/services/gpx_track_samples.dart';

/// Builds the GPX document of a recording from its points, page by page.
class ActivityGpxBuilder {
  const ActivityGpxBuilder({
    this.outlierFilter = const ActivityTrackOutlierFilter(),
  });

  final ActivityTrackOutlierFilter outlierFilter;

  /// The GPX document of [state], one chunk per page of [pages], so a long
  /// track is never held in memory as one string.
  ///
  /// [pages] must yield the track [ActivityRecordingState.track] was built
  /// from: the header (bounds, extension namespaces) comes from that summary,
  /// and the points are filtered here the same way. Every point written is
  /// added to [samples], which the activity's metrics are computed from.
  Stream<String> chunks({
    required ActivityRecordingState state,
    required Stream<List<TrackRun>> pages,
    required GpxTrackSamples samples,
  }) async* {
    final track = state.track;
    final activityType = state.activityType ?? ActivityType.other;
    final type = activityType.apiValue;
    final buffer = StringBuffer();
    final writer = GpxDocumentWriter(buffer)
      ..writeHeader(
        name: type,
        type: type,
        metadataTime: state.startedAt ?? track.firstPoint?.timestamp,
        bounds: track.bounds,
        hasHeartRate: track.hasHeartRate,
        hasCadence: track.hasCadence,
        hasPower: track.hasPower,
      );
    final segments = _GpxSegments(writer, samples, activityType);
    final filter = outlierFilter.start(state.activityType);
    var hasSegment = false;
    await for (final runs in pages) {
      hasSegment = applyTrackRuns(
        runs,
        hasSegment: hasSegment,
        startSegment: () => filter.startSegment(segments),
        addPoint: (point) => filter.addPoint(point, segments),
      );
      yield buffer.toString();
      buffer.clear();
    }
    filter.finish(segments);
    segments.close();
    writer.writeFooter();
    yield buffer.toString();
  }
}

/// Writes the filtered segments that hold points; a track without any still
/// gets one empty `<trkseg>`.
class _GpxSegments implements TrackPointSink {
  _GpxSegments(this._writer, this._samples, this._activityType);

  final GpxDocumentWriter _writer;
  final GpxTrackSamples _samples;
  final ActivityType _activityType;
  bool _isOpen = false;
  bool _wroteSegment = false;

  @override
  void startSegment() => _end();

  @override
  void addPoint(ActivityTrackPoint point) {
    if (!_isOpen) {
      _writer.beginSegment();
      _samples.startSegment();
      _isOpen = true;
      _wroteSegment = true;
    }
    final gpxPoint = GpxTrackPoint(
      latitude: point.latitude,
      longitude: point.longitude,
      elevationMeters: point.elevationMeters,
      time: point.timestamp,
      heartRate: point.heartRateBpm,
      cadence: _gpxCadence(point.cadenceRpm),
      powerWatts: point.powerWatts,
    );
    _writer.writePoint(gpxPoint);
    _samples.addPoint(gpxPoint);
  }

  /// [cadence] in the unit of the file, whose schema allows whole numbers only.
  int? _gpxCadence(int? cadence) =>
      cadence == null || !_activityType.hasOneLegGpxCadence
      ? cadence
      : roundHalfToEven(cadence / 2);

  void close() {
    _end();
    if (!_wroteSegment) {
      _writer
        ..beginSegment()
        ..endSegment();
    }
  }

  void _end() {
    if (_isOpen) {
      _writer.endSegment();
      _isOpen = false;
    }
  }
}
