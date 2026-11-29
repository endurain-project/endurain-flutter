import 'package:endurain/core/utils/platform_utils.dart';
import 'package:geolocator/geolocator.dart';

abstract class LocationPlatformAdapter {
  Future<bool> isLocationServiceEnabled();

  Future<LocationPermission> checkPermission();

  Future<LocationPermission> requestPermission();

  /// Whether granted location access is precise or approximate.
  Future<LocationAccuracyStatus> getLocationAccuracy();

  /// Asks the user to allow precise location and returns the accuracy that
  /// results.
  Future<LocationAccuracyStatus> requestPreciseAccuracy();

  Future<Position> getCurrentPosition({
    required LocationSettings locationSettings,
  });

  Stream<Position> getPositionStream({
    required LocationSettings locationSettings,
  });

  Future<bool> openLocationSettings();

  Future<bool> openAppSettings();
}

class GeolocatorLocationPlatformAdapter implements LocationPlatformAdapter {
  const GeolocatorLocationPlatformAdapter();

  /// Key of the purpose string under
  /// `NSLocationTemporaryUsageDescriptionDictionary` in the iOS Info.plist,
  /// shared with the native recorder (`CoreLocationActivityRecorder`).
  static const String fullAccuracyPurposeKey = 'EndurainActivityRecording';

  @override
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  @override
  Future<LocationPermission> checkPermission() {
    return Geolocator.checkPermission();
  }

  @override
  Future<LocationPermission> requestPermission() {
    return Geolocator.requestPermission();
  }

  @override
  Future<LocationAccuracyStatus> getLocationAccuracy() {
    return Geolocator.getLocationAccuracy();
  }

  /// iOS grants full accuracy temporarily, for this use of the app. Android
  /// has no temporary grant: requesting the location permission again shows
  /// the approximate/precise choice (Android 12+), so the request is repeated
  /// and the resulting accuracy read back.
  @override
  Future<LocationAccuracyStatus> requestPreciseAccuracy() async {
    if (PlatformUtils.isApplePlatform) {
      return Geolocator.requestTemporaryFullAccuracy(
        purposeKey: fullAccuracyPurposeKey,
      );
    }
    await Geolocator.requestPermission();
    return Geolocator.getLocationAccuracy();
  }

  @override
  Future<Position> getCurrentPosition({
    required LocationSettings locationSettings,
  }) {
    return Geolocator.getCurrentPosition(locationSettings: locationSettings);
  }

  @override
  Stream<Position> getPositionStream({
    required LocationSettings locationSettings,
  }) {
    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  @override
  Future<bool> openLocationSettings() {
    return Geolocator.openLocationSettings();
  }

  @override
  Future<bool> openAppSettings() {
    return Geolocator.openAppSettings();
  }
}
