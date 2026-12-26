import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoListTileChevron;
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/controllers/auto_pause_settings_controller.dart';
import 'package:endurain/features/activity/repositories/auto_pause_settings_repository.dart';
import 'package:endurain/features/activity/screens/auto_pause_settings_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_preferences_store.dart';

class _BlockingAutoPauseSettingsRepository extends AutoPauseSettingsRepository {
  _BlockingAutoPauseSettingsRepository()
    : super(preferences: FakePreferencesStore());

  final Completer<void> _loadGate = Completer<void>();

  void completeLoad() => _loadGate.complete();

  @override
  Future<bool> isEnabled() async {
    await _loadGate.future;
    return super.isEnabled();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();
  late FakePreferencesStore preferences;
  late AutoPauseSettingsRepository repository;
  late AutoPauseSettingsController controller;

  setUp(() {
    preferences = FakePreferencesStore();
    repository = AutoPauseSettingsRepository(preferences: preferences);
    controller = AutoPauseSettingsController(
      repository: repository,
      onSaved: () async {},
    );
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
        home: AutoPauseSettingsScreen(controller: controller),
      ),
    );
  }

  testWidgets('says when a choice could not be saved', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    preferences.failWrites = true;

    for (final label in [
      l10n.activityAutoPauseToggleLabel,
      l10n.activityAutoPauseDelayOptionLabel(30),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorSettingSaveFailed), findsOneWidget);
      await tester.tap(find.text(l10n.ok));
      await tester.pumpAndSettle();
    }

    expect(controller.enabled, isTrue);
    expect(
      controller.delaySeconds,
      AutoPauseSettingsRepository.defaultDelaySeconds,
    );
  });

  testWidgets('says the Wear OS app follows the setting without the delay', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text(l10n.activityAutoPauseWearOsNote), findsOneWidget);
    expect(find.text(l10n.activityAutoPauseAppleWatchNote), findsNothing);
  });

  testWidgets('says the Apple Watch app follows the setting', (tester) async {
    PlatformUtils.debugIsApplePlatformOverride = true;
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text(l10n.activityAutoPauseAppleWatchNote), findsOneWidget);
    expect(find.text(l10n.activityAutoPauseWearOsNote), findsNothing);
  });

  testWidgets('shows the toggle enabled by default with delay options', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text(l10n.activityAutoPauseToggleLabel), findsOneWidget);
    expect(
      find.text(l10n.activityAutoPauseDelayOptionLabel(5)),
      findsOneWidget,
    );
    expect(
      find.text(l10n.activityAutoPauseDelayOptionLabel(60)),
      findsOneWidget,
    );
  });

  testWidgets('disables controls until persisted settings load', (
    tester,
  ) async {
    controller.dispose();
    final blockingRepository = _BlockingAutoPauseSettingsRepository();
    repository = blockingRepository;
    controller = AutoPauseSettingsController(
      repository: repository,
      onSaved: () async {},
    );

    await pumpScreen(tester);
    await tester.pump();

    expect(
      tester
          .widget<AdaptiveSwitchListTile>(find.byType(AdaptiveSwitchListTile))
          .onChanged,
      isNull,
    );
    expect(find.text(l10n.activityAutoPauseDelayOptionLabel(5)), findsNothing);

    blockingRepository.completeLoad();
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<AdaptiveSwitchListTile>(find.byType(AdaptiveSwitchListTile))
          .onChanged,
      isNotNull,
    );
    expect(
      find.text(l10n.activityAutoPauseDelayOptionLabel(5)),
      findsOneWidget,
    );
  });

  testWidgets('hides the delay options when auto-pause is disabled', (
    tester,
  ) async {
    await repository.setEnabled(false);
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text(l10n.activityAutoPauseDelayOptionLabel(5)), findsNothing);
  });

  testWidgets('toggling the switch persists the preference', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.activityAutoPauseToggleLabel));
    await tester.pumpAndSettle();

    expect(controller.enabled, isFalse);
    expect(await repository.isEnabled(), isFalse);
    expect(find.text(l10n.activityAutoPauseDelayOptionLabel(5)), findsNothing);
  });

  testWidgets('selecting a delay preset persists it', (tester) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.activityAutoPauseDelayOptionLabel(30)));
    await tester.pumpAndSettle();

    expect(controller.delaySeconds, 30);
    expect(await repository.getDelaySeconds(), 30);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  for (final isApple in [false, true]) {
    testWidgets('tells screen readers which option is chosen '
        '(${isApple ? 'iPhone' : 'Android'})', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      final handle = tester.ensureSemantics();
      await repository.setDelaySeconds(30);
      await pumpScreen(tester);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(
          find.text(l10n.activityAutoPauseDelayOptionLabel(30)),
        ),
        isSemantics(isSelected: true, hasSelectedState: true),
      );
      expect(
        tester.getSemantics(
          find.text(l10n.activityAutoPauseDelayOptionLabel(5)),
        ),
        isSemantics(isSelected: false, hasSelectedState: true),
      );
      // A chevron would say the other options open a page.
      expect(find.byType(CupertinoListTileChevron), findsNothing);
      handle.dispose();
    });
  }
}
