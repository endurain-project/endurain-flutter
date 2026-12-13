import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/gpx_formatting.dart';
import 'package:latlong2/latlong.dart';

/// One trackpoint as the server reads it from a GPX file.
class GpxTrackSample {
  const GpxTrackSample({
    required this.microseconds,
    this.position,
    this.elevationMeters,
    this.heartRate,
    this.powerWatts,
    this.cadence,
  });

  /// Time since the epoch.
  final int microseconds;

  /// `null` once cleaning has dropped a position nobody could have reached.
  final LatLng? position;

  final double? elevationMeters;
  final int? heartRate;
  final int? powerWatts;
  final int? cadence;

  /// [microseconds] in seconds.
  double get seconds => microseconds / Duration.microsecondsPerSecond;

  /// The seconds from [earlier] to this sample.
  double secondsSince(GpxTrackSample earlier) =>
      (microseconds - earlier.microseconds) / Duration.microsecondsPerSecond;
}

/// Collects the points written to a GPX file as the server will read them
/// back: rounded to the digits the file holds and in time order.
///
/// Feed it the same segments and points as the `GpxDocumentWriter`.
class GpxTrackSamples {
  final List<GpxTrackSample> _samples = [];

  /// The first and last time of each segment that holds points.
  final List<({int start, int end})> _segments = [];
  bool _opensSegment = true;

  void startSegment() => _opensSegment = true;

  void addPoint(GpxTrackPoint point) {
    final microseconds = point.time.microsecondsSinceEpoch;
    _samples.add(
      GpxTrackSample(
        microseconds: microseconds,
        position: LatLng(
          double.parse(gpxFormatCoordinate(point.latitude)),
          double.parse(gpxFormatCoordinate(point.longitude)),
        ),
        elevationMeters: switch (point.elevationMeters) {
          final elevation? => double.parse(gpxFormatElevation(elevation)),
          null => null,
        },
        heartRate: point.heartRate,
        powerWatts: point.powerWatts,
        cadence: point.cadence,
      ),
    );
    if (_opensSegment) {
      _segments.add((start: microseconds, end: microseconds));
      _opensSegment = false;
      return;
    }
    final segment = _segments.last;
    if (microseconds < segment.start) {
      _segments.last = (start: microseconds, end: segment.end);
    } else if (microseconds > segment.end) {
      _segments.last = (start: segment.start, end: microseconds);
    }
  }

  /// The samples in time order; samples of the same time keep their order.
  List<GpxTrackSample> get inTimeOrder {
    final indexed = _samples.indexed.toList()
      ..sort((a, b) {
        final byTime = a.$2.microseconds.compareTo(b.$2.microseconds);
        return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
      });
    return [for (final (_, sample) in indexed) sample];
  }

  /// The times (microseconds) at which recording resumed after a pause: the
  /// start of each segment that begins after every earlier one ended.
  Set<int> get resumeTimes {
    if (_segments.isEmpty) {
      return const {};
    }
    final ordered = [..._segments]..sort((a, b) => a.start.compareTo(b.start));
    final resumes = <int>{};
    var ended = ordered.first.end;
    for (final segment in ordered.skip(1)) {
      if (segment.start > ended) {
        resumes.add(segment.start);
      }
      if (segment.end > ended) {
        ended = segment.end;
      }
    }
    return resumes;
  }
}
