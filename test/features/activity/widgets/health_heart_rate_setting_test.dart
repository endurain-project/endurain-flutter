import 'package:endurain/features/activity/controllers/health_heart_rate_settings_controller.dart';
import 'package:endurain/features/activity/services/health_heart_rate_policy.dart';
import 'package:endurain/features/activity/widgets/health_heart_rate_setting.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/health_heart_rate_factory.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  final l10n = AppLocalizationsEn();

  Future<void> pumpSetting(WidgetTester tester, HealthHeartRatePolicy policy) =>
      tester.pumpWidget(
        TestScaffoldApp(
          child: HealthHeartRateSetting(
            createController: () =>
                HealthHeartRateSettingsController(policy: policy),
          ),
        ),
      );

  testWidgets('changes the stored choice', (tester) async {
    final policy = createTestHealthHeartRate(canReadLive: () async => true);
    await pumpSetting(tester, policy);
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.activityHealthHeartRateToggleDescription),
      findsOneWidget,
    );

    await tester.tap(find.text(l10n.activityHealthHeartRateToggleLabel));
    await tester.pumpAndSettle();
    expect(await policy.isEnabled(), isTrue);

    await tester.tap(find.text(l10n.activityHealthHeartRateToggleLabel));
    await tester.pumpAndSettle();
    expect(await policy.isEnabled(), isFalse);
  });

  testWidgets('says when the choice could not be saved', (tester) async {
    final preferences = FakePreferencesStore()..failWrites = true;
    await pumpSetting(
      tester,
      createTestHealthHeartRate(
        preferences: preferences,
        canReadLive: () async => true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.activityHealthHeartRateToggleLabel));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorSettingSaveFailed), findsOneWidget);
  });

  testWidgets('shows nothing where recordings cannot use it', (tester) async {
    await pumpSetting(tester, createTestHealthHeartRate());
    await tester.pumpAndSettle();

    expect(find.text(l10n.activityHealthHeartRateToggleLabel), findsNothing);
  });
}
