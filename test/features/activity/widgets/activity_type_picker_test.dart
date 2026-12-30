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
    List<ActivityType> favorites = const [
      ActivityType.run,
      ActivityType.ride,
      ActivityType.walk,
      ActivityType.hike,
    ],
  }) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ActivityTypePicker(
            selectedType: ActivityType.run,
            readFavoriteTypes: () => favorites,
            onChanged: onChanged,
            enabled: enabled,
          ),
        ),
      ),
    );
  }

  testWidgets('lists the favorites first and picks one', (tester) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    ActivityType? picked;
    await pump(
      tester,
      onChanged: (type) => picked = type,
      favorites: const [
        ActivityType.trailRun,
        ActivityType.mtbRide,
        ActivityType.kayaking,
        ActivityType.alpineSki,
      ],
    );

    await tester.tap(find.text(l10n.activityTypeRun));
    await tester.pumpAndSettle();

    expect(find.text(l10n.activityTypeTrailRun), findsOneWidget);
    expect(find.text(l10n.activityTypeMtbRide), findsOneWidget);
    expect(find.text(l10n.activityTypeKayaking), findsOneWidget);
    expect(find.text(l10n.activityTypeAlpineSki), findsOneWidget);
    expect(find.text(l10n.activityTypeMore), findsOneWidget);
    // Only the favorites: the grouped list waits behind More activities.
    expect(find.text(l10n.activityTypeGroupCycling), findsNothing);

    await tester.tap(find.text(l10n.activityTypeKayaking));
    await tester.pumpAndSettle();

    expect(picked, ActivityType.kayaking);
  });

  testWidgets('reads the favorites each time it opens', (tester) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    var favorites = const [
      ActivityType.run,
      ActivityType.ride,
      ActivityType.walk,
      ActivityType.hike,
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ActivityTypePicker(
            selectedType: ActivityType.run,
            readFavoriteTypes: () => favorites,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    favorites = const [
      ActivityType.run,
      ActivityType.ride,
      ActivityType.walk,
      ActivityType.snowboard,
    ];

    await tester.tap(find.text(l10n.activityTypeRun));
    await tester.pumpAndSettle();

    expect(find.text(l10n.activityTypeSnowboard), findsOneWidget);
    expect(find.text(l10n.activityTypeHike), findsNothing);
  });

  testWidgets('opens every type grouped by sport from More activities', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    ActivityType? picked;
    await pump(tester, onChanged: (type) => picked = type);

    await tester.tap(find.text(l10n.activityTypeRun));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.activityTypeMore));
    await tester.pumpAndSettle();

    expect(find.text(l10n.activityTypeGroupRunning), findsOneWidget);
    expect(find.text(l10n.activityTypeGroupCycling), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(l10n.activityTypeSailing),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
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

    expect(find.text(l10n.activityTypeMore), findsNothing);
  });

  testWidgets('lists the favorites in an action sheet on Apple platforms', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = true;
    ActivityType? picked;
    await pump(tester, onChanged: (type) => picked = type);

    await tester.tap(find.text(l10n.activityTypeRun));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.activityTypeMore));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.activityTypeTrackRun));
    await tester.pumpAndSettle();

    expect(picked, ActivityType.trackRun);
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

  testWidgets('keeps the selection when the grouped sheet is dismissed', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    ActivityType? picked;
    await pump(tester, onChanged: (type) => picked = type);

    await tester.tap(find.text(l10n.activityTypeRun));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.activityTypeMore));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();

    expect(find.text(l10n.activityTypeGroupCycling), findsNothing);
    expect(picked, isNull);
  });
}
