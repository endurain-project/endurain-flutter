import 'package:endurain/core/models/time_span.dart';
import 'package:endurain/core/utils/gpx_formatting.dart';

/// The sports a TCX `Activity` can name that the app writes.
enum TcxSport {
  running('Running'),
  biking('Biking'),
  other('Other');

  const TcxSport(this.value);

  /// The `Sport` attribute value of the TCX schema.
  final String value;
}

/// A TCX trackpoint: a time, and what is known at it. An activity recorded
/// without GPS has no position.
class TcxTrackPoint {
  const TcxTrackPoint({
    required this.time,
    this.latitude,
    this.longitude,
    this.altitudeMeters,
    this.heartRate,
    this.cadence,
    this.powerWatts,
  });

  final DateTime time;

  /// The position, written only when both are known.
  final double? latitude;
  final double? longitude;
  final double? altitudeMeters;
  final int? heartRate;

  /// Cadence as a GPX holds it: on foot, the rate of one leg.
  final int? cadence;
  final int? powerWatts;
}

/// [value] as a TCX lap holds it: the file writes a lap's time and distance
/// with one decimal, and the server reads and rounds that, so a metric computed
/// from the value written matches the server's.
double tcxLapValue(double value) =>
    double.parse(gpxFormatDecimal(value, maxFractionDigits: 1));

/// The tracks a TCX file holds for an activity that was active during [spans]:
/// one per span, so the gap between two is a pause.
///
/// [spans] are in time order and do not overlap. A track holds a trackpoint
/// without a reading at the start of its span, the [readings] strictly inside
/// the span in time order, and a trackpoint without a reading at the end of the
/// span when it is after the start. A reading outside every span (taken during
/// a pause, or padded around a workout by a health platform) is dropped.
List<List<TcxTrackPoint>> tcxTracksSpanning({
  required List<TimeSpan> spans,
  required List<TcxTrackPoint> readings,
}) {
  final sorted = [...readings]..sort((a, b) => a.time.compareTo(b.time));
  return [
    for (final span in spans)
      [
        TcxTrackPoint(time: span.start),
        for (final reading in sorted)
          if (reading.time.isAfter(span.start) &&
              reading.time.isBefore(span.end))
            reading,
        if (span.end.isAfter(span.start)) TcxTrackPoint(time: span.end),
      ],
  ];
}

/// One lap of a TCX document: when it started, its moving time and distance
/// as the server reads them, and the [tracks] it holds, one `Track` each. A
/// lap without a track is written without a `Track` element.
class TcxLap {
  const TcxLap({
    required this.startedAt,
    required this.totalTimeSeconds,
    required this.distanceMeters,
    required this.tracks,
  });

  final DateTime startedAt;
  final double totalTimeSeconds;
  final double distanceMeters;
  final List<List<TcxTrackPoint>> tracks;
}

/// Builds a TCX document with one lap that holds [tracks], one `Track` each.
///
/// The server reads the lap's [totalTimeSeconds] as the moving time and its
/// [distanceMeters] as the distance of the activity, and [startedAt] as its
/// start. The gap between two tracks is a pause.
///
/// Throws [ArgumentError] when [tracks] is empty or holds an empty track, as
/// the TCX schema needs a trackpoint in each track.
String buildTcxDocument({
  required TcxSport sport,
  required DateTime startedAt,
  required double totalTimeSeconds,
  required double distanceMeters,
  required List<List<TcxTrackPoint>> tracks,
}) {
  if (tracks.isEmpty) {
    throw ArgumentError.value(
      tracks,
      'tracks',
      'must hold at least one track, each with a trackpoint',
    );
  }
  return buildLappedTcxDocument(
    sport: sport,
    startedAt: startedAt,
    laps: [
      TcxLap(
        startedAt: startedAt,
        totalTimeSeconds: totalTimeSeconds,
        distanceMeters: distanceMeters,
        tracks: tracks,
      ),
    ],
  );
}

/// Builds a TCX document with one `Lap` for each of [laps], in order, whose
/// first starts at [startedAt], the activity's start. The server reads each
/// lap's time and distance, and sums the distances as the activity's.
///
/// Throws [ArgumentError] when [laps] is empty or a lap holds an empty track,
/// as the TCX schema needs a trackpoint in each track.
String buildLappedTcxDocument({
  required TcxSport sport,
  required DateTime startedAt,
  required List<TcxLap> laps,
}) {
  if (laps.isEmpty || laps.any((lap) => lap.tracks.any((t) => t.isEmpty))) {
    throw ArgumentError.value(
      laps,
      'laps',
      'must hold at least one lap, each track with a trackpoint',
    );
  }
  final buffer = StringBuffer();
  final writer = TcxDocumentWriter(buffer)
    ..writeHeader(sport: sport, startedAt: startedAt);
  for (final lap in laps) {
    writer.beginLap(
      startedAt: lap.startedAt,
      totalTimeSeconds: lap.totalTimeSeconds,
      distanceMeters: lap.distanceMeters,
    );
    for (final track in lap.tracks) {
      writer.beginTrack();
      track.forEach(writer.writePoint);
      writer.endTrack();
    }
    writer.endLap();
  }
  writer.writeFooter();
  return buffer.toString();
}

