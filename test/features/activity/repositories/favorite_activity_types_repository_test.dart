import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/repositories/favorite_activity_types_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';

void main() {
  late FakePreferencesStore preferences;
  late FavoriteActivityTypesRepository repository;

  setUp(() {
    preferences = FakePreferencesStore();
    repository = FavoriteActivityTypesRepository(preferences: preferences);
  });

  group('FavoriteActivityTypesRepository', () {
    test('returns the defaults when nothing is stored', () async {
      final favorites = await repository.getFavorites();

      expect(favorites.types, FavoriteActivityTypes.defaults.types);
    });

    test('round-trips the chosen favorites', () async {
      final chosen = FavoriteActivityTypes.defaults.withTypeAt(
        2,
        ActivityType.kayaking,
      );
      await repository.setFavorites(chosen);

      final loaded = await FavoriteActivityTypesRepository(
        preferences: preferences,
      ).getFavorites();

      expect(loaded.types, chosen.types);
    });
  });
}
