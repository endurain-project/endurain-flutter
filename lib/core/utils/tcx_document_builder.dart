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

/// The tracks a TCX file holds for an activity from [startedAt] to [endedAt]
/// with the readings in [segments].
///
/// Readings outside the activity are dropped (health platforms pad heart rate
/// reads around a workout), each segment is sorted by time and empty ones are
/// dropped. A trackpoint without a reading is added at [startedAt] and
/// [endedAt] where the readings stop short of them, so the file spans the whole
/// activity and the server computes the right elapsed time.
List<List<TcxTrackPoint>> tcxTracksSpanning({
  required DateTime startedAt,
  required DateTime endedAt,
  required List<List<TcxTrackPoint>> segments,
}) {
  final tracks = [
    for (final segment in segments)
      [
        for (final point in segment)
          if (!point.time.isBefore(startedAt) && !point.time.isAfter(endedAt))
            point,
      ]..sort((a, b) => a.time.compareTo(b.time)),
  ].where((track) => track.isNotEmpty).toList();
  if (tracks.isEmpty) {
    return [
      [
        TcxTrackPoint(time: startedAt),
        if (endedAt.isAfter(startedAt)) TcxTrackPoint(time: endedAt),
      ],
    ];
  }
  if (tracks.first.first.time.isAfter(startedAt)) {
    tracks.first.insert(0, TcxTrackPoint(time: startedAt));
  }
  if (tracks.last.last.time.isBefore(endedAt)) {
    tracks.last.add(TcxTrackPoint(time: endedAt));
  }
  return tracks;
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
      '${gpxFormatDecimal(totalTimeSeconds, maxFractionDigits: 1)}'
      '</TotalTimeSeconds>',
    )
    ..writeln(
      '        <DistanceMeters>'
      '${gpxFormatDecimal(distanceMeters, maxFractionDigits: 1)}'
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