/// Writes a TCX document piece by piece to a [StringSink], so a long track can
/// be streamed to a file instead of being held in memory as one string.
///
/// Call [writeHeader]; then for each lap [beginLap], [beginTrack],
/// [writePoint] and [endTrack] for each of its tracks, and [endLap]; then
/// [writeFooter].
///
/// A lap is written with `Intensity` Active and `TriggerMethod` Manual. No
/// `Calories` element is written: the server keeps calories a file holds as
/// recorded and never estimates them, so a 0 would pin the activity at 0 kcal,
/// whereas without it the server estimates them as it does for a GPX file.
class TcxDocumentWriter {
  /// [cadenceOnFoot] writes a point's cadence as the run cadence of the
  /// activity extension rather than as a pedalling cadence.
  TcxDocumentWriter(this._sink, {bool cadenceOnFoot = false})
    : _cadenceOnFoot = cadenceOnFoot;

  final StringSink _sink;
  final bool _cadenceOnFoot;

  /// The activity extension holding a point's run cadence and power.
  static const String _activityExtensionNamespace =
      'http://www.garmin.com/xmlschemas/ActivityExtension/v2';

  /// [startedAt] is the activity's `Id`.
  void writeHeader({required TcxSport sport, required DateTime startedAt}) {
    _sink
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln(
        '<TrainingCenterDatabase '
        'xmlns="http://www.garmin.com/xmlschemas/TrainingCenterDatabase/v2">',
      )
      ..writeln('  <Activities>')
      ..writeln('    <Activity Sport="${sport.value}">')
      ..writeln('      <Id>${gpxFormatTimestamp(startedAt)}</Id>');
  }

  /// Opens a lap; the server reads [totalTimeSeconds] as its moving time and
  /// [distanceMeters] as its distance, both as [tcxLapValue] rounds them.
  void beginLap({
    required DateTime startedAt,
    required double totalTimeSeconds,
    required double distanceMeters,
  }) {
    _sink
      ..writeln('      <Lap StartTime="${gpxFormatTimestamp(startedAt)}">')
      ..writeln(
        '        <TotalTimeSeconds>'
        '${gpxFormatDecimal(tcxLapValue(totalTimeSeconds), maxFractionDigits: 1)}'
        '</TotalTimeSeconds>',
      )
      ..writeln(
        '        <DistanceMeters>'
        '${gpxFormatDecimal(tcxLapValue(distanceMeters), maxFractionDigits: 1)}'
        '</DistanceMeters>',
      )
      ..writeln('        <Intensity>Active</Intensity>')
      ..writeln('        <TriggerMethod>Manual</TriggerMethod>');
  }

  void beginTrack() => _sink.writeln('        <Track>');

  void endTrack() => _sink.writeln('        </Track>');

  void endLap() => _sink.writeln('      </Lap>');

  void writeFooter() {
    _sink
      ..writeln('    </Activity>')
      ..writeln('  </Activities>')
      ..writeln('</TrainingCenterDatabase>');
  }

  /// Writes [point] in the order the TCX schema sets: time, position,
  /// altitude, heart rate, cadence, then the activity extension.
  void writePoint(TcxTrackPoint point) {
    _sink
      ..writeln('          <Trackpoint>')
      ..writeln('            <Time>${gpxFormatTimestamp(point.time)}</Time>');
    if ((point.latitude, point.longitude) case (
      final latitude?,
      final longitude?,
    )) {
      _sink
        ..writeln('            <Position>')
        ..writeln(
          '              <LatitudeDegrees>'
          '${gpxFormatCoordinate(latitude)}</LatitudeDegrees>',
        )
        ..writeln(
          '              <LongitudeDegrees>'
          '${gpxFormatCoordinate(longitude)}</LongitudeDegrees>',
        )
        ..writeln('            </Position>');
    }
    if (point.altitudeMeters case final altitude?) {
      _sink.writeln(
        '            <AltitudeMeters>'
        '${gpxFormatElevation(altitude)}</AltitudeMeters>',
      );
    }
    if (point.heartRate case final heartRate?) {
      _sink
        ..writeln('            <HeartRateBpm>')
        ..writeln('              <Value>$heartRate</Value>')
        ..writeln('            </HeartRateBpm>');
    }
    final cadence = point.cadence;
    if (cadence != null && !_cadenceOnFoot) {
      _sink.writeln('            <Cadence>$cadence</Cadence>');
    }
    final runCadence = _cadenceOnFoot ? cadence : null;
    final power = point.powerWatts;
    if (runCadence != null || power != null) {
      _sink
        ..writeln('            <Extensions>')
        ..writeln('              <TPX xmlns="$_activityExtensionNamespace">');
      if (runCadence != null) {
        _sink.writeln('                <RunCadence>$runCadence</RunCadence>');
      }
      if (power != null) {
        _sink.writeln('                <Watts>$power</Watts>');
      }
      _sink
        ..writeln('              </TPX>')
        ..writeln('            </Extensions>');
    }
    _sink.writeln('          </Trackpoint>');
  }
}
