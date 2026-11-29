import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:geolocator/geolocator.dart';

/// Checks whether location access allows a recording to start or resume.
///
/// While-in-use access is enough on every platform: the native recorders keep
/// a recording going in the background and with the screen locked (an
/// Android location foreground service, an iOS background activity session).
class RecordingPermissionGate {
  RecordingPermissionGate(this._location);

  final LocationService _location;

  /// Opens the system page for this app's permissions.
  Future<bool> openAppSettings() => _location.openAppSettings();

  /// Whether location is on and permitted, asking for permission first when it
  /// was never decided (see [locationError]).
  Future<bool> isLocationReady() async => await locationError() == null;

  /// The blocking location error, requesting permission when still undecided;
  /// null when recording may proceed.
  Future<ActivityRecordingError?> locationError() async {
    if (!await _location.isLocationServiceEnabled()) {
      return ActivityRecordingError.locationServiceDisabled;
    }

    var permission = await _location.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _location.requestPermission();
    }

    return switch (permission) {
      LocationPermission.always || LocationPermission.whileInUse => null,
      LocationPermission.denied =>
        ActivityRecordingError.locationPermissionDenied,
      LocationPermission.deniedForever =>
        ActivityRecordingError.locationPermissionDeniedForever,
      LocationPermission.unableToDetermine =>
        ActivityRecordingError.locationPermissionDenied,
    };
  }
}

/// Maps a native recorder failure reason to the user-facing recording error.
ActivityRecordingError recordingErrorForRecorderFailure(
  ActivityRecorderFailureReason? reason,
) {
  return switch (reason) {
    ActivityRecorderFailureReason.locationUnavailable =>
      ActivityRecordingError.locationServiceDisabled,
    ActivityRecorderFailureReason.permissionLost =>
      ActivityRecordingError.locationPermissionDenied,
    ActivityRecorderFailureReason.persistenceFailed =>
      ActivityRecordingError.localSaveFailed,
    ActivityRecorderFailureReason.locationStreamFailed ||
    null => ActivityRecordingError.locationStreamFailed,
  };
}
