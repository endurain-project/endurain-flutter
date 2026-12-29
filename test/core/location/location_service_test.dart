import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/core/services/platform/location_platform_adapter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_location_platform_adapter.dart';

void main() {
  group('LocationService', () {
    test('returns null when location services are disabled', () async {
      final adapter = _FakeLocationPlatformAdapter(serviceEnabled: false);
      final service = LocationService(platformAdapter: adapter);

      expect(await service.getCurrentPosition(), isNull);
      expect(adapter.requestPermissionCalled, isFalse);
    });

    test(
      'requests permission and returns current position when granted',
      () async {
        final position = _position(latitude: 41.1, longitude: -8.6);
        final adapter = _FakeLocationPlatformAdapter(
          permission: LocationAccess.denied,
          requestedPermission: LocationAccess.whileInUse,
          currentPosition: position,
        );
        final service = LocationService(platformAdapter: adapter);

        expect(await service.getCurrentPosition(), position);
        expect(adapter.requestPermissionCalled, isTrue);
      },
    );

    test('does not request permission when it may not', () async {
      final adapter = _FakeLocationPlatformAdapter(
        permission: LocationAccess.denied,
        requestedPermission: LocationAccess.whileInUse,
      );
      final service = LocationService(platformAdapter: adapter);

      expect(
        await service.getCurrentPosition(mayRequestPermission: false),
        isNull,
      );
      expect(adapter.requestPermissionCalled, isFalse);
    });

    test('returns null when permission is denied forever', () async {
      final adapter = _FakeLocationPlatformAdapter(
        permission: LocationAccess.deniedForever,
      );
      final service = LocationService(platformAdapter: adapter);

      expect(await service.getCurrentPosition(), isNull);
    });

    test('returns null when a platform call throws', () async {
      final service = LocationService(
        platformAdapter: FakeLocationPlatformAdapter(
          platformError: PlatformException(code: 'channel-error'),
        ),
      );

      expect(await service.getCurrentPosition(), isNull);
    });
  });
}

LocationFix _position({required double latitude, required double longitude}) {
  return LocationFix(latitude: latitude, longitude: longitude);
}

class _FakeLocationPlatformAdapter implements LocationPlatformAdapter {
  _FakeLocationPlatformAdapter({
    this.serviceEnabled = true,
    this.permission = LocationAccess.whileInUse,
    this.requestedPermission = LocationAccess.whileInUse,
    LocationFix? currentPosition,
  }) : currentPosition =
           currentPosition ?? _position(latitude: 41.0, longitude: -8.0);

  final bool serviceEnabled;
  LocationAccess permission;
  final LocationAccess requestedPermission;
  final LocationFix currentPosition;
  bool requestPermissionCalled = false;

  @override
  Future<LocationAccess> checkPermission() async => permission;

  @override
  Future<LocationFix> getCurrentPosition() async {
    return currentPosition;
  }

  @override
  Stream<LocationFix> getPositionStream({required int distanceFilterMeters}) {
    return Stream.value(currentPosition);
  }

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<LocationAccess> requestPermission() async {
    requestPermissionCalled = true;
    permission = requestedPermission;
    return permission;
  }

  @override
  Future<LocationPrecision> getLocationAccuracy() async {
    return LocationPrecision.precise;
  }

  @override
  Future<LocationPrecision> requestPreciseAccuracy() async {
    return LocationPrecision.precise;
  }
}
