import 'dart:async';

import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/core/services/platform/location_platform_adapter.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

Position testPosition({
  double latitude = 41.0,
  double longitude = -8.0,
  double heading = 0,
}) {
  return Position(
    latitude: latitude,
    longitude: longitude,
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

class FakeLocationPlatformAdapter implements LocationPlatformAdapter {
  FakeLocationPlatformAdapter({
    Position? currentPosition,
    this.completeCurrentPosition = true,
    this.serviceEnabled = true,
    this.permission = LocationAccess.whileInUse,
    this.requestedPermission = LocationAccess.whileInUse,
    this.accuracy = LocationPrecision.precise,
    this.requestedAccuracy = LocationPrecision.precise,
    this.platformError,
  }) : currentPosition = currentPosition ?? testPosition();

  final Position currentPosition;
  final bool completeCurrentPosition;
  bool serviceEnabled;
  LocationAccess permission;
  final LocationAccess requestedPermission;

  /// The accuracy granted now, and after a request for precise location.
  LocationPrecision accuracy;
  final LocationPrecision requestedAccuracy;

  /// When set, the service/permission calls throw it (e.g. a
  /// PlatformException from the native channel).
  final PlatformException? platformError;
  int openAppSettingsCallCount = 0;
  int requestPermissionCallCount = 0;
  final _positionController = StreamController<Position>.broadcast();
  final _currentPositionCompleter = Completer<Position>();

  void _throwIfConfigured() {
    final error = platformError;
    if (error != null) {
      throw error;
    }
  }

  void addPosition(Position position) {
    _positionController.add(position);
  }

  void addPositionError(Object error) {
    _positionController.addError(error);
  }

  void completePosition() {
    if (!_currentPositionCompleter.isCompleted) {
      _currentPositionCompleter.complete(currentPosition);
    }
  }

  Future<void> close() {
    return _positionController.close();
  }

  @override
  Future<LocationAccess> checkPermission() async {
    _throwIfConfigured();
    return permission;
  }

  @override
  Future<LocationFix> getCurrentPosition() async {
    if (completeCurrentPosition) {
      return GeolocatorLocationPlatformAdapter.fixOf(currentPosition);
    }

    return GeolocatorLocationPlatformAdapter.fixOf(
      await _currentPositionCompleter.future,
    );
  }

  @override
  Stream<LocationFix> getPositionStream({required int distanceFilterMeters}) {
    return positions(distanceFilterMeters)
        .map(GeolocatorLocationPlatformAdapter.fixOf);
  }

  /// The positions [addPosition] pushes, as the test-only geolocator
  /// recorder reads them.
  Stream<Position> positions(int distanceFilterMeters) {
    return _positionController.stream;
  }

  @override
  Future<bool> isLocationServiceEnabled() async {
    _throwIfConfigured();
    return serviceEnabled;
  }

  @override
  Future<bool> openLocationSettings() async {
    return true;
  }

  @override
  Future<bool> openAppSettings() async {
    openAppSettingsCallCount += 1;
    return true;
  }

  @override
  Future<LocationAccess> requestPermission() async {
    requestPermissionCallCount += 1;
    _throwIfConfigured();
    return requestedPermission;
  }

  @override
  Future<LocationPrecision> getLocationAccuracy() async {
    _throwIfConfigured();
    return accuracy;
  }

  @override
  Future<LocationPrecision> requestPreciseAccuracy() async {
    _throwIfConfigured();
    accuracy = requestedAccuracy;
    return accuracy;
  }
}
