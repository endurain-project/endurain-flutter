import 'package:endurain/features/health/models/health_access.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const kinds = [
    HealthDataKind.workouts,
    HealthDataKind.workoutRoutes,
    HealthDataKind.heartRate,
  ];

  group('HealthDataAccessDetails', () {
    test('undisclosed access claims no grant and may be allowed', () {
      // Built at run time: a const expression never runs the constructor.
      const create = HealthDataAccessDetails.systemManaged;
      final details = create(kinds);

      expect(details.canInspectIndividualPermissions, isFalse);
      expect(details.hasKnownMissing, isFalse);
      expect(details.mayBeAllowed(HealthDataKind.workouts), isTrue);
    });

    test('reports each kind and what is known missing', () {
      const missing = HealthDataAccessDetails(
        kinds: kinds,
        allowed: {HealthDataKind.workouts, HealthDataKind.heartRate},
      );
      final allowed = HealthDataAccessDetails(
        kinds: kinds,
        allowed: kinds.toSet(),
      );

      expect(
        missing.statusOf(HealthDataKind.workouts),
        HealthDataAccessStatus.allowed,
      );
      expect(
        missing.statusOf(HealthDataKind.workoutRoutes),
        HealthDataAccessStatus.needsAttention,
      );
      expect(missing.mayBeAllowed(HealthDataKind.workoutRoutes), isFalse);
      expect(missing.hasKnownMissing, isTrue);
      expect(allowed.hasKnownMissing, isFalse);
    });
  });

  group('HealthAccess', () {
    const someReads = HealthDataAccessDetails(
      kinds: kinds,
      allowed: {HealthDataKind.workouts},
    );

    test('saves once workouts may be written, whatever else is missing', () {
      const access = HealthAccess(
        sdkStatus: HealthSdkStatus.available,
        write: HealthDataAccessDetails(
          kinds: kinds,
          allowed: {HealthDataKind.workouts},
        ),
      );

      expect(access.canSave, isTrue);
      expect(access.hasMissingAccess, isTrue);
    });

    test('counts missing reads only when the import can be used', () {
      const writes = HealthDataAccessDetails(
        kinds: kinds,
        allowed: {
          HealthDataKind.workouts,
          HealthDataKind.workoutRoutes,
          HealthDataKind.heartRate,
        },
      );

      expect(
        const HealthAccess(
          sdkStatus: HealthSdkStatus.available,
          read: someReads,
          write: writes,
        ).hasMissingAccess,
        isFalse,
      );
      expect(
        const HealthAccess(
          sdkStatus: HealthSdkStatus.available,
          read: someReads,
          write: writes,
          importAvailable: true,
        ).hasMissingAccess,
        isTrue,
      );
    });

    test('cannot save before anything is reported', () {
      expect(
        const HealthAccess(sdkStatus: HealthSdkStatus.available).canSave,
        isFalse,
      );
    });
  });
}
