import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/activity/services/geo_distance.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs test/fixtures/geodesic_distance_vectors.json, which the Kotlin and
/// Swift announcers' distance must also match.
void main() {
  final fixture = jsonDecode(
    File('test/fixtures/geodesic_distance_vectors.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final tolerance = (fixture['toleranceMeters']! as num).toDouble();

  for (final raw in fixture['cases']! as List<Object?>) {
    final vector = raw! as Map<String, Object?>;
    test(vector['name']! as String, () {
      final from = vector['from']! as Map<String, Object?>;
      final to = vector['to']! as Map<String, Object?>;

      final meters = geoDistanceMeters(
        (from['latitude']! as num).toDouble(),
        (from['longitude']! as num).toDouble(),
        (to['latitude']! as num).toDouble(),
        (to['longitude']! as num).toDouble(),
      );

      expect(meters, closeTo((vector['meters']! as num).toDouble(), tolerance));
    });
  }
}
