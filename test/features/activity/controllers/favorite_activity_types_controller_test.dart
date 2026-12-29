import 'package:endurain/features/activity/controllers/favorite_activity_types_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/repositories/favorite_activity_types_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/setting_save_failure.dart';

void main() {
  late FakePreferencesStore preferences;
  late FavoriteActivityTypesRepository repository;

  setUp(() {
    preferences = FakePreferencesStore();
    repository = FavoriteActivityTypesRepository(preferences: preferences);
  });

  group('FavoriteActivityTypesController', () {
    test('starts with the defaults', () {
      final controller = FavoriteActivityTypesController(
        repository: repository,
      );
      addTearDown(controller.dispose);

      expect(controller.favorites.types, FavoriteActivityTypes.defaults.types);
    });

    test('load reads the saved favorites and notifies', () async {
      await repository.setFavorites(
        FavoriteActivityTypes.defaults.withTypeAt(0, ActivityType.sailing),
      );
      final controller = FavoriteActivityTypesController(
        repository: repository,
      );
      addTearDown(controller.dispose);
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.load();

      expect(controller.favorites.types.first, ActivityType.sailing);
      expect(notifications, 1);
    });

    test('setTypeAt updates, notifies and saves', () async {
      final controller = FavoriteActivityTypesController(
        repository: repository,
      );
      addTearDown(controller.dispose);
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.setTypeAt(3, ActivityType.alpineSki);

      expect(controller.favorites.types[3], ActivityType.alpineSki);
      expect(notifications, 1);
      expect(
        (await repository.getFavorites()).types[3],
        ActivityType.alpineSki,
      );
    });

    test('setTypeAt goes back and throws when it cannot be saved', () async {
      final controller = FavoriteActivityTypesController(
        repository: repository,
      );
      addTearDown(controller.dispose);
      preferences.failWrites = true;
      final shown = <ActivityType>[];
      controller.addListener(() => shown.add(controller.favorites.types[3]));

      await expectLater(
        controller.setTypeAt(3, ActivityType.alpineSki),
        throwsSettingSaveFailed,
      );

      // The watches follow each notification, so they get the old one back.
      expect(shown, [ActivityType.alpineSki, ActivityType.hike]);
    });

    test('setTypeAt with the type already there changes nothing', () async {
      final controller = FavoriteActivityTypesController(
        repository: repository,
      );
      addTearDown(controller.dispose);
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.setTypeAt(0, ActivityType.run);

      expect(notifications, 0);
      expect(controller.favorites.types, FavoriteActivityTypes.defaults.types);
    });
  });
}
