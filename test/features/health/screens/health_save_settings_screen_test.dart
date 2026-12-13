import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/health/controllers/health_save_settings_controller.dart';
import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/repositories/sqflite_health_save_store.dart';
import 'package:endurain/features/health/screens/health_save_settings_screen.dart';
import 'package:endurain/features/health/services/health_save_queue.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/fake_health_workout_save_adapter.dart';
import '../../../helpers/fake_preferences_store.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  final l10n = AppLocalizationsEn();
  late SqfliteHealthSaveStore store;
  late HealthSaveSettingsRepository settings;
  late FakeHealthWorkoutSaveAdapter adapter;
  late HealthSaveSettingsController controller;

  setUp(() {
    store = SqfliteHealthSaveStore(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: inMemoryDatabasePath,
    );
    settings = HealthSaveSettingsRepository(
      preferences: FakePreferencesStore(),
    );
    adapter = FakeHealthWorkoutSaveAdapter();
    controller = HealthSaveSettingsController(
      settings: settings,
      adapter: adapter,
      queue: HealthSaveQueue(
        store: store,
        settings: settings,
        adapter: adapter,
        localActivities: LocalActivityRepository(),
      ),
    );
  });

  tearDown(() async {
    controller.dispose();
    PlatformUtils.debugResetOverrides();
    await store.close();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        locale: const Locale('en'),
        home: HealthSaveSettingsScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows missing access and asks for it', (tester) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    adapter.grantOnRequest = true;

    await pumpScreen(tester);

    expect(find.text(l10n.healthSaveToggleDescriptionAndroid), findsOneWidget);
    expect(find.text(l10n.healthSaveAccessMissing), findsOneWidget);
    expect(find.text(l10n.healthSaveAccessHintAndroid), findsOneWidget);

    await tester.tap(find.text(l10n.healthSaveAllowAccess));
    await tester.pumpAndSettle();

    expect(adapter.requests, 1);
    expect(find.text(l10n.healthSaveAccessMissing), findsNothing);
  });

  testWidgets('shows the Apple Health text on iOS', (tester) async {
    PlatformUtils.debugIsApplePlatformOverride = true;

    await pumpScreen(tester);

    expect(find.text(l10n.healthSaveToggleDescriptionIos), findsOneWidget);
    expect(find.text(l10n.healthSaveAccessHintIos), findsOneWidget);
  });

  testWidgets('hides missing access while saving is off', (tester) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    await settings.setEnabled(false);

    await pumpScreen(tester);

    expect(find.text(l10n.healthSaveAccessMissing), findsNothing);
  });
}
