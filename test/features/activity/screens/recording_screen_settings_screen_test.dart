import 'package:endurain/features/activity/controllers/recording_screen_settings_controller.dart';
import 'package:endurain/features/activity/models/recording_screen_view.dart';
import 'package:endurain/features/activity/repositories/recording_screen_settings_repository.dart';
import 'package:endurain/features/activity/screens/recording_screen_settings_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  final l10n = AppLocalizationsEn();

  testWidgets('shows the saved view and saves a change', (tester) async {
    final repository = RecordingScreenSettingsRepository(
      preferences: FakePreferencesStore(),
    );
    await repository.setView(RecordingScreenView.map);
    await tester.pumpWidget(
      TestMaterialApp(
        child: RecordingScreenSettingsScreen(
          createController: () =>
              RecordingScreenSettingsController(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    AdaptiveSelectableListTile tile(String title) =>
        tester.widget<AdaptiveSelectableListTile>(
          find.widgetWithText(AdaptiveSelectableListTile, title),
        );
    expect(tile(l10n.recordingViewMap).selected, isTrue);
    expect(tile(l10n.recordingViewStats).selected, isFalse);
    expect(find.text(l10n.recordingScreenSettingsDescription), findsOneWidget);

    await tester.tap(find.text(l10n.recordingViewStats));
    await tester.pumpAndSettle();

    expect(tile(l10n.recordingViewStats).selected, isTrue);
    expect(await repository.getView(), RecordingScreenView.stats);
  });
}
