import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:health/health.dart';

// The app's one Health access request, pinned by
// test/fixtures/health_access.json together with the Apple Watch app's
// request (WorkoutHealthKit.swift) and the Health Connect request
// (HealthConnectAccess.kt).

/// The distance type of every sport the iPhone and Apple Watch apps save.
const List<HealthDataType> _healthKitDistanceTypes = [
  HealthDataType.DISTANCE_WALKING_RUNNING,
  HealthDataType.DISTANCE_CYCLING,
  HealthDataType.DISTANCE_SWIMMING,
  HealthDataType.DISTANCE_DOWNHILL_SNOW_SPORTS,
  HealthDataType.DISTANCE_ROWING,
  HealthDataType.DISTANCE_PADDLE_SPORTS,
  HealthDataType.DISTANCE_CROSS_COUNTRY_SKIING,
  HealthDataType.DISTANCE_SKATING_SPORTS,
];

/// The types HealthKit has only since iOS 18. An earlier iOS saves the distance
/// of these sports as walking and running distance (HealthWorkoutWriter.swift),
/// and the `health` plugin reports such a type as not allowed there.
const Set<HealthDataType> healthKitTypesSinceIos18 = {
  HealthDataType.DISTANCE_ROWING,
  HealthDataType.DISTANCE_PADDLE_SPORTS,
  HealthDataType.DISTANCE_CROSS_COUNTRY_SKIING,
  HealthDataType.DISTANCE_SKATING_SPORTS,
};

/// What the iPhone and Apple Watch apps read from HealthKit: workouts and
/// their routes for the import, heart rate to avoid saving it twice and live
/// during a recording, and the distance of every sport the watch records and
/// energy, which the watch shows live.
const List<HealthDataType> healthKitReadTypes = [
  HealthDataType.WORKOUT,
  HealthDataType.WORKOUT_ROUTE,
  HealthDataType.HEART_RATE,
  ..._healthKitDistanceTypes,
  HealthDataType.ACTIVE_ENERGY_BURNED,
  HealthDataType.BASAL_ENERGY_BURNED,
];

/// What the iPhone and Apple Watch apps save to HealthKit: the workout with
/// its route, distance, heart rate and, from the watch, energy burned.
const List<HealthDataType> healthKitShareTypes = [
  HealthDataType.WORKOUT,
  HealthDataType.WORKOUT_ROUTE,
  HealthDataType.HEART_RATE,
  ..._healthKitDistanceTypes,
  HealthDataType.ACTIVE_ENERGY_BURNED,
];

/// The HealthKit types behind each kind the Health access screen shows.
const Map<HealthDataKind, List<HealthDataType>> healthKitKindTypes = {
  HealthDataKind.workouts: [HealthDataType.WORKOUT],
  HealthDataKind.workoutRoutes: [HealthDataType.WORKOUT_ROUTE],
  HealthDataKind.heartRate: [HealthDataType.HEART_RATE],
  HealthDataKind.distance: _healthKitDistanceTypes,
  HealthDataKind.energy: [HealthDataType.ACTIVE_ENERGY_BURNED],
};

/// The reads the import uses, which the screen lists on iOS.
const List<HealthDataKind> healthKitImportKinds = [
  HealthDataKind.workouts,
  HealthDataKind.workoutRoutes,
  HealthDataKind.heartRate,
];

/// The HealthKit request: every read and shared type in one, a type both
/// read and shared asked for once with [HealthDataAccess.READ_WRITE]. iOS
/// shows its sheet once per type, so a request leaving a type out must never
/// be made.
({List<HealthDataType> types, List<HealthDataAccess> permissions})
healthKitAccessRequest() {
  final types = {...healthKitReadTypes, ...healthKitShareTypes}.toList();
  return (
    types: types,
    permissions: [
      for (final type in types)
        healthKitReadTypes.contains(type) && healthKitShareTypes.contains(type)
            ? HealthDataAccess.READ_WRITE
            : healthKitReadTypes.contains(type)
            ? HealthDataAccess.READ
            : HealthDataAccess.WRITE,
    ],
  );
}

/// The Health Connect read permission behind each kind: only what the import
/// uses, as Play's minimum-scope policy requires.
const Map<HealthDataKind, String> healthConnectReadPermissions = {
  HealthDataKind.workouts: 'android.permission.health.READ_EXERCISE',
  HealthDataKind.workoutRoutes:
      'android.permission.health.READ_EXERCISE_ROUTES',
  HealthDataKind.heartRate: 'android.permission.health.READ_HEART_RATE',
  HealthDataKind.distance: 'android.permission.health.READ_DISTANCE',
};

/// The Health Connect write permission behind each kind of a saved recording.
const Map<HealthDataKind, String> healthConnectWritePermissions = {
  HealthDataKind.workouts: 'android.permission.health.WRITE_EXERCISE',
  HealthDataKind.workoutRoutes:
      'android.permission.health.WRITE_EXERCISE_ROUTE',
  HealthDataKind.heartRate: 'android.permission.health.WRITE_HEART_RATE',
  HealthDataKind.distance: 'android.permission.health.WRITE_DISTANCE',
};
