import 'package:endurain/core/location/location_settings.dart';
import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/core/services/platform/location_platform_adapter.dart';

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
  Future<LocationAccess> checkPermission() async {
    return _platformAdapter.checkPermission();
  }

  /// Request location permission
  Future<LocationAccess> requestPermission() async {
    return _platformAdapter.requestPermission();
  }

  /// Whether granted location access is precise or approximate.
  Future<LocationPrecision> getLocationAccuracy() {
    return _platformAdapter.getLocationAccuracy();
  }

  /// Asks the user to allow precise location; returns the resulting precision.
  Future<LocationPrecision> requestPreciseAccuracy() {
    return _platformAdapter.requestPreciseAccuracy();
  }

  /// The current position, or null without location permission or with the
  /// location service off.
  ///
  /// Asks for permission that is not granted yet, unless
  /// [mayRequestPermission] is false.
  Future<LocationFix?> getCurrentPosition({
    bool mayRequestPermission = true,
  }) async {
    // Every platform call can throw (e.g. a PlatformException from the
    // permission or service channels), so the whole flow is guarded.
    try {
      if (!await isLocationServiceEnabled()) {
        return null;
      }

      var permission = await checkPermission();
      if (permission == LocationAccess.denied && mayRequestPermission) {
        permission = await requestPermission();
      }
      if (permission == LocationAccess.denied ||
          permission == LocationAccess.deniedForever) {
        return null;
      }

      return await _platformAdapter.getCurrentPosition();
    } catch (_) {
      return null;
    }
  }

  /// Positions for the map while it is in the foreground.
  Stream<LocationFix> getPositionStream() {
    return _platformAdapter.getPositionStream(
      distanceFilterMeters: LocationDistanceFilters.mapMeters,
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
