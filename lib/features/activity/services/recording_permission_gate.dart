import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:geolocator/geolocator.dart';

/// Checks whether location access allows a recording to start or resume.
///
/// While-in-use access is enough on every platform: the native recorders keep
/// a recording going in the background and with the screen locked (an
/// Android location foreground service, an iOS background activity session).
/// Precise location is required: approximate fixes all fail the recorders'
/// accuracy gate, so the recording would have no route.
class RecordingPermissionGate {
  RecordingPermissionGate(this._location);

  final LocationService _location;

  /// Opens the system page for this app's permissions.
  Future<bool> openAppSettings() => _location.openAppSettings();

  /// Whether location is on, permitted and precise, asking first when it was
  /// never decided or is approximate (see [locationError]).
  Future<bool> isLocationReady() async => await locationError() == null;

  /// The blocking location error, requesting permission when still undecided
  /// and precise location when access is approximate; null when recording may
  /// proceed.
  Future<ActivityRecordingError?> locationError() async {
    if (!await _location.isLocationServiceEnabled()) {
      return ActivityRecordingError.locationServiceDisabled;
    }

    var permission = await _location.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _location.requestPermission();
    }

    final permissionError = switch (permission) {
      LocationPermission.always || LocationPermission.whileInUse => null,
      LocationPermission.denied =>
        ActivityRecordingError.locationPermissionDenied,
      LocationPermission.deniedForever =>
        ActivityRecordingError.locationPermissionDeniedForever,
      LocationPermission.unableToDetermine =>
        ActivityRecordingError.locationPermissionDenied,
    };
    return permissionError ?? await _precisionError();
  }

  /// Asks for precise location when access is approximate; the error when it
  /// stays approximate.
  Future<ActivityRecordingError?> _precisionError() async {
    if (await _location.getLocationAccuracy() ==
            LocationAccuracyStatus.precise ||
        await _location.requestPreciseAccuracy() ==
            LocationAccuracyStatus.precise) {
      return null;
    }
    return ActivityRecordingError.locationPrecisionRequired;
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
    ActivityRecorderFailureReason.precisionRequired =>
      ActivityRecordingError.locationPrecisionRequired,
    ActivityRecorderFailureReason.locationStreamFailed ||
    null => ActivityRecordingError.locationStreamFailed,
  };
}
