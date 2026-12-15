import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/gpx_formatting.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:latlong2/latlong.dart';

/// One trackpoint as the server reads it from a GPX or TCX file.
class TrackSample {
  const TrackSample({
    required this.microseconds,
    this.position,
    this.elevationMeters,
    this.heartRate,
    this.powerWatts,
    this.cadence,
  });

  /// Time since the epoch.
  final int microseconds;

  /// `null` for a point of a file without positions (TCX), or once cleaning
  /// has dropped a position nobody could have reached.
  final LatLng? position;

  final double? elevationMeters;
  final int? heartRate;
  final int? powerWatts;
  final int? cadence;

  /// [microseconds] in seconds.
  double get seconds => microseconds / Duration.microsecondsPerSecond;

  /// The seconds from [earlier] to this sample.
  double secondsSince(TrackSample earlier) =>
      (microseconds - earlier.microseconds) / Duration.microsecondsPerSecond;
}

/// Collects the points written to a GPX or TCX file as the server will read
/// them back: rounded to the digits the file holds and in time order.
///
/// Feed it the same segments and points as the file's writer.
class TrackSamples {
  final List<TrackSample> _samples = [];

  /// The first and last time of each segment that holds points.
  final List<({int start, int end})> _segments = [];
  bool _opensSegment = true;

  /// The next point added opens a new segment, as a new `trkseg` or `Track`
  /// does.
  void startSegment() => _opensSegment = true;

  /// Records [point] as the GPX file will hold it.
  void addPoint(GpxTrackPoint point) {
    _add(
      TrackSample(
        microseconds: point.time.microsecondsSinceEpoch,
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
  }

  /// Records [point] as the TCX file will hold it: a time and the heart rate
  /// at it, without a position.
  void addTimedPoint(TcxTrackPoint point) {
    _add(
      TrackSample(
        microseconds: point.time.microsecondsSinceEpoch,
        heartRate: point.heartRate,
      ),
    );
  }

  void _add(TrackSample sample) {
    _samples.add(sample);
    final microseconds = sample.microseconds;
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
  List<TrackSample> get inTimeOrder {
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
