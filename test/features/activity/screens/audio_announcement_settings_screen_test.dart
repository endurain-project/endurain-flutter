import 'dart:async';

import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/controllers/audio_announcement_settings_controller.dart';
import 'package:endurain/features/activity/controllers/split_settings_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/repositories/audio_announcement_settings_repository.dart';
import 'package:endurain/features/activity/repositories/split_settings_repository.dart';
import 'package:endurain/features/activity/screens/audio_announcement_settings_screen.dart';
import 'package:endurain/features/activity/services/audio_announcement_preview_adapter.dart';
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
  late AudioAnnouncementSettingsController controller;
  late SplitSettingsController splitController;
  late MeasurementSystemController measurementController;
  late _RecordingPreviewAdapter previewAdapter;

  setUp(() {
    PlatformUtils.debugIsApplePlatformOverride = false;
    previewAdapter = _RecordingPreviewAdapter();
    preferences = FakePreferencesStore();
    controller = AudioAnnouncementSettingsController(
      repository: AudioAnnouncementSettingsRepository(preferences: preferences),
      previewAdapter: previewAdapter,
    );
    splitController = SplitSettingsController(
      repository: SplitSettingsRepository(preferences: FakePreferencesStore()),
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
    splitController.dispose();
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
          child: AudioAnnouncementSettingsScreen(
            controller: controller,
            splitSettings: splitController,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the master switch off and ducking on by default', (
    tester,
  ) async {
    await pumpScreen(tester);

    final masterSwitch = tester.widget<AdaptiveSwitchListTile>(
      find.widgetWithText(
        AdaptiveSwitchListTile,
        l10n.audioAnnouncementsMasterSwitch,
      ),
    );
    final duckSwitch = tester.widget<AdaptiveSwitchListTile>(
      find.widgetWithText(
        AdaptiveSwitchListTile,
        l10n.audioAnnouncementsDuckSwitch,
      ),
    );

    expect(masterSwitch.value, isFalse);
    expect(duckSwitch.value, isTrue);
  });

  testWidgets('shows one card per activity type', (tester) async {
    await pumpScreen(tester);

    for (final type in ActivityType.values) {
      final label = find.text(type.localizedLabel(l10n));
      await tester.scrollUntilVisible(label, 200);
      expect(label, findsOneWidget);
    }
  });

  testWidgets('says when a choice could not be saved', (tester) async {
    await controller.setMasterEnabled(true);
    await pumpScreen(tester);
    preferences.failWrites = true;

    for (final switchTile in [
      find.widgetWithText(
        AdaptiveSwitchListTile,
        l10n.audioAnnouncementsMasterSwitch,
      ),
      find.widgetWithText(
        AdaptiveSwitchListTile,
        l10n.audioAnnouncementsDuckSwitch,
      ),
      // The switch of the first activity's card.
      find.byType(Switch).at(2),
    ]) {
      await tester.tap(switchTile);
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorSettingSaveFailed), findsOneWidget);
      await tester.tap(find.text(l10n.ok));
      await tester.pumpAndSettle();
    }

    expect(controller.settings.masterEnabled, isTrue);
    expect(controller.settings.duckOtherAudio, isTrue);
    expect(controller.settings.enabledFor(ActivityType.values.first), isTrue);
  });

  testWidgets('toggling the master switch updates the controller', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(
      find.widgetWithText(
        AdaptiveSwitchListTile,
        l10n.audioAnnouncementsMasterSwitch,
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.settings.masterEnabled, isTrue);
  });

  testWidgets('other is disabled by default and can be enabled', (
    tester,
  ) async {
    await controller.setMasterEnabled(true);
    await pumpScreen(tester);

    final otherLabel = ActivityType.other.localizedLabel(l10n);
    final otherSwitchFinder = find.widgetWithText(
      AdaptiveSwitchListTile,
      otherLabel,
    );
    await tester.scrollUntilVisible(otherSwitchFinder, 200);
    await tester.ensureVisible(otherSwitchFinder);
    await tester.pumpAndSettle();
    expect(
      tester.widget<AdaptiveSwitchListTile>(otherSwitchFinder).value,
      isFalse,
    );

    await tester.tap(otherSwitchFinder);
    await tester.pumpAndSettle();

    expect(controller.settings.enabledFor(ActivityType.other), isTrue);
  });

  testWidgets('says announcements are spoken at each split', (tester) async {
    await pumpScreen(tester);

    expect(
      find.textContaining(l10n.audioAnnouncementsSplitNote),
      findsOneWidget,
    );
  });

  testWidgets('states that changes apply to the next recording', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(
      find.textContaining(l10n.audioAnnouncementsAppliesNextRecording),
      findsOneWidget,
    );
  });

  testWidgets(
    'the preview speaks the split length configured for that activity',
    (tester) async {
      await controller.setMasterEnabled(true);
      await pumpScreen(tester);

      await tester.tap(find.text(l10n.audioAnnouncementsPreview).first);
      await tester.pumpAndSettle();

      expect(previewAdapter.configs, hasLength(1));
      final config = previewAdapter.configs.single;
      expect(config.distanceIntervalMeters, 1000);
      expect(config.metricLabel, l10n.activityStatPace);
    },
  );

  testWidgets('the preview follows a changed split length', (tester) async {
    await splitController.setInterval(
      ActivityType.run,
      const SplitInterval(distanceMeters: 2000),
    );
    await controller.setMasterEnabled(true);
    await pumpScreen(tester);

    await tester.tap(find.text(l10n.audioAnnouncementsPreview).first);
    await tester.pumpAndSettle();

    expect(previewAdapter.configs.single.distanceIntervalMeters, 2000);
  });

  testWidgets('a rejected preview surfaces a message instead of failing', (
    tester,
  ) async {
    previewAdapter.shouldThrow = true;
    await controller.setMasterEnabled(true);
    await pumpScreen(tester);

    await tester.tap(find.text(l10n.audioAnnouncementsPreview).first);
    await tester.pumpAndSettle();

    expect(
      find.text(l10n.audioAnnouncementsPreviewUnavailable),
      findsOneWidget,
    );
  });

  testWidgets('a rejected preview surfaces a message on Apple platforms', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = true;
    previewAdapter.shouldThrow = true;
    await controller.setMasterEnabled(true);
    await pumpScreen(tester);

    await tester.tap(find.text(l10n.audioAnnouncementsPreview).first);
    await tester.pumpAndSettle();

    expect(
      find.text(l10n.audioAnnouncementsPreviewUnavailable),
      findsOneWidget,
    );
  });

  testWidgets('a rejected preview ignores feedback after unmounting', (
    tester,
  ) async {
    previewAdapter.pendingPreview = Completer<void>();
    await controller.setMasterEnabled(true);
    await pumpScreen(tester);

    await tester.tap(find.text(l10n.audioAnnouncementsPreview).first);
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());

    previewAdapter.pendingPreview!.completeError(
      StateError('no speech engine'),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}

class _RecordingPreviewAdapter implements AudioAnnouncementPreviewAdapter {
  final List<AudioAnnouncementConfig> configs = [];
  bool shouldThrow = false;
  Completer<void>? pendingPreview;

  @override
  Future<void> speakPreview(AudioAnnouncementConfig config) async {
    if (shouldThrow) {
      throw StateError('no speech engine');
    }
    configs.add(config);
    await pendingPreview?.future;
  }
}
