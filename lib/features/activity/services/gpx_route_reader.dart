import 'dart:isolate';

import 'package:endurain/core/utils/gpx_track_reader.dart';
import 'package:endurain/features/activity/models/gpx_route.dart';
import 'package:latlong2/latlong.dart';

/// Reads the route of the GPX file at [path], or `null` when it has no track
/// points. Throws like [readGpxFile] for a file the app did not write whole.
///
/// The file of a long activity is megabytes of text, so it is read on a
/// background isolate.
Future<GpxRoute?> readGpxRoute(String path) =>
    Isolate.run(() => _readRoute(path));

Future<GpxRoute?> _readRoute(String path) async {
  final segments = <int, List<LatLng>>{};
  await for (final (:segment, :point) in readGpxFile(path)) {
    (segments[segment] ??= []).add(LatLng(point.latitude, point.longitude));
  }
  return segments.isEmpty ? null : GpxRoute(segments: segments.values.toList());
}
