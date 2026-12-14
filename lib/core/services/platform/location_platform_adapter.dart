import 'package:endurain/core/location/location_settings.dart';
import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:geolocator/geolocator.dart';

abstract class LocationPlatformAdapter {
  Future<bool> isLocationServiceEnabled();

  Future<LocationAccess> checkPermission();

  Future<LocationAccess> requestPermission();

  /// Whether granted location access is precise or approximate.
  Future<LocationPrecision> getLocationAccuracy();

  /// Asks the user to allow precise location and returns the precision that
  /// results.
  Future<LocationPrecision> requestPreciseAccuracy();

  /// One high-accuracy position.
  Future<LocationFix> getCurrentPosition();

  /// High-accuracy positions, each at least [distanceFilterMeters] from the
  /// previous one.
  Stream<LocationFix> getPositionStream({required int distanceFilterMeters});

  Future<bool> openLocationSettings();

  Future<bool> openAppSettings();
}

/// The only code that sees `geolocator` and its types; the rest of the app
/// uses the ones in `location_types.dart`.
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
  Future<LocationAccess> checkPermission() async {
    return accessOf(await Geolocator.checkPermission());
  }

  @override
  Future<LocationAccess> requestPermission() async {
    return accessOf(await Geolocator.requestPermission());
  }

  @override
  Future<LocationPrecision> getLocationAccuracy() async {
    return precisionOf(await Geolocator.getLocationAccuracy());
  }

  /// iOS grants full accuracy temporarily, for this use of the app. Android
  /// has no temporary grant: requesting the location permission again shows
  /// the approximate/precise choice (Android 12+), so the request is repeated
  /// and the resulting accuracy read back.
  @override
  Future<LocationPrecision> requestPreciseAccuracy() async {
    if (PlatformUtils.isApplePlatform) {
      return precisionOf(
        await Geolocator.requestTemporaryFullAccuracy(
          purposeKey: fullAccuracyPurposeKey,
        ),
      );
    }
    await Geolocator.requestPermission();
    return getLocationAccuracy();
  }

  @override
  Future<LocationFix> getCurrentPosition() async {
    return fixOf(
      await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: LocationDistanceFilters.currentPositionMeters,
        ),
      ),
    );
  }

  @override
  Stream<LocationFix> getPositionStream({required int distanceFilterMeters}) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilterMeters,
      ),
    ).map(fixOf);
  }

  @override
  Future<bool> openLocationSettings() {
    return Geolocator.openLocationSettings();
  }

  @override
  Future<bool> openAppSettings() {
    return Geolocator.openAppSettings();
  }

  static LocationAccess accessOf(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.denied => LocationAccess.denied,
      LocationPermission.deniedForever => LocationAccess.deniedForever,
      LocationPermission.whileInUse => LocationAccess.whileInUse,
      LocationPermission.always => LocationAccess.always,
      LocationPermission.unableToDetermine => LocationAccess.unableToDetermine,
    };
  }

  static LocationPrecision precisionOf(LocationAccuracyStatus status) {
    return switch (status) {
      LocationAccuracyStatus.reduced => LocationPrecision.reduced,
      LocationAccuracyStatus.precise => LocationPrecision.precise,
      LocationAccuracyStatus.unknown => LocationPrecision.unknown,
    };
  }

  /// [position] as a [LocationFix]. A negative or NaN heading is the
  /// platform's "no heading".
  static LocationFix fixOf(Position position) {
    final heading = position.heading;
    return LocationFix(
      latitude: position.latitude,
      longitude: position.longitude,
      headingDegrees: heading.isNaN || heading < 0 ? null : heading,
    );
  }
}
