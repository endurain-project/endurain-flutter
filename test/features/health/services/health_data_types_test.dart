import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/services/health_data_types.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

/// The HealthKit identifier the `health` plugin asks for, per type. Only the
/// types the app uses are listed: a type missing here fails the test.
const _healthKitIdentifiers = {
  HealthDataType.WORKOUT: 'HKWorkoutTypeIdentifier',
  HealthDataType.WORKOUT_ROUTE: 'HKWorkoutRouteTypeIdentifier',
  HealthDataType.HEART_RATE: 'HKQuantityTypeIdentifierHeartRate',
  HealthDataType.DISTANCE_WALKING_RUNNING:
      'HKQuantityTypeIdentifierDistanceWalkingRunning',
  HealthDataType.DISTANCE_CYCLING: 'HKQuantityTypeIdentifierDistanceCycling',
  HealthDataType.DISTANCE_SWIMMING: 'HKQuantityTypeIdentifierDistanceSwimming',
  HealthDataType.DISTANCE_DOWNHILL_SNOW_SPORTS:
      'HKQuantityTypeIdentifierDistanceDownhillSnowSports',
  HealthDataType.DISTANCE_ROWING: 'HKQuantityTypeIdentifierDistanceRowing',
  HealthDataType.DISTANCE_PADDLE_SPORTS:
      'HKQuantityTypeIdentifierDistancePaddleSports',
  HealthDataType.DISTANCE_CROSS_COUNTRY_SKIING:
      'HKQuantityTypeIdentifierDistanceCrossCountrySkiing',
  HealthDataType.DISTANCE_SKATING_SPORTS:
      'HKQuantityTypeIdentifierDistanceSkatingSports',
  HealthDataType.ACTIVE_ENERGY_BURNED:
      'HKQuantityTypeIdentifierActiveEnergyBurned',
  HealthDataType.BASAL_ENERGY_BURNED:
      'HKQuantityTypeIdentifierBasalEnergyBurned',
};

/// The app's Health access request against test/fixtures/health_access.json,
/// which the Apple Watch and Health Connect requests are also tested against.
void main() {
  final fixture = jsonDecode(
    File('test/fixtures/health_access.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final healthKit = fixture['healthKit'] as Map<String, dynamic>;
  final healthConnect = fixture['healthConnect'] as Map<String, dynamic>;

  List<String> identifiers(Iterable<HealthDataType> types) => [
    for (final type in types) _healthKitIdentifiers[type]!,
  ];

  Set<String> strings(Object? list) =>
      (list! as List<Object?>).cast<String>().toSet();

  Map<String, Object?> byKindName(Map<HealthDataKind, Object?> map) => {
    for (final entry in map.entries) entry.key.name: entry.value,
  };

  group('HealthKit', () {
    test('reads and shares exactly the shared sets', () {
      expect(
        identifiers(healthKitReadTypes).toSet(),
        strings(healthKit['read']),
      );
      expect(
        identifiers(healthKitShareTypes).toSet(),
        strings(healthKit['share']),
      );
    });

    test('maps each shown kind to the shared types', () {
      final kinds = healthKit['kinds'] as Map<String, dynamic>;
      expect(
        {
          for (final entry in healthKitKindTypes.entries)
            entry.key.name: identifiers(entry.value).toSet(),
        },
        {for (final entry in kinds.entries) entry.key: strings(entry.value)},
      );
    });

    test('shows the status of every type the app saves', () {
      expect(
        healthKitKindTypes.values.expand((types) => types).toSet(),
        healthKitShareTypes.toSet(),
      );
    });

    test('asks for every type once, reading and sharing together', () {
      final request = healthKitAccessRequest();
      final read = strings(healthKit['read']);
      final share = strings(healthKit['share']);

      expect(request.types.toSet().length, request.types.length);
      expect(identifiers(request.types).toSet(), {...read, ...share});
      for (final (index, type) in request.types.indexed) {
        final id = _healthKitIdentifiers[type]!;
        expect(
          request.permissions[index],
          read.contains(id) && share.contains(id)
              ? HealthDataAccess.READ_WRITE
              : read.contains(id)
              ? HealthDataAccess.READ
              : HealthDataAccess.WRITE,
          reason: id,
        );
      }
    });
  });

  group('Health Connect', () {
    test('asks for the shared read and write permissions', () {
      expect(byKindName(healthConnectReadPermissions), healthConnect['read']);
      expect(byKindName(healthConnectWritePermissions), healthConnect['write']);
    });
  });
}
