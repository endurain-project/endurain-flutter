import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:latlong2/latlong.dart';

/// Geometry parsed from a stored GPX document: the ordered track segments and
/// the coordinates within each. Segments preserve pause/resume boundaries so a
/// route can be drawn without connecting across gaps.
class GpxRoute {
  const GpxRoute({required this.segments});

  /// Non-empty track segments, each a list of at least one coordinate.
  final List<List<LatLng>> segments;

  /// All coordinates flattened across every segment, in order.
  List<LatLng> get points => [for (final segment in segments) ...segment];

  /// First recorded coordinate, or `null` when the route has no points.
  LatLng? get start => segments.isEmpty ? null : segments.first.first;

  /// Last recorded coordinate, or `null` when the route has no points.
  LatLng? get end => segments.isEmpty ? null : segments.last.last;
}

/// Parses a GPX 1.1 document produced by `buildGpxDocument`.
///
/// The app only ever reads GPX it authored, so this is a lightweight,
/// dependency-free reader tuned to that known structure (`<trkseg>` blocks of
/// `<trkpt lat=".." lon="..">`) rather than a general-purpose XML parser.
class GpxRouteParser {
  const GpxRouteParser();

  static final RegExp _segmentPattern = RegExp(
    r'<trkseg\b[^>]*>(.*?)</trkseg>',
    dotAll: true,
  );

  /// One `<trkpt ...>`: its attribute list, then its content unless the tag
  /// closes itself. Attributes are read separately so their order does not
  /// matter.
  static final RegExp _trackPointPattern = RegExp(
    r'<trkpt\b([^>]*?)(?:/>|>(.*?)</trkpt>)',
    dotAll: true,
  );

  /// One `name="value"` or `name='value'` attribute.
  static final RegExp _attributePattern = RegExp(
    r'''([A-Za-z_:][\w:.-]*)\s*=\s*(?:"([^"]*)"|'([^']*)')''',
  );

  static final RegExp _timePattern = RegExp(r'<time>([^<]*)</time>');
  static final RegExp _elevationPattern = RegExp(r'<ele>([^<]*)</ele>');
  static final RegExp _heartRatePattern = RegExp(
    r'<gpxtpx:hr>([^<]*)</gpxtpx:hr>',
  );

  /// Returns the parsed [GpxRoute], or `null` when [gpx] contains no valid
  /// track points.
  GpxRoute? parse(String gpx) {
    final segments = [
      for (final segment in _segmentsOf(gpx))
        [
          for (final match in _trackPointPattern.allMatches(segment))
            ?_coordinates(match),
        ],
    ].where((segment) => segment.isNotEmpty).toList();
    if (segments.isEmpty) {
      return null;
    }
    return GpxRoute(segments: segments);
  }

  /// The track of [gpx] with the time, elevation and heart rate of each
  /// point, one list per segment that holds points. Points without a valid
  /// time are left out.
  List<List<GpxTrackPoint>> parseTrack(String gpx) {
    return [
      for (final segment in _segmentsOf(gpx))
        [
          for (final match in _trackPointPattern.allMatches(segment))
            ?_trackPoint(match),
        ],
    ].where((segment) => segment.isNotEmpty).toList();
  }

  /// The content of each `<trkseg>`, or the whole document when its points
  /// are not wrapped in one.
  Iterable<String> _segmentsOf(String gpx) {
    final segments = [
      for (final match in _segmentPattern.allMatches(gpx)) match.group(1) ?? '',
    ];
    return segments.isEmpty ? [gpx] : segments;
  }

  GpxTrackPoint? _trackPoint(RegExpMatch match) {
    final coordinates = _coordinates(match);
    final content = match.group(2) ?? '';
    final time = DateTime.tryParse(_element(_timePattern, content) ?? '');
    if (coordinates == null || time == null) {
      return null;
    }
    return GpxTrackPoint(
      latitude: coordinates.latitude,
      longitude: coordinates.longitude,
      time: time.toUtc(),
      elevationMeters: double.tryParse(
        _element(_elevationPattern, content) ?? '',
      ),
      heartRate: int.tryParse(_element(_heartRatePattern, content) ?? ''),
    );
  }

  String? _element(RegExp pattern, String content) =>
      pattern.firstMatch(content)?.group(1)?.trim();

  LatLng? _coordinates(RegExpMatch match) {
    String? latText;
    String? lonText;
    for (final attribute in _attributePattern.allMatches(
      match.group(1) ?? '',
    )) {
      final value = attribute.group(2) ?? attribute.group(3) ?? '';
      switch (attribute.group(1)) {
        case 'lat':
          latText = value;
        case 'lon':
          lonText = value;
      }
    }
    final latitude = latText == null ? null : double.tryParse(latText.trim());
    final longitude = lonText == null ? null : double.tryParse(lonText.trim());
    if (latitude == null || longitude == null) {
      return null;
    }
    if (latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return null;
    }
    return LatLng(latitude, longitude);
  }
}
