import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';

/// What the app may read and write, per kind of health data.
typedef HealthAccessGrants = ({
  HealthDataAccessDetails read,
  HealthDataAccessDetails write,
});

/// The app's access to Apple Health or Health Connect: the one access
/// request, and what it granted. Reading and saving data go through their own
/// adapters.
abstract interface class HealthAccessAdapter {
  /// What is allowed now, without asking the user anything.
  Future<HealthAccessGrants> grants();

  /// Whether [request] would ask the user for something: on iOS, whether
  /// HealthKit would show its sheet (once per type, and it never tells
  /// whether reading was allowed); on Android, whether a permission of the
  /// request is not granted.
  Future<bool> needsRequest();

  /// Asks for everything the app reads and writes, in one request.
  ///
  /// Throws [AppException]: [AppErrorCode.healthUnavailable] when the health
  /// platform cannot be reached, and otherwise the code a failed read would
  /// have.
  Future<void> request();
}

/// [HealthAccessAdapter] where health is not supported: nothing is allowed
/// and nothing is asked.
class UnsupportedHealthAccessAdapter implements HealthAccessAdapter {
  const UnsupportedHealthAccessAdapter();

  @override
  Future<HealthAccessGrants> grants() async => (
    read: const HealthDataAccessDetails.systemManaged([]),
    write: const HealthDataAccessDetails(kinds: []),
  );

  @override
  Future<bool> needsRequest() async => false;

  @override
  Future<void> request() async {}
}
