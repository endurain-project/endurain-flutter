import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

/// What the import reads. On Health Connect only what the import uses, since
/// Play rejects unused reads; heart rate is also read before a save, to tell
/// whether Health already has it for the workout's time.
List<HealthDataType> healthReadTypes(TargetPlatform platform) => [
  HealthDataType.WORKOUT,
  HealthDataType.WORKOUT_ROUTE,
  HealthDataType.HEART_RATE,
  if (platform == TargetPlatform.android) HealthDataType.DISTANCE_DELTA,
];

/// Everything a saved recording holds. Distance has one type in Health
/// Connect and one per activity in HealthKit.
List<HealthDataType> healthWriteTypes(TargetPlatform platform) => [
  HealthDataType.WORKOUT,
  HealthDataType.WORKOUT_ROUTE,
  HealthDataType.HEART_RATE,
  if (platform == TargetPlatform.android)
    HealthDataType.DISTANCE_DELTA
  else ...[
    HealthDataType.DISTANCE_WALKING_RUNNING,
    HealthDataType.DISTANCE_CYCLING,
  ],
];

/// The single access request the app makes, for importing and saving
/// together, so the user answers one sheet or dialog. A type both read and
/// written is asked for once, with [HealthDataAccess.READ_WRITE].
({List<HealthDataType> types, List<HealthDataAccess> permissions})
healthAccessRequest(TargetPlatform platform) {
  final read = healthReadTypes(platform);
  final write = healthWriteTypes(platform);
  final types = {...read, ...write}.toList();
  return (
    types: types,
    permissions: [
      for (final type in types)
        read.contains(type) && write.contains(type)
            ? HealthDataAccess.READ_WRITE
            : read.contains(type)
            ? HealthDataAccess.READ
            : HealthDataAccess.WRITE,
    ],
  );
}
