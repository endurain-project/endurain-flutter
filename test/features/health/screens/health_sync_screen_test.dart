import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/services/platform/health_connect_settings_service.dart';
import 'package:endurain/core/services/platform/url_launcher_service.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/controllers/local_activity_history_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/screens/activity_details_screen.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/features/health/controllers/health_sync_controller.dart';
import 'package:endurain/features/health/models/health_authorization_status.dart';
import 'package:endurain/features/health/models/health_history_limit.dart';
import 'package:endurain/features/health/models/health_import_range.dart';
import 'package:endurain/features/health/models/health_imported_workout.dart';
import 'package:endurain/features/health/models/health_route_point.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/models/health_sync_state.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/screens/health_sync_screen.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_share_service.dart';
import '../../../helpers/widget_test_app.dart';
import '../fakes/fake_health_access_service.dart';
import '../fakes/fake_health_auto_sync_service.dart';
import '../fakes/fake_health_sync_service.dart';

void main() {
  final start = DateTime.utc(2025, 6, 1, 9, 0);
  final end = DateTime.utc(2025, 6, 1, 10, 30);

  HealthWorkout makeWorkout(
    String id, {
    bool hasRoute = true,
    bool routeWithheld = false,
    bool routeMayArrive = false,
    DateTime? startedAt,
    DateTime? endedAt,
  }) => HealthWorkout(
    sourceId: id,
    routeWithheld: routeWithheld,
    routeMayArrive: routeMayArrive,
    type: ActivityType.run,
    startedAt: startedAt ?? start,
    endedAt: endedAt ?? end,
    distanceMeters: 5000,
    route: hasRoute
        ? [HealthRoutePoint(latitude: 38.0, longitude: -9.0, time: start)]
        : const [],
  );

  LocalActivityRecord makeActivity(
    String id, {
    LocalActivityUploadStatus uploadStatus = LocalActivityUploadStatus.pending,
    DateTime? startedAt,
    DateTime? endedAt,
  }) => LocalActivityRecord(
    id: id,
    activityType: ActivityType.run,
    startedAt: startedAt ?? start,
    endedAt: endedAt ?? end,
    elapsedDurationSeconds: end.difference(start).inSeconds,
    distanceMeters: 5000,
    pointCount: 1,
    activityFileName: '$id.gpx',
    uploadStatus: uploadStatus,
    createdAt: end,
    updatedAt: end,
  );

  HealthImportedWorkout makeImported(
    String id, {
    LocalActivityRecord? activity,
  }) => HealthImportedWorkout(
    sourceId: 'source-$id',
    localActivityId: id,
    importedAt: end,
    localActivity: activity,
  );

  late FakeHealthSyncService service;
  late FakeHealthAccessService access;
  late FakeHealthAutoSyncService autoSync;
  late HealthSyncController controller;

  HealthSyncController makeController() {
    autoSync = FakeHealthAutoSyncService();
    access = FakeHealthAccessService();
    return HealthSyncController(
      service: service,
      access: access,
      autoSync: autoSync,
      diagnostics: const NoopDiagnosticsRecorder(),
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    HealthConnectSettingsService? settingsService,
  }) async {
    // Tall enough to show the settings rows above the workout list.
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    controller = makeController();
    PlatformUtils.debugIsApplePlatformOverride = false;
    await tester.pumpWidget(
      TestMaterialApp(
        child: HealthSyncScreen(
          controller: controller,
          activityDetailsBuilder: _detailsFor,
          settingsService: settingsService ?? _FakeSettings(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpCupertinoScreen(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
    double textScaleFactor = 1,
  }) async {
    controller = makeController();
    PlatformUtils.debugIsApplePlatformOverride = true;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          platformBrightness: brightness,
          textScaler: TextScaler.linear(textScaleFactor),
        ),
        child: AdaptiveApp(
          title: 'Test',
          home: HealthSyncScreen(
            controller: controller,
            activityDetailsBuilder: _detailsFor,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(HealthSyncScreen)))!;

  group('HealthSyncScreen', () {
    tearDown(PlatformUtils.debugResetOverrides);

    testWidgets('shows unsupported message when SDK is unsupported', (
      tester,
    ) async {
      service = FakeHealthSyncService(sdkStatus: HealthSdkStatus.unsupported);
      await pumpScreen(tester);

      final l10n = l10nOf(tester);
      expect(find.text(l10n.healthSyncUnsupported), findsOneWidget);
      addTearDown(controller.dispose);
    });

    testWidgets('shows install prompt when provider install needed', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.needsProviderInstall,
      );
      await pumpScreen(tester);

      final l10n = l10nOf(tester);
      expect(find.text(l10n.healthSyncInstallProvider), findsOneWidget);
      expect(
        find.text(l10n.healthSyncInstallProviderDescription),
        findsOneWidget,
      );
      addTearDown(controller.dispose);
    });

    testWidgets('tapping install prompts the service to install the provider', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.needsProviderInstall,
      );
      await pumpScreen(tester);

      final l10n = l10nOf(tester);
      await tester.tap(find.text(l10n.healthSyncInstallProvider));
      await tester.pumpAndSettle();

      expect(access.installCount, 1);
      addTearDown(controller.dispose);
    });

    testWidgets('starts the import from its button', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.notDetermined,
      );
      await pumpScreen(tester);
      addTearDown(controller.dispose);

      final l10n = l10nOf(tester);
      await tester.tap(find.text(l10n.healthSyncAuthorize));
      await tester.pumpAndSettle();

      expect(service.startImportingCallCount, 1);
      expect(find.text(l10n.healthSyncAuthorize), findsNothing);
    });

    testWidgets('opens Health Connect when reading workouts is refused', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.denied,
      );
      final settings = _FakeSettings();
      await pumpScreen(tester, settingsService: settings);
      addTearDown(controller.dispose);

      final l10n = l10nOf(tester);
      expect(find.text(l10n.healthSyncAuthorize), findsNothing);
      await tester.tap(find.text(l10n.healthAccessOpenHealthConnect));
      await tester.pumpAndSettle();

      expect(settings.openCalls, 1);
    });

    testWidgets('shows empty state when granted with no workouts', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
      );
      await pumpScreen(tester);

      final l10n = l10nOf(tester);
      expect(find.text(l10n.healthSyncEmptyState), findsOneWidget);
      expect(find.text(l10n.healthSyncAutoSyncTitle), findsOneWidget);
      addTearDown(controller.dispose);
    });

    testWidgets('empty list on iOS points to Health access', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.healthSyncEmptyState), findsOneWidget);
      expect(find.text(l10n.healthSyncEmptyAccessHintIos), findsOneWidget);

      await tester.tap(find.text(l10n.healthSyncReviewAccess));
      await tester.pumpAndSettle();

      expect(find.text(l10n.healthAccessHowToChangeIos), findsOneWidget);
      addTearDown(controller.dispose);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('empty list text is readable in dark mode on iOS', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
      );
      await pumpCupertinoScreen(tester, brightness: Brightness.dark);
      final l10n = l10nOf(tester);
      final label = CupertinoColors.label.resolveFrom(
        tester.element(find.text(l10n.healthSyncEmptyState)),
      );

      for (final text in [
        l10n.healthSyncEmptyState,
        l10n.healthSyncEmptyAccessHintIos,
      ]) {
        final rendered = tester.widget<RichText>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        );
        expect(rendered.text.style?.color, label, reason: text);
      }
      addTearDown(controller.dispose);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('no Health access hint on iOS when workouts are listed', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1')],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.healthSyncEmptyAccessHintIos), findsNothing);
      addTearDown(controller.dispose);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('no iOS access hint on an empty list on Android', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.healthSyncEmptyState), findsOneWidget);
      expect(find.text(l10n.healthSyncEmptyAccessHintIos), findsNothing);
      addTearDown(controller.dispose);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('toggling a row updates the import-selected label', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1'), makeWorkout('w2')],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      // Workouts load automatically on mount — no manual "find" tap.
      expect(find.byType(AdaptiveCheckboxListTile), findsNWidgets(2));
      expect(find.text(l10n.healthSyncImportSelected(0)), findsOneWidget);

      await tester.tap(find.byType(AdaptiveCheckboxListTile).first);
      await tester.pumpAndSettle();

      expect(find.text(l10n.healthSyncImportSelected(1)), findsOneWidget);
      addTearDown(controller.dispose);
    });

    testWidgets('a workout without a route is selectable and says so', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1', hasRoute: false)],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(
        find.textContaining('· ${l10n.healthSyncNoRouteLabel}'),
        findsOneWidget,
      );
      expect(find.text(l10n.healthSyncBadgeNonImportable), findsNothing);
      expect(find.byType(Checkbox), findsOneWidget);
      final tile = tester.widget<AdaptiveCheckboxListTile>(
        find.byType(AdaptiveCheckboxListTile),
      );
      expect(tile.onChanged, isNotNull);

      await tester.tap(find.byType(AdaptiveCheckboxListTile));
      await tester.pumpAndSettle();
      expect(find.text(l10n.healthSyncImportSelected(1)), findsOneWidget);
      addTearDown(controller.dispose);
    });

    testWidgets('a workout with a route does not mention a missing route', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1')],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.textContaining(l10n.healthSyncNoRouteLabel), findsNothing);
      addTearDown(controller.dispose);
    });

    testWidgets('a workout whose route is withheld is not selectable', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1', hasRoute: false, routeWithheld: true)],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.healthSyncRouteWithheldLabel), findsOneWidget);
      expect(find.text(l10n.healthSyncBadgeNonImportable), findsOneWidget);
      expect(find.byType(Checkbox), findsNothing);
      final tile = tester.widget<AdaptiveCheckboxListTile>(
        find.byType(AdaptiveCheckboxListTile),
      );
      expect(tile.onChanged, isNull);
      addTearDown(controller.dispose);
    });

    testWidgets('workouts without a route show no explanatory banner and '
        'can be selected all at once', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [
          makeWorkout('w1', hasRoute: false),
          makeWorkout('w2', hasRoute: false),
        ],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.byIcon(Icons.info_outline), findsNothing);
      await tester.tap(find.text(l10n.healthSyncSelectAll));
      await tester.pumpAndSettle();
      expect(find.text(l10n.healthSyncImportSelected(2)), findsOneWidget);
      addTearDown(controller.dispose);
    });

    testWidgets('shows the Workout Routes hint on iOS for an outdoor workout '
        'without a route', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1', hasRoute: false, routeMayArrive: true)],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.healthSyncNoRouteHintIos), findsOneWidget);
      expect(find.text(l10n.healthSyncRouteConsentGuidance), findsNothing);
      addTearDown(controller.dispose);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('hides the Workout Routes hint on iOS without an outdoor '
        'workout lacking a route', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [
          makeWorkout('indoor', hasRoute: false),
          makeWorkout('outdoor', routeMayArrive: true),
        ],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.healthSyncNoRouteHintIos), findsNothing);
      addTearDown(controller.dispose);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('never shows the Workout Routes hint on Android', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1', hasRoute: false, routeMayArrive: true)],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.healthSyncNoRouteHintIos), findsNothing);
      addTearDown(controller.dispose);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('shows the Health Connect route guidance on Android when a '
        'route is withheld', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1', hasRoute: false, routeWithheld: true)],
        routeConsentDeniedCountValue: 1,
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.healthSyncRouteConsentGuidance), findsOneWidget);
      expect(find.text(l10n.healthSyncReviewAccess), findsNothing);
      addTearDown(controller.dispose);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('offers access to past data, then Health Connect itself once '
        'declined', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1')],
      )..historyLimitValue = HealthHistoryLimit.possible;
      final settings = _FakeSettings();
      await pumpScreen(tester, settingsService: settings);
      addTearDown(controller.dispose);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.healthSyncHistoryAccessGuidance), findsOneWidget);
      expect(find.text(l10n.healthAccessOpenHealthConnect), findsNothing);
      await tester.tap(find.text(l10n.healthAccessAllow));
      await tester.pumpAndSettle();

      expect(find.text(l10n.healthAccessAllow), findsNothing);
      await tester.tap(find.text(l10n.healthAccessOpenHealthConnect));
      await tester.pumpAndSettle();
      expect(settings.openCalls, 1);

      // Allowed there: the list is read again on return.
      access.historyAccess = true;
      service
        ..historyLimitValue = HealthHistoryLimit.none
        ..workouts = [makeWorkout('w1'), makeWorkout('w2')];
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text(l10n.healthSyncHistoryAccessGuidance), findsNothing);
      expect(controller.state.importableWorkouts, hasLength(2));
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('points to the Health app for history iOS limits', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1')],
      )..historyLimitValue = HealthHistoryLimit.reached;
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(
        find.text(l10n.healthSyncHistoryAccessGuidanceIos),
        findsOneWidget,
      );
      expect(find.text(l10n.healthSyncHistoryAccessGuidance), findsNothing);
      addTearDown(controller.dispose);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('does not show the history notice by default', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1')],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.healthSyncHistoryAccessGuidance), findsNothing);
      addTearDown(controller.dispose);
    });

    testWidgets('unavailable workouts have no selection control', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [
          makeWorkout('w1'),
          makeWorkout('w2', hasRoute: false, routeWithheld: true),
        ],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);
      expect(find.byType(Checkbox), findsOneWidget);
      expect(find.text(l10n.healthSyncRouteWithheldLabel), findsOneWidget);
      expect(find.text(l10n.healthSyncBadgeNonImportable), findsOneWidget);
      addTearDown(controller.dispose);
    });

    testWidgets('uses accurate running and cycling workout icons', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [
          makeWorkout('run'),
          HealthWorkout(
            sourceId: 'ride',
            type: ActivityType.ride,
            startedAt: start,
            endedAt: end,
            route: [
              HealthRoutePoint(latitude: 38.0, longitude: -9.0, time: start),
            ],
          ),
          HealthWorkout(
            sourceId: 'row',
            type: ActivityType.rowing,
            startedAt: start,
            endedAt: end,
            route: const [],
          ),
        ],
      );

      await pumpCupertinoScreen(tester);

      expect(find.byIcon(Icons.directions_run), findsOneWidget);
      expect(find.byIcon(Icons.directions_bike), findsOneWidget);
      expect(find.byIcon(Icons.rowing), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.flame), findsNothing);
      expect(find.byIcon(CupertinoIcons.bolt), findsNothing);
      addTearDown(controller.dispose);
    });

    testWidgets('import selected invokes the service', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1')],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      await tester.tap(find.byType(AdaptiveCheckboxListTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.healthSyncImportSelected(1)));
      await tester.pumpAndSettle();

      expect(service.importWorkoutsCallCount, 1);
      addTearDown(controller.dispose);
    });

    testWidgets('select all feeds the single import action', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [
          makeWorkout('w1'),
          makeWorkout('w2', hasRoute: false, routeWithheld: true),
        ],
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      await tester.tap(find.text(l10n.healthSyncSelectAll));
      await tester.pumpAndSettle();
      final importAction = find.text(l10n.healthSyncImportSelected(1));
      await tester.ensureVisible(importAction);
      await tester.pumpAndSettle();
      await tester.tap(importAction);
      await tester.pumpAndSettle();

      expect(service.importWorkoutsCallCount, 1);
      expect(service.importAllCallCount, 0);
      addTearDown(controller.dispose);
    });

    testWidgets('changes range and progressively loads older workouts', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1')],
      )..availableHasMore = true;
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      await tester.tap(find.text(l10n.healthSyncRange30Days));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.healthSyncRange3Months));
      await tester.pumpAndSettle();

      expect(service.lastRange, const HealthImportRange.last3Months());
      expect(find.text(l10n.healthSyncRange3Months), findsOneWidget);

      await tester.tap(find.text(l10n.activityHistoryLoadMore));
      await tester.pumpAndSettle();

      expect(service.loadMoreAvailableCallCount, 1);
      addTearDown(controller.dispose);
    });

    testWidgets('names the days of a custom range', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1')],
      );
      await pumpScreen(tester);

      await controller.setRange(
        HealthImportRange.custom(
          startDate: DateTime(2025, 6),
          endDate: DateTime(2025, 6, 30),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('6/1/2025 - 6/30/2025'), findsOneWidget);
      addTearDown(controller.dispose);
    });

    testWidgets('shows imported upload status and opens activity details', (
      tester,
    ) async {
      PlatformUtils.debugIsApplePlatformOverride = false;
      addTearDown(PlatformUtils.debugResetOverrides);
      final activity = makeActivity(
        'local-1',
        uploadStatus: LocalActivityUploadStatus.uploaded,
      );
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
      )..importedWorkouts = [makeImported('local-1', activity: activity)];
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      await tester.tap(find.text(l10n.healthSyncViewImported));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          l10n.activityHistoryUploadStatus(l10n.activityUploadStatusUploaded),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.healthSyncRestore), findsNothing);

      final importedTile = tester.widget<ListTile>(find.byType(ListTile));
      expect(importedTile.onTap, isNotNull);
      await tester.tap(find.byType(ListTile));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(ActivityDetailsScreen), findsOneWidget);
      addTearDown(controller.dispose);
    });

    testWidgets('both lists date a workout past midnight by its start', (
      tester,
    ) async {
      final lateStart = DateTime(2025, 6, 1, 23, 30).toUtc();
      final lateEnd = DateTime(2025, 6, 2, 0, 30).toUtc();
      final activity = makeActivity(
        'local-late',
        startedAt: lateStart,
        endedAt: lateEnd,
      );
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('late', startedAt: lateStart, endedAt: lateEnd)],
      )..importedWorkouts = [makeImported('local-late', activity: activity)];
      await pumpScreen(tester);
      final l10n = l10nOf(tester);
      final title = l10n.activityHistoryEntryTitle(
        l10n.activityTypeRun,
        '6/1/2025',
      );

      expect(find.text(title), findsOneWidget);

      await tester.tap(find.text(l10n.healthSyncViewImported));
      await tester.pumpAndSettle();

      expect(find.text(title), findsOneWidget);
      addTearDown(controller.dispose);
    });

    testWidgets('restores an imported workout missing locally', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1')],
      )..importedWorkouts = [makeImported('missing-local')];
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      await tester.tap(find.text(l10n.healthSyncViewImported));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.healthSyncRestore));
      await tester.pumpAndSettle();

      expect(service.restoreMissingImportCallCount, 1);
      expect(controller.state.selectedView, HealthSyncView.available);
      addTearDown(controller.dispose);
    });

    testWidgets('stops importing after confirmation', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      await tester.tap(find.text(l10n.healthSyncStopImporting));
      await tester.pumpAndSettle();
      expect(find.text(l10n.healthSyncStopImportingTitle), findsOneWidget);

      await tester.tap(find.text(l10n.healthSyncStopImporting).last);
      await tester.pumpAndSettle();

      expect(service.disconnectCallCount, 1);
      expect(find.text(l10n.healthSyncAuthorize), findsOneWidget);
      addTearDown(controller.dispose);
    });

    testWidgets('toggling auto-sync persists via the auto-sync service', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
      );
      await pumpScreen(tester);
      final l10n = l10nOf(tester);

      expect(find.text(l10n.healthSyncAutoSyncTitle), findsOneWidget);
      await tester.tap(
        find.byWidgetPredicate((w) => w is Switch || w is CupertinoSwitch),
      );
      await tester.pumpAndSettle();

      expect(autoSync.enabled, isTrue);
      expect(controller.state.autoSync, isTrue);
      addTearDown(controller.dispose);
    });

    testWidgets('pull-to-refresh reloads the importable workouts', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1')],
      );
      await pumpScreen(tester);

      // One automatic load on mount.
      expect(service.listImportableCallCount, 1);

      await tester.fling(
        find.byType(AdaptiveCheckboxListTile).first,
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(service.listImportableCallCount, 2);
      addTearDown(controller.dispose);
    });

    testWidgets('uses Cupertino selectable rows on iOS', (tester) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1')],
      );
      await pumpCupertinoScreen(tester);

      expect(find.byType(CupertinoListTile), findsWidgets);
      expect(find.byType(CupertinoCheckbox), findsNothing);
      expect(find.byIcon(CupertinoIcons.check_mark), findsNothing);

      await tester.tap(find.byType(AdaptiveCheckboxListTile));
      await tester.pumpAndSettle();

      expect(find.byIcon(CupertinoIcons.check_mark), findsOneWidget);
      addTearDown(controller.dispose);
    });

    testWidgets(
      'renders dark Cupertino controls with readable segment labels',
      (tester) async {
        service = FakeHealthSyncService(
          sdkStatus: HealthSdkStatus.available,
          authStatus: HealthAuthorizationStatus.granted,
          workouts: [makeWorkout('w1')],
        );

        await pumpCupertinoScreen(tester, brightness: Brightness.dark);

        expect(
          find.byType(CupertinoSlidingSegmentedControl<HealthSyncView>),
          findsOneWidget,
        );
        final available = tester.widget<Text>(
          find.text(l10nOf(tester).healthSyncViewAvailable),
        );
        expect(available.style?.color, isNotNull);
        expect(tester.takeException(), isNull);
        addTearDown(controller.dispose);
      },
    );

    testWidgets('supports 200 percent text without layout exceptions', (
      tester,
    ) async {
      service = FakeHealthSyncService(
        sdkStatus: HealthSdkStatus.available,
        authStatus: HealthAuthorizationStatus.granted,
        workouts: [makeWorkout('w1'), makeWorkout('w2', hasRoute: false)],
      );

      await pumpCupertinoScreen(tester, textScaleFactor: 2);

      expect(find.text(l10nOf(tester).healthSyncDateRange), findsOneWidget);
      expect(tester.takeException(), isNull);
      addTearDown(controller.dispose);
    });
  });
}

/// The details page the imported list opens, backed by a controller that
/// never touches storage: these tests only check that the tap navigates.
Widget _detailsFor(BuildContext context, String recordId) {
  return ActivityDetailsScreen(
    urlLauncher: const UrlLauncherService(),
    recordId: recordId,
    createController: _StubHistoryController.new,
  );
}

class _StubHistoryController extends LocalActivityHistoryController {
  _StubHistoryController()
    : super(
        activeConnectionProfile: () async => null,
        accountChanges: ChangeNotifier(),
        repository: LocalActivityRepository(
          supportDirectoryProvider: () async => throw StateError('unused'),
        ),
        uploadService: ActivityUploadService(),
        shareService: FakeShareService(),
      );

  @override
  Future<void> loadRecord(String id) async {}
}

class _FakeSettings implements HealthConnectSettingsService {
  int openCalls = 0;

  @override
  Future<bool> openPermissions() async {
    openCalls++;
    return true;
  }
}
