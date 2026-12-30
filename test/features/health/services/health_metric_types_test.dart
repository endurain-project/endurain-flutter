import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/services/health_metric_types.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

/// The HealthKit identifier the `health` plugin asks for, per type. A type
/// missing here fails the test.
const _healthKitIdentifiers = {
  HealthDataType.STEPS: 'HKQuantityTypeIdentifierStepCount',
  HealthDataType.SLEEP_ASLEEP: 'HKCategoryTypeIdentifierSleepAnalysis',
  HealthDataType.SLEEP_AWAKE: 'HKCategoryTypeIdentifierSleepAnalysis',
  HealthDataType.SLEEP_LIGHT: 'HKCategoryTypeIdentifierSleepAnalysis',
  HealthDataType.SLEEP_DEEP: 'HKCategoryTypeIdentifierSleepAnalysis',
  HealthDataType.SLEEP_REM: 'HKCategoryTypeIdentifierSleepAnalysis',
  HealthDataType.WEIGHT: 'HKQuantityTypeIdentifierBodyMass',
  HealthDataType.BODY_FAT_PERCENTAGE:
      'HKQuantityTypeIdentifierBodyFatPercentage',
  HealthDataType.WATER: 'HKQuantityTypeIdentifierDietaryWater',
  HealthDataType.RESTING_HEART_RATE: 'HKQuantityTypeIdentifierRestingHeartRate',
  HealthDataType.HEART_RATE: 'HKQuantityTypeIdentifierHeartRate',
  HealthDataType.HEART_RATE_VARIABILITY_SDNN:
      'HKQuantityTypeIdentifierHeartRateVariabilitySDNN',
  HealthDataType.BLOOD_OXYGEN: 'HKQuantityTypeIdentifierOxygenSaturation',
  HealthDataType.RESPIRATORY_RATE: 'HKQuantityTypeIdentifierRespiratoryRate',
  HealthDataType.SLEEP_WRIST_TEMPERATURE:
      'HKQuantityTypeIdentifierAppleSleepingWristTemperature',
};

/// The request for daily health data against test/fixtures/health_access.json,
/// which the native requests are also tested against.
void main() {
  final fixture = jsonDecode(
    File('test/fixtures/health_access.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final requested =
      ((fixture['healthKit'] as Map<String, dynamic>)['dailyRead'] as List)
          .toSet();

  test('asks HealthKit for the shared set', () {
    expect({
      for (final type in healthKitDailyReadTypes) _healthKitIdentifiers[type],
    }, requested);
    expect(healthKitDailyReadTypes, hasLength(requested.length));
  });

  test('reads nothing from HealthKit it did not ask for', () {
    final read = {
      ...healthKitSleepTypes,
      for (final kind in HealthMetricKind.values)
        ...healthMeasurementTypes(kind, isAndroid: false),
    };
    expect(
      requested,
      containsAll({for (final type in read) _healthKitIdentifiers[type]}),
    );
  });

  test('knows the Health Connect permission of each kind', () {
    final permissions =
        (fixture['healthConnect'] as Map<String, dynamic>)['dailyRead'] as Map;
    expect(
      {
        for (final MapEntry(:key, :value)
            in healthConnectDailyPermissions.entries)
          key.name: value,
      },
      {
        for (final kind in HealthMetricKind.values)
          kind.name: permissions[kind.name],
      },
    );
  });

  test('every type exists on its platform', () {
    for (final (isAndroid, sleep, platform) in [
      (true, healthConnectSleepTypes, dataTypeKeysAndroid),
      (false, healthKitSleepTypes, dataTypeKeysIOS),
    ]) {
      expect(platform, containsAll(sleep));
      for (final kind in HealthMetricKind.values) {
        expect(
          platform,
          containsAll(healthMeasurementTypes(kind, isAndroid: isAndroid)),
        );
      }
    }
  });
}
