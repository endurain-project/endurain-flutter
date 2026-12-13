import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// Vincenty (WGS-84 ellipsoid) calculator matching the geodesic distance the
/// Endurain backend applies to uploaded GPX files.
///
/// Rounding is disabled: `latlong2` rounds every result to whole meters by
/// default, which discards a large fraction of each leg on tracks sampled a few
/// meters apart and skews the accumulated total.
const Distance geodesicDistance = Distance(roundResult: false);

/// Returns the geodesic distance in meters between two geographic coordinates.
///
/// [distance] may be injected in tests to control or stub the calculation.
double geoDistanceMeters(
  double fromLat,
  double fromLng,
  double toLat,
  double toLng, {
  Distance? distance,
}) {
  return (distance ?? geodesicDistance).as(
    LengthUnit.Meter,
    LatLng(fromLat, fromLng),
    LatLng(toLat, toLng),
  );
}

/// Mean earth radius in metres the server's great-circle distance uses.
const double _earthRadiusMeters = 6371009;

/// Returns the great-circle distance in metres between two positions.
///
/// The server judges whether a step is plausible and whether an athlete moves
/// by this distance, and measures the track itself with [geoDistanceMeters].
double greatCircleMeters(LatLng from, LatLng to) {
  final fromLat = from.latitudeInRad;
  final toLat = to.latitudeInRad;
  final deltaLng = to.longitudeInRad - from.longitudeInRad;
  final east = math.cos(toLat) * math.sin(deltaLng);
  final north =
      math.cos(fromLat) * math.sin(toLat) -
      math.sin(fromLat) * math.cos(toLat) * math.cos(deltaLng);
  return _earthRadiusMeters *
      math.atan2(
        math.sqrt(east * east + north * north),
        math.sin(fromLat) * math.sin(toLat) +
            math.cos(fromLat) * math.cos(toLat) * math.cos(deltaLng),
      );
}
