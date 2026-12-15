import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HealthDataAccessDetails', () {
    test('system-managed access does not claim individual grants', () {
      const details = HealthDataAccessDetails.systemManaged();

      expect(details.canInspectIndividualPermissions, isFalse);
      expect(details.workouts, HealthDataAccessStatus.needsAttention);
      expect(details.workoutRoutes, HealthDataAccessStatus.needsAttention);
      expect(details.heartRate, HealthDataAccessStatus.needsAttention);
    });

    test('system-managed access built at run time matches the constant', () {
      // A const expression is built by the compiler, so only a call at run
      // time runs the constructor.
      const create = HealthDataAccessDetails.systemManaged;
      final details = create();

      expect(details.canInspectIndividualPermissions, isFalse);
      expect(details.workouts, HealthDataAccessStatus.needsAttention);
      expect(details.workoutRoutes, HealthDataAccessStatus.needsAttention);
      expect(details.heartRate, HealthDataAccessStatus.needsAttention);
    });

    test('knows a read is missing only where the platform reports reads', () {
      const hidden = HealthDataAccessDetails.systemManaged();
      const missing = HealthDataAccessDetails(
        canInspectIndividualPermissions: true,
        workouts: HealthDataAccessStatus.allowed,
        heartRate: HealthDataAccessStatus.allowed,
      );
      const allowed = HealthDataAccessDetails(
        canInspectIndividualPermissions: true,
        workouts: HealthDataAccessStatus.allowed,
        workoutRoutes: HealthDataAccessStatus.allowed,
        heartRate: HealthDataAccessStatus.allowed,
      );

      expect(hidden.hasKnownMissing, isFalse);
      expect(missing.hasKnownMissing, isTrue);
      expect(allowed.hasKnownMissing, isFalse);
    });
  });
}
