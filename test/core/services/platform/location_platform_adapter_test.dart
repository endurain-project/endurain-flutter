import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/core/services/platform/location_platform_adapter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  group('GeolocatorLocationPlatformAdapter', () {
    test('maps every permission to the access of the same name', () {
      for (final permission in LocationPermission.values) {
        expect(
          GeolocatorLocationPlatformAdapter.accessOf(permission).name,
          permission.name,
        );
      }
    });

    test('maps every accuracy status to the precision of the same name', () {
      for (final status in LocationAccuracyStatus.values) {
        expect(
          GeolocatorLocationPlatformAdapter.precisionOf(status).name,
          status.name,
        );
      }
    });

    test('keeps the position and a valid heading', () {
      final fix = GeolocatorLocationPlatformAdapter.fixOf(
        _position(heading: 181),
      );

      expect(fix.latitude, 41.1579);
      expect(fix.longitude, -8.6291);
      expect(fix.headingDegrees, 181);
    });

    for (final heading in [-1.0, double.nan]) {
      test('reads a $heading heading as none', () {
        final fix = GeolocatorLocationPlatformAdapter.fixOf(
          _position(heading: heading),
        );

        expect(fix.headingDegrees, isNull);
      });
    }

    test('the location types cover every geolocator value', () {
      expect(
        LocationAccess.values,
        hasLength(LocationPermission.values.length),
      );
      expect(
        LocationPrecision.values,
        hasLength(LocationAccuracyStatus.values.length),
      );
    });
  });
}

Position _position({required double heading}) {
  return Position(
    latitude: 41.1579,
    longitude: -8.6291,
    timestamp: DateTime.utc(2026),
    accuracy: 5,
    altitude: 10,
    altitudeAccuracy: 1,
    heading: heading,
    headingAccuracy: 1,
    speed: 3,
    speedAccuracy: 1,
  );
}
