import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs the 'intervalCases' of test/fixtures/watch_split_vectors.json: the
/// split a watch reads from the `splitIntervals` settings the phone sends
/// must be the one the phone's own [SplitInterval] rules give.
void main() {
  final fixture = jsonDecode(
    File('test/fixtures/watch_split_vectors.json').readAsStringSync(),
  ) as Map<String, Object?>;

  for (final raw in fixture['intervalCases']! as List<Object?>) {
    final vector = raw! as Map<String, Object?>;
    test(vector['name']! as String, () {
      final type = ActivityType.fromApiValue(vector['activityType'] as String?);
      final measurementSystem = vector['measurementSystem'] == 'imperial'
          ? MeasurementSystem.imperial
          : MeasurementSystem.metric;
      final expect_ = vector['expect']! as Map<String, Object?>;

      final interval = _watchInterval(
        vector['payload'] as String?,
        type,
        measurementSystem,
      );

      expect(interval.unit.apiValue, expect_['unit']);
      expect(interval.distanceMeters, expect_['distanceMeters']);
      expect(interval.timeSeconds, expect_['timeSeconds']);
    });
  }
}

/// The phone's reading of [payload], which the watches mirror.
SplitInterval _watchInterval(
  String? payload,
  ActivityType type,
  MeasurementSystem measurementSystem,
) {
  final defaults = SplitInterval.defaultsFor(
    type,
    measurementSystem: measurementSystem,
  );
  if (payload == null) {
    return defaults;
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(payload);
  } on FormatException {
    return defaults;
  }
  if (decoded is! Map || !decoded.containsKey(type.apiValue)) {
    return defaults;
  }
  return SplitInterval.fromJson(decoded[type.apiValue]);
}
