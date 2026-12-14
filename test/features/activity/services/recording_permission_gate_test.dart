import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/recording_permission_gate.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_location_platform_adapter.dart';

RecordingPermissionGate _gate({
  bool serviceEnabled = true,
  LocationAccess permission = LocationAccess.whileInUse,
  LocationAccess requested = LocationAccess.whileInUse,
  LocationPrecision accuracy = LocationPrecision.precise,
  LocationPrecision requestedAccuracy = LocationPrecision.precise,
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
        await _gate(permission: LocationAccess.always).locationError(),
        isNull,
      );
    });

    test('requests permission when undecided and allows a grant', () async {
      final gate = _gate(permission: LocationAccess.denied);
      expect(await gate.locationError(), isNull);
    });

    test('reports a denied request', () async {
      final gate = _gate(
        permission: LocationAccess.denied,
        requested: LocationAccess.denied,
      );
      expect(
        await gate.locationError(),
        ActivityRecordingError.locationPermissionDenied,
      );
    });

    test('reports permanent denial', () async {
      expect(
        await _gate(permission: LocationAccess.deniedForever).locationError(),
        ActivityRecordingError.locationPermissionDeniedForever,
      );
    });

    test('treats an undeterminable permission as denied', () async {
      expect(
        await _gate(permission: LocationAccess.unableToDetermine)
            .locationError(),
        ActivityRecordingError.locationPermissionDenied,
      );
    });

    test('asks for precise location when access is approximate', () async {
      expect(
        await _gate(accuracy: LocationPrecision.reduced).locationError(),
        isNull,
      );
    });

    test('refuses to record with approximate location only', () async {
      final gate = _gate(
        accuracy: LocationPrecision.reduced,
        requestedAccuracy: LocationPrecision.reduced,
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
          permission: LocationAccess.deniedForever,
          accuracy: LocationPrecision.reduced,
          requestedAccuracy: LocationPrecision.reduced,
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
