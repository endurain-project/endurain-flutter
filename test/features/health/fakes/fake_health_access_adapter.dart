import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/services/health_access_adapter.dart';

/// Reads like HealthKit's: never disclosed.
const HealthDataAccessDetails undisclosedReads =
    HealthDataAccessDetails.systemManaged([
      HealthDataKind.workouts,
      HealthDataKind.workoutRoutes,
      HealthDataKind.heartRate,
    ]);

/// Writes with every kind allowed.
const HealthDataAccessDetails allWrites = HealthDataAccessDetails(
  kinds: [
    HealthDataKind.workouts,
    HealthDataKind.workoutRoutes,
    HealthDataKind.heartRate,
    HealthDataKind.distance,
  ],
  allowed: {
    HealthDataKind.workouts,
    HealthDataKind.workoutRoutes,
    HealthDataKind.heartRate,
    HealthDataKind.distance,
  },
);

/// Health Connect reports, with [allowed] granted of the four read kinds.
HealthDataAccessDetails reportedReads(Set<HealthDataKind> allowed) =>
    HealthDataAccessDetails(
      kinds: const [
        HealthDataKind.workouts,
        HealthDataKind.workoutRoutes,
        HealthDataKind.heartRate,
        HealthDataKind.distance,
      ],
      allowed: allowed,
    );

/// Programmable [HealthAccessAdapter] that counts its calls.
class FakeHealthAccessAdapter implements HealthAccessAdapter {
  FakeHealthAccessAdapter({
    this.read = undisclosedReads,
    this.write = allWrites,
    this.needs = false,
  });

  HealthDataAccessDetails read;
  HealthDataAccessDetails write;

  /// Returned by [needsRequest].
  bool needs;

  /// What [read] and [write] become once [request] runs, when set.
  HealthAccessGrants? grantsAfterRequest;

  /// Awaited by [grants] when set, to hold a caller mid-check.
  Future<void>? grantsGate;

  /// Awaited by [request] when set, to hold it while its dialog shows.
  Future<void>? requestGate;

  /// Thrown by [request] when set.
  AppException? requestError;

  int grantsCount = 0;
  int requestCount = 0;

  @override
  Future<HealthAccessGrants> grants() async {
    grantsCount++;
    if (grantsGate case final gate?) await gate;
    return (read: read, write: write);
  }

  @override
  Future<bool> needsRequest() async => needs;

  @override
  Future<void> request() async {
    requestCount++;
    if (requestGate case final gate?) await gate;
    if (requestError case final error?) throw error;
    if (grantsAfterRequest case final after?) {
      read = after.read;
      write = after.write;
      needs = false;
    }
  }
}
