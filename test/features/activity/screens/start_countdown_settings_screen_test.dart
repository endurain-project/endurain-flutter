import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoListTileChevron;
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/controllers/start_countdown_settings_controller.dart';
import 'package:endurain/features/activity/repositories/start_countdown_settings_repository.dart';
import 'package:endurain/features/activity/screens/start_countdown_settings_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_preferences_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();
  late FakePreferencesStore preferences;
  late StartCountdownSettingsRepository repository;
  late StartCountdownSettingsController controller;

  setUp(() {
    preferences = FakePreferencesStore();
    repository = StartCountdownSettingsRepository(preferences: preferences);
    controller = StartCountdownSettingsController(repository: repository);
  });

  tearDown(() {
    controller.dispose();
    PlatformUtils.debugResetOverrides();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        locale: const Locale('en'),
        home: StartCountdownSettingsScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('is off by default and hides the options', (tester) async {
    await pumpScreen(tester);

    expect(find.text(l10n.startCountdownToggleLabel), findsOneWidget);
    expect(find.text(l10n.startCountdownDurationOptionLabel(10)), findsNothing);
    expect(find.text(l10n.startCountdownVoiceLabel), findsNothing);
  });

  testWidgets('turning it on shows the options and saves a choice', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text(l10n.startCountdownToggleLabel));
    await tester.pumpAndSettle();

    expect(find.text(l10n.startCountdownVoiceLabel), findsOneWidget);
    for (final seconds in [3, 5, 10, 15, 30]) {
      expect(
        find.text(l10n.startCountdownDurationOptionLabel(seconds)),
        findsOneWidget,
      );
    }

    await tester.tap(find.text(l10n.startCountdownDurationOptionLabel(5)));
    await tester.pumpAndSettle();

    final config = await repository.getConfig();
    expect(config.enabled, isTrue);
    expect(config.seconds, 5);
  });

  testWidgets('says when a choice could not be saved', (tester) async {
    await repository.setEnabled(true);
    await pumpScreen(tester);
    preferences.failWrites = true;

    for (final label in [
      l10n.startCountdownToggleLabel,
      l10n.startCountdownDurationOptionLabel(30),
      l10n.startCountdownVoiceLabel,
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorSettingSaveFailed), findsOneWidget);
      await tester.tap(find.text(l10n.ok));
      await tester.pumpAndSettle();
    }

    expect(controller.enabled, isTrue);
    expect(controller.seconds, 10);
    expect(controller.voiceEnabled, isTrue);
  });

  testWidgets('says nothing when the screen is closed before a save fails', (
    tester,
  ) async {
    await pumpScreen(tester);
    preferences.failWrites = true;

    await tester.tap(find.text(l10n.startCountdownToggleLabel));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(l10n.errorSettingSaveFailed), findsNothing);
  });

  for (final isApple in [false, true]) {
    testWidgets('tells screen readers which option is chosen '
        '(${isApple ? 'iPhone' : 'Android'})', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      final handle = tester.ensureSemantics();
      await repository.setEnabled(true);
      await repository.setSeconds(30);
      await pumpScreen(tester);

      expect(
        tester.getSemantics(
          find.text(l10n.startCountdownDurationOptionLabel(30)),
        ),
        isSemantics(isSelected: true, hasSelectedState: true),
      );
      expect(
        tester.getSemantics(
          find.text(l10n.startCountdownDurationOptionLabel(5)),
        ),
        isSemantics(isSelected: false, hasSelectedState: true),
      );
      // A chevron would say the other options open a page.
      expect(find.byType(CupertinoListTileChevron), findsNothing);
      handle.dispose();
    });
  }
}
