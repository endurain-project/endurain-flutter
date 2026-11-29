import 'package:endurain/core/location/location_settings_builder.dart';
import 'package:endurain/core/services/platform/location_platform_adapter.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  LocationService({LocationPlatformAdapter? platformAdapter})
    : _platformAdapter =
          platformAdapter ?? const GeolocatorLocationPlatformAdapter();

  final LocationPlatformAdapter _platformAdapter;

  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return _platformAdapter.isLocationServiceEnabled();
  }

  /// Check location permission status
  Future<LocationPermission> checkPermission() async {
    return _platformAdapter.checkPermission();
  }

  /// Request location permission
  Future<LocationPermission> requestPermission() async {
    return _platformAdapter.requestPermission();
  }

  /// Whether granted location access is precise or approximate.
  Future<LocationAccuracyStatus> getLocationAccuracy() {
    return _platformAdapter.getLocationAccuracy();
  }

  /// Asks the user to allow precise location; returns the resulting accuracy.
  Future<LocationAccuracyStatus> requestPreciseAccuracy() {
    return _platformAdapter.requestPreciseAccuracy();
  }

  /// Get current position
  /// Returns null if permission is denied or location service is disabled
  Future<Position?> getCurrentPosition() async {
    // Every platform call can throw (e.g. a PlatformException from the
    // permission or service channels), so the whole flow is guarded.
    try {
      if (!await isLocationServiceEnabled()) {
        return null;
      }

      var permission = await checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      return await _platformAdapter.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: LocationDistanceFilters.currentPositionMeters,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  /// Get position stream for continuous (foreground) tracking.
  Stream<Position> getPositionStream({
    int distanceFilter = LocationDistanceFilters.mapMeters,
  }) {
    return _platformAdapter.getPositionStream(
      locationSettings: buildLocationSettings(distanceFilter: distanceFilter),
    );
  }

  /// Opens the system page for device-wide location services.
  Future<bool> openLocationSettings() async {
    return _platformAdapter.openLocationSettings();
  }

  /// Open app settings (useful when permission is permanently denied)
  Future<bool> openAppSettings() async {
    return _platformAdapter.openAppSettings();
  }
}
