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

/// A trackpoint of an activity recorded without GPS: a time, and the heart
/// rate at it when known.
class TcxTrackPoint {
  const TcxTrackPoint({required this.time, this.heartRate});

  final DateTime time;
  final int? heartRate;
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

/// Builds a TCX document with one lap that holds [tracks], one `Track` each.
///
/// The server reads the lap's [totalTimeSeconds] as the moving time and its
/// [distanceMeters] as the distance of the activity, and [startedAt] as its
/// start. The gap between two tracks is a pause.
///
/// No `Calories` element is written: the server keeps calories a file holds as
/// recorded and never estimates them, so a 0 would pin the activity at 0 kcal,
/// whereas without it the server estimates them as it does for a GPX file.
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
  if (tracks.isEmpty || tracks.any((track) => track.isEmpty)) {
    throw ArgumentError.value(
      tracks,
      'tracks',
      'must hold at least one track, each with a trackpoint',
    );
  }
  final start = gpxFormatTimestamp(startedAt);
  final buffer = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln(
      '<TrainingCenterDatabase '
      'xmlns="http://www.garmin.com/xmlschemas/TrainingCenterDatabase/v2">',
    )
    ..writeln('  <Activities>')
    ..writeln('    <Activity Sport="${sport.value}">')
    ..writeln('      <Id>$start</Id>')
    ..writeln('      <Lap StartTime="$start">')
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
  for (final track in tracks) {
    buffer.writeln('        <Track>');
    for (final point in track) {
      buffer
        ..writeln('          <Trackpoint>')
        ..writeln('            <Time>${gpxFormatTimestamp(point.time)}</Time>');
      if (point.heartRate case final heartRate?) {
        buffer
          ..writeln('            <HeartRateBpm>')
          ..writeln('              <Value>$heartRate</Value>')
          ..writeln('            </HeartRateBpm>');
      }
      buffer.writeln('          </Trackpoint>');
    }
    buffer.writeln('        </Track>');
  }
  buffer
    ..writeln('      </Lap>')
    ..writeln('    </Activity>')
    ..writeln('  </Activities>')
    ..writeln('</TrainingCenterDatabase>');
  return buffer.toString();
}
