import 'package:endurain/features/activity/controllers/recording_screen_settings_controller.dart';
import 'package:endurain/features/activity/models/recording_screen_view.dart';
import 'package:endurain/features/activity/repositories/recording_screen_settings_repository.dart';
import 'package:endurain/features/activity/screens/recording_screen_settings_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/widget_test_app.dart';

class _UnreadableRepository extends RecordingScreenSettingsRepository {
  _UnreadableRepository() : super(preferences: FakePreferencesStore());

  @override
  Future<RecordingScreenView> getView() async => throw StateError('unreadable');
}

void main() {
  final l10n = AppLocalizationsEn();

  AdaptiveSelectableListTile tile(WidgetTester tester, String title) =>
      tester.widget<AdaptiveSelectableListTile>(
        find.widgetWithText(AdaptiveSelectableListTile, title),
      );

  Future<void> pumpScreen(
    WidgetTester tester,
    RecordingScreenSettingsRepository repository,
  ) async {
    await tester.pumpWidget(
      TestMaterialApp(
        child: RecordingScreenSettingsScreen(
          createController: () =>
              RecordingScreenSettingsController(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the saved view and saves a change', (tester) async {
    final repository = RecordingScreenSettingsRepository(
      preferences: FakePreferencesStore(),
    );
    await repository.setView(RecordingScreenView.map);
    await pumpScreen(tester, repository);

    expect(tile(tester, l10n.recordingViewMap).selected, isTrue);
    expect(tile(tester, l10n.recordingViewStats).selected, isFalse);
    expect(find.text(l10n.recordingScreenSettingsDescription), findsOneWidget);

    await tester.tap(find.text(l10n.recordingViewStats));
    await tester.pumpAndSettle();

    expect(tile(tester, l10n.recordingViewStats).selected, isTrue);
    expect(await repository.getView(), RecordingScreenView.stats);
  });

  testWidgets('says when the view could not be saved', (tester) async {
    final preferences = FakePreferencesStore()..failWrites = true;
    await pumpScreen(
      tester,
      RecordingScreenSettingsRepository(preferences: preferences),
    );

    await tester.tap(find.text(l10n.recordingViewMap));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorSettingSaveFailed), findsOneWidget);
    expect(tile(tester, l10n.recordingViewStats).selected, isTrue);
  });

  testWidgets('shows the default view when the saved one cannot be read', (
    tester,
  ) async {
    await pumpScreen(tester, _UnreadableRepository());

    expect(tile(tester, l10n.recordingViewStats).selected, isTrue);
  });
}
