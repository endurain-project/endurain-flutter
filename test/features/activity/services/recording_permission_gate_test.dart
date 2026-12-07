import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/recording_permission_gate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

import '../../../helpers/fake_location_platform_adapter.dart';

RecordingPermissionGate _gate({
  bool serviceEnabled = true,
  LocationPermission permission = LocationPermission.whileInUse,
  LocationPermission requested = LocationPermission.whileInUse,
  LocationAccuracyStatus accuracy = LocationAccuracyStatus.precise,
  LocationAccuracyStatus requestedAccuracy = LocationAccuracyStatus.precise,
}) {
  return RecordingPermissionGate(
    LocationService(
      platformAdapter: FakeLocationPlatformAdapter(
        serviceEnabled: serviceEnabled,
        permission: permission,
        requestedPermission: requested,
        accuracy: accuracy,
        requestedAccuracy: requestedAccuracy,
      ),
    ),
  );
}

void main() {
  group('RecordingPermissionGate.locationError', () {
    test('reports a disabled location service', () async {
      expect(
        await _gate(serviceEnabled: false).locationError(),
        ActivityRecordingError.locationServiceDisabled,
      );
    });

    test('allows while-in-use and always permission', () async {
      expect(await _gate().locationError(), isNull);
      expect(
        await _gate(permission: LocationPermission.always).locationError(),
        isNull,
      );
    });

    test('requests permission when undecided and allows a grant', () async {
      final gate = _gate(permission: LocationPermission.denied);
      expect(await gate.locationError(), isNull);
    });

    test('reports a denied request', () async {
      final gate = _gate(
        permission: LocationPermission.denied,
        requested: LocationPermission.denied,
      );
      expect(
        await gate.locationError(),
        ActivityRecordingError.locationPermissionDenied,
      );
    });

    test('reports permanent denial', () async {
      expect(
        await _gate(permission: LocationPermission.deniedForever)
            .locationError(),
        ActivityRecordingError.locationPermissionDeniedForever,
      );
    });

    test('treats an undeterminable permission as denied', () async {
      expect(
        await _gate(permission: LocationPermission.unableToDetermine)
            .locationError(),
        ActivityRecordingError.locationPermissionDenied,
      );
    });

    test('asks for precise location when access is approximate', () async {
      expect(
        await _gate(accuracy: LocationAccuracyStatus.reduced).locationError(),
        isNull,
      );
    });

    test('refuses to record with approximate location only', () async {
      final gate = _gate(
        accuracy: LocationAccuracyStatus.reduced,
        requestedAccuracy: LocationAccuracyStatus.reduced,
      );
      expect(
        await gate.locationError(),
        ActivityRecordingError.locationPrecisionRequired,
      );
      expect(await gate.isLocationReady(), isFalse);
    });

    test('reports denied permission before accuracy', () async {
      expect(
        await _gate(
          permission: LocationPermission.deniedForever,
          accuracy: LocationAccuracyStatus.reduced,
          requestedAccuracy: LocationAccuracyStatus.reduced,
        ).locationError(),
        ActivityRecordingError.locationPermissionDeniedForever,
      );
    });
  });

  group('recordingErrorForRecorderFailure', () {
    test('maps each reason', () {
      expect(
        recordingErrorForRecorderFailure(
          ActivityRecorderFailureReason.locationUnavailable,
        ),
        ActivityRecordingError.locationServiceDisabled,
      );
      expect(
        recordingErrorForRecorderFailure(
          ActivityRecorderFailureReason.permissionLost,
        ),
        ActivityRecordingError.locationPermissionDenied,
      );
      expect(
        recordingErrorForRecorderFailure(
          ActivityRecorderFailureReason.persistenceFailed,
        ),
        ActivityRecordingError.localSaveFailed,
      );
      expect(
        recordingErrorForRecorderFailure(
          ActivityRecorderFailureReason.precisionRequired,
        ),
        ActivityRecordingError.locationPrecisionRequired,
      );
      expect(
        recordingErrorForRecorderFailure(null),
        ActivityRecordingError.locationStreamFailed,
      );
    });
  });
}
