import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:health/health.dart';

// The app's Health access request for the import of daily health data, pinned
// by test/fixtures/health_access.json together with the Health Connect request
// (HealthConnectAccess.kt).

/// What the import of daily health data asks HealthKit to read. Always asked
/// for as a whole, whichever kinds are switched on: iOS shows its sheet once
/// per type.
const List<HealthDataType> healthKitDailyReadTypes = [
  HealthDataType.STEPS,
  // Stands for sleep analysis, of which the plugin has a type per phase.
  HealthDataType.SLEEP_ASLEEP,
  HealthDataType.WEIGHT,
  HealthDataType.BODY_FAT_PERCENTAGE,
  HealthDataType.WATER,
  HealthDataType.RESTING_HEART_RATE,
  HealthDataType.HEART_RATE,
  HealthDataType.HEART_RATE_VARIABILITY_SDNN,
  HealthDataType.BLOOD_OXYGEN,
  HealthDataType.RESPIRATORY_RATE,
  HealthDataType.SLEEP_WRIST_TEMPERATURE,
];

/// The Health Connect permission without which a kind has nothing to import.
/// What else is asked for only adds detail to a night or a weight.
const Map<HealthMetricKind, String> healthConnectDailyPermissions = {
  HealthMetricKind.steps: 'android.permission.health.READ_STEPS',
  HealthMetricKind.sleep: 'android.permission.health.READ_SLEEP',
  HealthMetricKind.weight: 'android.permission.health.READ_WEIGHT',
  HealthMetricKind.water: 'android.permission.health.READ_HYDRATION',
};

/// The phases of sleep HealthKit stores.
const List<HealthDataType> healthKitSleepTypes = [
  HealthDataType.SLEEP_ASLEEP,
  HealthDataType.SLEEP_AWAKE,
  HealthDataType.SLEEP_LIGHT,
  HealthDataType.SLEEP_DEEP,
  HealthDataType.SLEEP_REM,
];

/// The sessions Health Connect stores, and the stages in them. Unknown stages
/// say nothing and are not read.
const List<HealthDataType> healthConnectSleepTypes = [
  HealthDataType.SLEEP_SESSION,
  HealthDataType.SLEEP_ASLEEP,
  HealthDataType.SLEEP_AWAKE,
  HealthDataType.SLEEP_AWAKE_IN_BED,
  HealthDataType.SLEEP_OUT_OF_BED,
  HealthDataType.SLEEP_LIGHT,
  HealthDataType.SLEEP_DEEP,
  HealthDataType.SLEEP_REM,
];

/// The measurements read for each kind besides its main data, by platform.
Set<HealthDataType> healthMeasurementTypes(
  HealthMetricKind kind, {
  required bool isAndroid,
}) => switch (kind) {
  HealthMetricKind.steps => const {},
  HealthMetricKind.water => const {HealthDataType.WATER},
  HealthMetricKind.weight => {
    HealthDataType.WEIGHT,
    HealthDataType.BODY_FAT_PERCENTAGE,
    if (isAndroid) HealthDataType.BODY_WATER_MASS,
  },
  HealthMetricKind.sleep => {
    HealthDataType.RESTING_HEART_RATE,
    HealthDataType.BLOOD_OXYGEN,
    HealthDataType.RESPIRATORY_RATE,
    if (isAndroid) ...{
      HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
      HealthDataType.SKIN_TEMPERATURE,
    } else ...{
      HealthDataType.HEART_RATE_VARIABILITY_SDNN,
      HealthDataType.SLEEP_WRIST_TEMPERATURE,
    },
  },
};
