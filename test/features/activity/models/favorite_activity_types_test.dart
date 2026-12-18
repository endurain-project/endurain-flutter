import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FavoriteActivityTypes', () {
    /// test/fixtures/favorite_activity_type_vectors.json, which the Wear OS
    /// (FavoriteActivityTypesTest.kt) and Apple Watch
    /// (FavoriteActivityTypesTests.swift) tests also read, so the watches
    /// list the favorites the phone does.
    test('reads every payload as the watches do', () {
      final json = jsonDecode(
        File('test/fixtures/favorite_activity_type_vectors.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>;

      expect(
        FavoriteActivityTypes.defaults.types.map((type) => type.apiValue),
        json['defaults'],
      );
      for (final vector
          in (json['cases'] as List).cast<Map<String, dynamic>>()) {
        expect(
          FavoriteActivityTypes.fromJsonString(vector['payload'] as String?)
              .types
              .map((type) => type.apiValue),
          vector['expect'],
          reason: vector['name'] as String,
        );
      }
    });

    test('round-trips through its JSON form', () {
      final favorites = FavoriteActivityTypes.defaults
          .withTypeAt(0, ActivityType.sailing)
          .withTypeAt(3, ActivityType.alpineSki);

      expect(
        FavoriteActivityTypes.fromJsonString(favorites.toJsonString()).types,
        favorites.types,
      );
    });

    test('puts a new type in the chosen place', () {
      final favorites = FavoriteActivityTypes.defaults.withTypeAt(
        1,
        ActivityType.mtbRide,
      );

      expect(favorites.types, [
        ActivityType.run,
        ActivityType.mtbRide,
        ActivityType.walk,
        ActivityType.hike,
      ]);
    });

    test('swaps a type that is already a favorite', () {
      final favorites = FavoriteActivityTypes.defaults.withTypeAt(
        0,
        ActivityType.hike,
      );

      expect(favorites.types, [
        ActivityType.hike,
        ActivityType.ride,
        ActivityType.walk,
        ActivityType.run,
      ]);
    });
  });
}
