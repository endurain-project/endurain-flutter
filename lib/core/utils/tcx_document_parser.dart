import 'package:endurain/core/utils/tcx_document_builder.dart';

final RegExp _trackPattern = RegExp(
  r'<Track\b[^>]*>(.*?)</Track>',
  dotAll: true,
);
final RegExp _trackpointPattern = RegExp(
  r'<Trackpoint\b[^>]*>(.*?)</Trackpoint>',
  dotAll: true,
);
final RegExp _timePattern = RegExp(r'<Time>([^<]*)</Time>');
final RegExp _heartRatePattern = RegExp(
  r'<HeartRateBpm\b[^>]*>\s*<Value>([^<]*)</Value>',
);

/// Reads the tracks of a TCX document produced by `buildTcxDocument`: one
/// list per `<Track>` that holds points, each with its UTC time and the heart
/// rate when it carries one.
///
/// The app only ever reads TCX it authored, so this is a lightweight,
/// dependency-free reader tuned to that known structure rather than a
/// general-purpose XML parser. Trackpoints without a valid time are left out,
/// and so are tracks left without points.
List<List<TcxTrackPoint>> parseTcxTracks(String tcx) {
  return [
    for (final track in _trackPattern.allMatches(tcx))
      [
        for (final point in _trackpointPattern.allMatches(track.group(1) ?? ''))
          ?_trackPoint(point.group(1) ?? ''),
      ],
  ].where((track) => track.isNotEmpty).toList();
}

TcxTrackPoint? _trackPoint(String content) {
  final time = DateTime.tryParse(
    _timePattern.firstMatch(content)?.group(1)?.trim() ?? '',
  );
  if (time == null) {
    return null;
  }
  return TcxTrackPoint(
    time: time.toUtc(),
    heartRate: int.tryParse(
      _heartRatePattern.firstMatch(content)?.group(1)?.trim() ?? '',
    ),
  );
}
