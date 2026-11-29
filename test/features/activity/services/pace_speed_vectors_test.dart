import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/services/activity_stats_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs test/fixtures/pace_speed_vectors.json, which the Wear OS
/// (WorkoutFormatTest.kt) and Apple Watch (WorkoutFormatTests.swift) tests
/// also read, so the three pace and speed formatters cannot drift.
void main() {
  final json = jsonDecode(
    File('test/fixtures/pace_speed_vectors.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  // Labels that add no unit, so the bare value the vectors pin is compared.
  String bare(String value) => value;
  const placeholder = '-';
  ActivityStatsFormatter formatter({required bool imperial}) {
    return ActivityStatsFormatter(
      labels: UnitLabels(
        meter: bare,
        kilometer: bare,
        foot: bare,
        mile: bare,
        kilometersPerHour: bare,
        milesPerHour: bare,
        minutesPerKilometer: bare,
        minutesPerMile: bare,
        bpm: bare,
        watt: bare,
        rpm: bare,
      ),
      system: imperial ? MeasurementSystem.imperial : MeasurementSystem.metric,
    );
  }

  group('pace', () {
    for (final vector in (json['pace'] as List).cast<Map<String, dynamic>>()) {
      test(vector['name'] as String, () {
        final speed = (vector['metersPerSecond'] as num?)?.toDouble();
        final expected = vector['expected'] as String?;
        expect(
          formatter(imperial: vector['imperial'] as bool).formatPace(speed),
          expected ?? placeholder,
        );
      });
    }
  });

  group('speed', () {
    for (final vector in (json['speed'] as List).cast<Map<String, dynamic>>()) {
      test(vector['name'] as String, () {
        final speed = (vector['metersPerSecond'] as num).toDouble();
        expect(
          formatter(imperial: vector['imperial'] as bool).formatSpeed(speed),
          vector['expected'],
        );
      });
    }
  });

  test('no pace below the shared threshold', () {
    expect(
      ActivityStatsFormatter.minPaceMetersPerSecond,
      json['minPaceMetersPerSecond'],
    );
  });

  test('activities that show pace', () {
    final showsPace = (json['showsPace'] as Map<String, dynamic>).map(
      (type, value) => MapEntry(ActivityType.fromApiValue(type), value as bool),
    );
    for (final type in showsPace.keys) {
      expect(
        ActivityStatsFormatter.showsPace(type),
        showsPace[type],
        reason: type.apiValue,
      );
    }
  });
}
