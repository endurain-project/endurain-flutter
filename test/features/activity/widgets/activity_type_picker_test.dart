import 'package:endurain/core/localization/app_locales.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/widgets/activity_type_picker.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final l10n = AppLocalizationsEn();

  setUp(PlatformUtils.debugResetOverrides);
  tearDown(PlatformUtils.debugResetOverrides);

  Future<void> pump(
    WidgetTester tester, {
    required ValueChanged<ActivityType>? onChanged,
    bool enabled = true,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ActivityTypePicker(
            selectedType: ActivityType.run,
            onChanged: onChanged,
            enabled: enabled,
          ),
        ),
      ),
    );
  }

  testWidgets('opens the types grouped by sport and picks sailing', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    ActivityType? picked;
    await pump(tester, onChanged: (type) => picked = type);

    await tester.tap(find.text(l10n.activityTypeRun));
    await tester.pumpAndSettle();

    expect(find.text(l10n.activityTypeGroupRunning), findsOneWidget);
    expect(find.text(l10n.activityTypeGroupCycling), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(l10n.activityTypeSailing),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(l10n.activityTypeSailing));
    await tester.pumpAndSettle();

    expect(picked, ActivityType.sailing);
  });

  testWidgets('exposes the field as a button to assistive technology', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    final handle = tester.ensureSemantics();
    await pump(tester, onChanged: (_) {});

    expect(
      tester.getSemantics(find.byType(ActivityTypePicker)),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: true),
    );
    handle.dispose();
  });

  testWidgets('does not open when disabled', (tester) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    await pump(tester, onChanged: (_) {}, enabled: false);

    await tester.tap(find.text(l10n.activityTypeRun));
    await tester.pumpAndSettle();

    expect(find.text(l10n.activityTypeGroupCycling), findsNothing);
  });

  testWidgets('keeps the selection when the sheet is dismissed', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    ActivityType? picked;
    await pump(tester, onChanged: (type) => picked = type);

    await tester.tap(find.text(l10n.activityTypeRun));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();

    expect(picked, isNull);
  });
}
