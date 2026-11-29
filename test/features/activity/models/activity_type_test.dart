import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ActivityType', () {
    test('maps supported API values', () {
      expect(ActivityType.fromApiValue('run'), ActivityType.run);
      expect(ActivityType.fromApiValue('ride'), ActivityType.ride);
      expect(ActivityType.fromApiValue('walk'), ActivityType.walk);
      expect(ActivityType.fromApiValue('hike'), ActivityType.hike);
      expect(ActivityType.fromApiValue('other'), ActivityType.other);
    });

    test('maps unknown and missing API values to other', () {
      expect(ActivityType.fromApiValue('swim'), ActivityType.other);
      expect(ActivityType.fromApiValue(null), ActivityType.other);
    });

    /// test/fixtures/activity_type_vectors.json, which the Wear OS
    /// (ActivityTypeVectorsTest.kt) and Apple Watch (WatchHealthKitTests.swift)
    /// tests also read, so the phone and the watches agree on every value.
    test('reads every wire value as the watches and health platforms do', () {
      final json = jsonDecode(
        File('test/fixtures/activity_type_vectors.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      for (final vector
          in (json['types'] as List).cast<Map<String, dynamic>>()) {
        final apiValue = vector['apiValue'] as String?;
        final type = ActivityType.fromApiValue(apiValue);

        expect(type.name, vector['dart'], reason: '$apiValue');
        if (vector['watch'] != null) {
          expect(type.apiValue, apiValue, reason: '$apiValue');
        }
      }
    });
  });
}
