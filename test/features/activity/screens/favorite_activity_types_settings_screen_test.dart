import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/controllers/favorite_activity_types_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/repositories/favorite_activity_types_repository.dart';
import 'package:endurain/features/activity/screens/favorite_activity_types_settings_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_preferences_store.dart';

void main() {
  final l10n = AppLocalizationsEn();
  late FakePreferencesStore preferences;
  late FavoriteActivityTypesRepository repository;
  late FavoriteActivityTypesController controller;

  setUp(() {
    PlatformUtils.debugIsApplePlatformOverride = false;
    preferences = FakePreferencesStore();
    repository = FavoriteActivityTypesRepository(preferences: preferences);
    controller = FavoriteActivityTypesController(repository: repository);
  });

  tearDown(() {
    PlatformUtils.debugResetOverrides();
    controller.dispose();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        locale: const Locale('en'),
        home: FavoriteActivityTypesSettingsScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the four favorites in order and explains them', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text(l10n.favoriteActivitiesSettingsDescription), findsOne);
    for (final (index, label) in [
      l10n.activityTypeRun,
      l10n.activityTypeRide,
      l10n.activityTypeWalk,
      l10n.activityTypeHike,
    ].indexed) {
      expect(
        find.widgetWithText(ListTile, l10n.favoriteActivitiesSlot(index + 1)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.widgetWithText(
            ListTile,
            l10n.favoriteActivitiesSlot(index + 1),
          ),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('changes a favorite from the grouped list and saves it', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text(l10n.favoriteActivitiesSlot(2)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.activityTypeGroupRunning), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(l10n.activityTypeRowing),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.activityTypeRowing));
    await tester.pumpAndSettle();

    expect(controller.favorites.types[1], ActivityType.rowing);
    expect(find.text(l10n.activityTypeRowing), findsOneWidget);
    expect((await repository.getFavorites()).types[1], ActivityType.rowing);
  });

  testWidgets('says when a favorite could not be saved', (tester) async {
    await pumpScreen(tester);
    preferences.failWrites = true;

    await tester.tap(find.text(l10n.favoriteActivitiesSlot(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.activityTypeTrailRun));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorSettingSaveFailed), findsOneWidget);
    expect(controller.favorites.types.first, ActivityType.run);
  });

  testWidgets('leaves the favorites when the list is dismissed', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text(l10n.favoriteActivitiesSlot(1)));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();

    expect(controller.favorites.types.first, ActivityType.run);
  });
}
