import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/controllers/split_settings_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/repositories/split_settings_repository.dart';
import 'package:endurain/features/activity/screens/split_settings_screen.dart';
import 'package:endurain/features/activity/widgets/activity_type_label.dart';
import 'package:endurain/features/settings/controllers/measurement_system_controller.dart';
import 'package:endurain/features/settings/repositories/measurement_settings_repository.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/measurement_system_scope.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_preferences_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();
  late FakePreferencesStore preferences;
  late SplitSettingsController controller;
  late MeasurementSystemController measurementController;

  setUp(() {
    PlatformUtils.debugIsApplePlatformOverride = false;
    preferences = FakePreferencesStore();
    controller = SplitSettingsController(
      repository: SplitSettingsRepository(preferences: preferences),
    );
    measurementController = MeasurementSystemController(
      repository: MeasurementSettingsRepository(
        preferences: FakePreferencesStore(),
      ),
    );
  });

  tearDown(() {
    PlatformUtils.debugResetOverrides();
    controller.dispose();
    measurementController.dispose();
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    MeasurementSystem measurementSystem = MeasurementSystem.metric,
  }) async {
    await measurementController.setPreference(measurementSystem);
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        locale: const Locale('en'),
        home: MeasurementSystemScope(
          source: measurementController,
          child: SplitSettingsScreen(controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows one card per activity type', (tester) async {
    await pumpScreen(tester);

    for (final type in ActivityType.values) {
      final label = find.text(type.localizedLabel(l10n));
      await tester.scrollUntilVisible(label, 200);
      expect(label, findsOneWidget);
    }
  });

  testWidgets('explains where splits show', (tester) async {
    await pumpScreen(tester);

    expect(find.text(l10n.splitSettingsDescription), findsOneWidget);
  });

  testWidgets('shows the default 1.0 km interval for running', (tester) async {
    await pumpScreen(tester);

    expect(
      find.text(l10n.audioAnnouncementsIntervalDistance('1.0', 'km')),
      findsWidgets,
    );
  });

  testWidgets('shows the default 5.0 km interval for cycling', (tester) async {
    await pumpScreen(tester);

    final rideLabel = find.text(ActivityType.ride.localizedLabel(l10n));
    await tester.scrollUntilVisible(rideLabel, 200);

    expect(
      find.text(l10n.audioAnnouncementsIntervalDistance('5.0', 'km')),
      findsOneWidget,
    );
  });

  testWidgets('uses one and five mile imperial defaults', (tester) async {
    await pumpScreen(tester, measurementSystem: MeasurementSystem.imperial);

    expect(
      find.text(l10n.audioAnnouncementsIntervalDistance('1.0', 'mi')),
      findsWidgets,
    );
    final rideLabel = find.text(ActivityType.ride.localizedLabel(l10n));
    await tester.scrollUntilVisible(rideLabel, 200);
    expect(
      find.text(l10n.audioAnnouncementsIntervalDistance('5.0', 'mi')),
      findsOneWidget,
    );
  });

  testWidgets('says when a split could not be saved', (tester) async {
    await pumpScreen(tester);
    preferences.failWrites = true;

    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorSettingSaveFailed), findsOneWidget);
    expect(
      controller.settings.intervalFor(ActivityType.run).distanceMeters,
      1000,
    );
  });

  testWidgets('increasing the interval steps by half a kilometre', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pumpAndSettle();

    expect(
      controller.settings.intervalFor(ActivityType.run).distanceMeters,
      1500,
    );
  });

  testWidgets('distance controls step between the minimum and half a unit', (
    tester,
  ) async {
    await controller.setInterval(
      ActivityType.run,
      const SplitInterval(distanceMeters: 100),
    );
    await pumpScreen(tester);

    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pumpAndSettle();
    expect(
      controller.settings.intervalFor(ActivityType.run).distanceMeters,
      500,
    );

    await tester.tap(find.byIcon(Icons.remove_circle_outline).first);
    await tester.pumpAndSettle();
    expect(
      controller.settings.intervalFor(ActivityType.run).distanceMeters,
      100,
    );
  });

  testWidgets('distance controls snap legacy metric values to the grid', (
    tester,
  ) async {
    await controller.setInterval(
      ActivityType.run,
      const SplitInterval(distanceMeters: 600),
    );
    await pumpScreen(tester);

    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pumpAndSettle();
    expect(
      controller.settings.intervalFor(ActivityType.run).distanceMeters,
      1000,
    );

    await controller.setInterval(
      ActivityType.run,
      const SplitInterval(distanceMeters: 600),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.remove_circle_outline).first);
    await tester.pumpAndSettle();
    expect(
      controller.settings.intervalFor(ActivityType.run).distanceMeters,
      500,
    );
  });

  testWidgets('distance controls snap legacy imperial values to the grid', (
    tester,
  ) async {
    await controller.setInterval(
      ActivityType.run,
      const SplitInterval(distanceMeters: 0.6 * UnitConversions.metersPerMile),
    );
    await pumpScreen(tester, measurementSystem: MeasurementSystem.imperial);

    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pumpAndSettle();
    expect(
      controller.settings.intervalFor(ActivityType.run).distanceMeters,
      UnitConversions.metersPerMile,
    );

    await controller.setInterval(
      ActivityType.run,
      const SplitInterval(distanceMeters: 0.6 * UnitConversions.metersPerMile),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.remove_circle_outline).first);
    await tester.pumpAndSettle();
    expect(
      controller.settings.intervalFor(ActivityType.run).distanceMeters,
      0.5 * UnitConversions.metersPerMile,
    );
  });

  testWidgets('distance controls snap after switching measurement systems', (
    tester,
  ) async {
    await controller.setInterval(
      ActivityType.run,
      const SplitInterval(distanceMeters: 1000),
    );
    await pumpScreen(tester, measurementSystem: MeasurementSystem.imperial);

    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pumpAndSettle();

    expect(
      controller.settings.intervalFor(ActivityType.run).distanceMeters,
      UnitConversions.metersPerMile,
    );
  });

  testWidgets('distance controls stop at the imperial half-unit maximum', (
    tester,
  ) async {
    await controller.setInterval(
      ActivityType.run,
      const SplitInterval(distanceMeters: 31 * UnitConversions.metersPerMile),
    );
    await pumpScreen(tester, measurementSystem: MeasurementSystem.imperial);

    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pumpAndSettle();

    expect(
      controller.settings.intervalFor(ActivityType.run).distanceMeters,
      31 * UnitConversions.metersPerMile,
    );
  });

  testWidgets('switching to time updates the subtitle', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text(l10n.audioAnnouncementsByTime).first);
    await tester.pumpAndSettle();

    expect(
      controller.settings.intervalFor(ActivityType.run).unit,
      SplitIntervalUnit.time,
    );
    expect(find.text(l10n.audioAnnouncementsIntervalTime('5')), findsOneWidget);
  });
}
