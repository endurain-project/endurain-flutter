import 'package:latlong2/latlong.dart';

/// The route of a stored GPX file: the ordered track segments and the
/// coordinates within each. Segments preserve pause/resume boundaries so a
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
