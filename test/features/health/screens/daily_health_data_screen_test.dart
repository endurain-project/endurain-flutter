import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/services/platform/health_connect_settings_service.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/models/health_metric_span.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_metric_repository.dart';
import 'package:endurain/features/health/repositories/health_metric_settings_repository.dart';
import 'package:endurain/features/health/screens/daily_health_data_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Theme;

import '../../../helpers/contrast.dart';
import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/recording_diagnostics.dart';
import '../fakes/fake_health_access_service.dart';
import '../fakes/fake_health_auto_sync_service.dart';
import '../fakes/fake_health_metric_adapter.dart';
import '../fakes/fake_health_metric_import_service.dart';
import '../fakes/fake_health_metric_store.dart';

class _FakeSettings implements HealthConnectSettingsService {
  int openCalls = 0;

  @override
  Future<bool> openPermissions() async {
    openCalls++;
    return true;
  }
}

/// The page the import is opened from.
class _Opener extends StatelessWidget {
  const _Opener({required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => AdaptiveScaffold(
    body: Center(
      child: AdaptiveButton(
        label: 'opener',
        onPressed: () => adaptivePush<void>(context, builder),
      ),
    ),
  );
}

void main() {
  final l10n = AppLocalizationsEn();
  const both = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });
  final onlyIos = TargetPlatformVariant.only(TargetPlatform.iOS);
  final onlyAndroid = TargetPlatformVariant.only(TargetPlatform.android);

  late FakeHealthMetricImportService service;
  late FakeHealthMetricStore store;
  late FakeHealthMetricAdapter phone;
  late FakeHealthAccessService access;
  late FakeHealthAutoSyncService autoSync;
  late HealthMetricSettingsRepository settings;
  late HealthSdkStatus sdkStatus;
  late _FakeSettings healthConnect;
  late int signIns;
  late Object? signInError;

  HealthMetricRecord record(
    HealthMetricKind kind,
    int daysAgo,
    double value, {
    String app = 'com.apple.health',
    String? name = 'Apple Health',
    Map<String, Object?> payload = const {},
  }) => HealthMetricRecord(
    kind: kind,
    day: service.today.addDays(-daysAgo),
    originApp: app,
    originName: name,
    value: value,
    payload: payload,
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    service = FakeHealthMetricImportService();
    store = FakeHealthMetricStore();
    phone = FakeHealthMetricAdapter();
    access = FakeHealthAccessService();
    autoSync = FakeHealthAutoSyncService();
    settings = HealthMetricSettingsRepository(
      preferences: FakePreferencesStore(),
      storage: SecureStorageService(),
    );
    sdkStatus = HealthSdkStatus.available;
    healthConnect = _FakeSettings();
    signIns = 0;
    signInError = null;
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(400, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Metric units.
    tester.platformDispatcher.localeTestValue = const Locale('en', 'IE');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    PlatformUtils.debugIsApplePlatformOverride =
        defaultTargetPlatform == TargetPlatform.iOS;
    addTearDown(PlatformUtils.debugResetOverrides);
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: _Opener(
          builder: (context) => DailyHealthDataScreen(
            settingsService: healthConnect,
            onSignInAgain: () async {
              signIns++;
              if (signInError case final error?) {
                Error.throwWithStackTrace(error, StackTrace.current);
              }
            },
            createController: () => DailyHealthDataController(
              service: service,
              settings: settings,
              repository: HealthMetricRepository(store: store),
              adapter: phone,
              access: access,
              autoSync: autoSync,
              sdkStatus: () async => sdkStatus,
              activeConnectionProfile: () async => const ConnectionProfile(
                id: 'profile-1',
                origin: 'https://health.example.org',
                kind: ConnectionKind.selfHosted,
              ),
              diagnostics: RecordingDiagnostics(),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('opener'));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  AdaptiveButton button(WidgetTester tester, String label) =>
      tester.widget(find.widgetWithText(AdaptiveButton, label));

  group('the setup', () {
    testWidgets('chooses what to import before access is asked', (
      tester,
    ) async {
      service.set(isSetUp: false);
      await pumpScreen(tester);

      expect(
        find.text(l10n.healthDataSetupIntro('Apple Health')),
        findsOneWidget,
      );
      expect(
        find.text(l10n.healthDataSentTo('health.example.org', 'Apple Health')),
        findsOneWidget,
      );
      expect(service.setUpCount, 0);

      await tapText(tester, l10n.healthMetricWater);
      final stored = await settings.kinds('profile-1');
      expect(stored, contains(HealthMetricKind.water));

      await tapText(tester, l10n.healthDataContinue);
      expect(service.setUpCount, 1);
      expect(find.text(l10n.healthSyncViewAvailable), findsOneWidget);
    }, variant: both);

    testWidgets('names body water only where it is read', (tester) async {
      service.set(isSetUp: false);
      await pumpScreen(tester);
      final isAndroid = defaultTargetPlatform == TargetPlatform.android;
      expect(
        find.text(l10n.healthDataWeightDescriptionAndroid),
        isAndroid ? findsOneWidget : findsNothing,
      );
      expect(
        find.text(l10n.healthDataWeightDescription),
        isAndroid ? findsNothing : findsOneWidget,
      );
    }, variant: both);

    testWidgets('needs something to import', (tester) async {
      service.set(isSetUp: false);
      await settings.setKinds('profile-1', {});
      await pumpScreen(tester);
      expect(button(tester, l10n.healthDataContinue).onPressed, isNull);
    });

    testWidgets('tells when access could not be asked', (tester) async {
      service
        ..set(isSetUp: false)
        ..setUpError = const AppException(AppErrorCode.healthUnavailable);
      await pumpScreen(tester);
      await tapText(tester, l10n.healthDataContinue);
      expect(find.text(l10n.errorHealthUnavailable), findsOneWidget);
      expect(find.text(l10n.healthDataContinue), findsOneWidget);
    });
  });

  group('what is available', () {
    testWidgets('lists the days, the counts and the import', (tester) async {
      service.available = [
        record(HealthMetricKind.steps, 0, 6238),
        record(HealthMetricKind.sleep, 0, 26880),
        record(HealthMetricKind.weight, 1, 70.4, name: 'Scale'),
      ];
      await pumpScreen(tester);

      expect(find.text(l10n.healthDataNotImported), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('6,238 steps · 7 h 28 min sleep'), findsOneWidget);
      expect(find.text('70.4 kg'), findsOneWidget);
      expect(find.text(l10n.healthDataCountNights(1)), findsOneWidget);
      expect(find.text(l10n.healthDataCountWeights(1)), findsOneWidget);
      expect(find.text(l10n.healthDataCountWaterDays(0)), findsNothing);

      // A running import never settles.
      await tester.tap(find.text(l10n.healthDataImportDays(2)));
      await tester.pump();
      expect(service.importCount, 1);
    }, variant: both);

    testWidgets('a day opens to show each value and its app', (tester) async {
      service.available = [
        record(
          HealthMetricKind.sleep,
          0,
          26880,
          name: 'Watch',
          payload: const {
            'sleep_start_time_local': '2026-12-28T23:10:00.000',
            'sleep_end_time_local': '2026-12-29T06:52:00.000',
            'deep_sleep_seconds': 3600,
            'light_sleep_seconds': 16000,
            'rem_sleep_seconds': 7280,
            'awake_sleep_seconds': 840,
            'resting_heart_rate': 48,
            'avg_heart_rate': 52,
            'min_heart_rate': 44,
            'max_heart_rate': 71,
            'overnight_hrv_sdnn_ms': 64.2,
            'avg_spo2_percent': 96.4,
            'avg_respiration': 14.1,
            'avg_skin_temp_deviation': -0.21,
          },
        ),
        record(
          HealthMetricKind.weight,
          0,
          70.4,
          app: 'com.example.scale',
          name: null,
          payload: const {'weight_kg': 70.4, 'body_fat_percent': 18.2},
        ),
      ];
      await pumpScreen(tester);
      await tapText(tester, 'Today');

      expect(find.text('Watch'), findsOneWidget);
      expect(find.textContaining(RegExp(r'11:10\sPM to 6:52\sAM')), findsOne);
      for (final value in [
        '7 h 28 min',
        '1 h',
        '14 min',
        '48 bpm',
        '52 bpm',
        '44 to 71',
        '64 ms',
        '96.4%',
        '14.1/min',
        '−0.2 °C',
        // An app without a known name shows as what it is.
        'com.example.scale',
        '70.4 kg',
        '18.2%',
      ]) {
        expect(find.text(value), findsOneWidget, reason: value);
      }
      expect(find.text(l10n.healthHrvRmssd), findsNothing);
    }, variant: both);

    testWidgets('a long range is read window by window', (tester) async {
      await settings.setRange('profile-1', HealthMetricRange.last90Days);
      service.available = [
        record(HealthMetricKind.steps, 0, 1),
        record(HealthMetricKind.steps, 45, 2222),
      ];
      await pumpScreen(tester);

      // The rest is imported too, so the button does not count days.
      expect(find.text(l10n.healthDataImport), findsOneWidget);
      await tapText(tester, l10n.activityHistoryLoadMore);
      expect(find.text('2,222 steps'), findsOneWidget);
      await tapText(tester, l10n.activityHistoryLoadMore);
      expect(find.text(l10n.activityHistoryLoadMore), findsNothing);
      expect(find.text(l10n.healthDataImportDays(2)), findsOneWidget);
    });

    testWidgets('the range, the kinds and the switch are kept', (tester) async {
      await pumpScreen(tester);
      await tapText(tester, l10n.healthDataHowFarBack);
      await tapText(tester, l10n.healthDataRange90Days);
      expect(await settings.range('profile-1'), HealthMetricRange.last90Days);
      expect(service.previewedRanges.last, HealthMetricRange.last90Days);

      await tapText(tester, l10n.healthSyncAutoSyncTitle);
      expect(autoSync.dailyDataEnabled, isTrue);

      await tapText(tester, l10n.healthDataWhatToImport);
      await tapText(tester, l10n.healthDataSleepAndRecovery);
      expect(service.previewedKinds.last, {
        HealthMetricKind.steps,
        HealthMetricKind.weight,
      });
    }, variant: both);

    testWidgets('nothing new is up to date', (tester) async {
      service.set(lastImportAt: DateTime.now());
      store.known = [
        HealthMetricEntry.of(
          record(HealthMetricKind.steps, 0, 10),
          updatedAt: DateTime.now(),
        ),
      ];
      await pumpScreen(tester);
      expect(find.text(l10n.healthDataUpToDate), findsOneWidget);
      expect(find.text(l10n.healthDataNoneFound), findsNothing);
      expect(find.text(l10n.healthDataImport), findsNothing);
    }, variant: both);

    testWidgets('is not up to date while a value is refused', (tester) async {
      service.set(lastImportAt: DateTime.now());
      store.known = [
        HealthMetricEntry.of(
          record(HealthMetricKind.steps, 0, 10),
          updatedAt: DateTime.now(),
          error: AppErrorCode.healthDataRefused,
        ),
      ];
      await pumpScreen(tester);
      expect(find.text(l10n.healthDataUpToDate), findsNothing);
      expect(find.textContaining('Last import'), findsOneWidget);
    }, variant: both);

    testWidgets('no data on iOS says access may be off, not that it is', (
      tester,
    ) async {
      await pumpScreen(tester);
      expect(find.text(l10n.healthDataNoneFound), findsOneWidget);
      expect(find.text(l10n.healthDataAccessMayBeOffIos), findsOneWidget);
      await tapText(tester, l10n.healthSyncReviewAccess);
      expect(find.text(l10n.healthDataHowToChangeIos), findsOneWidget);
    }, variant: onlyIos);

    testWidgets('Android names what is not allowed', (tester) async {
      phone.accessNow = (
        readable: {HealthMetricKind.steps},
        needsRequest: true,
      );
      await pumpScreen(tester);
      expect(
        find.text(l10n.healthDataNotAllowed('Sleep, Weight')),
        findsOneWidget,
      );
      expect(find.text(l10n.healthDataAccessMayBeOffIos), findsNothing);

      await tapText(tester, l10n.healthAccessAllow);
      expect(service.setUpCount, 1);
      // Health Connect did not ask any more.
      await tapText(tester, l10n.healthAccessOpenHealthConnect);
      expect(healthConnect.openCalls, 1);
    }, variant: onlyAndroid);

    testWidgets('Android offers access to past data', (tester) async {
      service.limit = HealthMetricLimit.readableHistory;
      await pumpScreen(tester);
      expect(find.text(l10n.healthDataHistoryLimitAndroid), findsOneWidget);
      await tapText(tester, l10n.healthAccessAllow);
      expect(find.text(l10n.healthAccessOpenHealthConnect), findsOneWidget);
    }, variant: onlyAndroid);

    testWidgets('iOS explains its limited history', (tester) async {
      service.limit = HealthMetricLimit.readableHistory;
      await pumpScreen(tester);
      expect(find.text(l10n.healthDataHistoryLimitIos), findsOneWidget);
      expect(find.text(l10n.healthAccessAllow), findsNothing);
    }, variant: onlyIos);

    testWidgets('names the first day the server takes', (tester) async {
      service.limit = HealthMetricLimit.server;
      await pumpScreen(tester);
      expect(
        find.textContaining('Your server takes health data from'),
        findsOneWidget,
      );
    });

    testWidgets('counts readings of the weight, and days of the rest', (
      tester,
    ) async {
      service.available = [
        record(HealthMetricKind.weight, 0, 70, app: 'com.example.one'),
        record(HealthMetricKind.weight, 0, 71, app: 'com.example.two'),
        record(HealthMetricKind.steps, 0, 10, app: 'com.example.one'),
        record(HealthMetricKind.steps, 0, 20, app: 'com.example.two'),
      ];
      await pumpScreen(tester);
      Finder counted(String label, String count) => find.descendant(
        of: find
            .ancestor(of: find.text(label), matching: find.byType(Column))
            .first,
        matching: find.text(count),
      );
      expect(counted(l10n.healthDataCountWeights(2), '2'), findsOneWidget);
      expect(counted(l10n.healthDataCountStepDays(1), '1'), findsOneWidget);
    });

    testWidgets('says why earlier days are not listed', (tester) async {
      await settings.setRange('profile-1', HealthMetricRange.last90Days);
      service.available = [
        record(HealthMetricKind.steps, 0, 1111),
        record(HealthMetricKind.steps, 45, 2222),
      ];
      await pumpScreen(tester);
      service.previewError = const AppException(AppErrorCode.healthReadFailed);
      await tapText(tester, l10n.activityHistoryLoadMore);
      expect(find.text(l10n.errorHealthReadFailed), findsOneWidget);
      expect(find.text('1,111 steps'), findsOneWidget);

      service.previewError = null;
      await tapText(tester, l10n.activityHistoryLoadMore);
      expect(find.text(l10n.errorHealthReadFailed), findsNothing);
      expect(find.text('2,222 steps'), findsOneWidget);
    }, variant: both);

    testWidgets('a failed read can be tried again', (tester) async {
      service.previewError = const AppException(AppErrorCode.healthReadFailed);
      await pumpScreen(tester);
      expect(find.text(l10n.errorHealthReadFailed), findsOneWidget);
      service
        ..previewError = null
        ..available = [record(HealthMetricKind.steps, 0, 500)];
      await tapText(tester, l10n.activityHistoryRefresh);
      expect(find.text('500 steps'), findsOneWidget);
    });
  });

  group('an import', () {
    testWidgets('tells how far it is and can be stopped', (tester) async {
      service.available = [record(HealthMetricKind.steps, 0, 1)];
      await pumpScreen(tester);
      service.progress(12, 30);
      await tester.pump();

      expect(find.text(l10n.healthDataImporting(12, 30)), findsOneWidget);
      expect(find.text(l10n.healthDataImportDays(1)), findsNothing);
      await tester.tap(find.text(l10n.healthDataStop));
      await tester.pump();
      expect(service.cancelCount, 1);
      expect(button(tester, l10n.healthDataStopping).onPressed, isNull);

      service.finish();
      await tester.pumpAndSettle();
      expect(find.text(l10n.healthDataImportDays(1)), findsOneWidget);
    }, variant: both);

    testWidgets('that failed tells why', (tester) async {
      service
        ..available = [record(HealthMetricKind.steps, 0, 1)]
        ..set(error: const AppException(AppErrorCode.healthDataSourceLimit));
      await pumpScreen(tester);
      expect(find.text(l10n.healthDataNotFinished), findsOneWidget);
      expect(find.text(l10n.errorHealthDataSourceLimit), findsOneWidget);
    });
  });

  group('what was imported', () {
    testWidgets('is listed by day, and refused values can be sent again', (
      tester,
    ) async {
      final refused = record(HealthMetricKind.sleep, 1, 3600);
      store.known = [
        HealthMetricEntry.of(
          record(HealthMetricKind.steps, 0, 6238),
          updatedAt: DateTime.now(),
        ),
        HealthMetricEntry.of(
          refused,
          updatedAt: DateTime.now(),
          error: AppErrorCode.healthDataRefused,
        ),
      ];
      service.set(lastImportAt: DateTime.now());
      await pumpScreen(tester);
      await tapText(tester, l10n.healthSyncViewImported);

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('6,238'), findsOneWidget);
      expect(find.textContaining('Apple Health · '), findsNWidgets(2));
      expect(find.textContaining(l10n.errorHealthDataRefused), findsOneWidget);
      await tapText(tester, l10n.tryAgain);
      expect(service.retried, [refused.key]);
    }, variant: both);

    testWidgets('comes in pages', (tester) async {
      store.known = [
        for (var ago = 0; ago < 50; ago++)
          HealthMetricEntry.of(
            record(HealthMetricKind.steps, ago, 100.0 + ago),
            updatedAt: DateTime.now(),
          ),
      ];
      await pumpScreen(tester);
      await tapText(tester, l10n.healthSyncViewImported);
      await tester.scrollUntilVisible(
        find.text(l10n.activityHistoryLoadMore),
        600,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text(l10n.activityHistoryLoadMore));
      await tester.pumpAndSettle();
      await tapText(tester, l10n.activityHistoryLoadMore);
      await tester.scrollUntilVisible(
        find.text('149'),
        600,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(l10n.activityHistoryLoadMore), findsNothing);
    });

    testWidgets('is empty at first', (tester) async {
      await pumpScreen(tester);
      await tapText(tester, l10n.healthSyncViewImported);
      expect(find.text(l10n.healthDataImportedEmpty), findsOneWidget);
    });
  });

  group('signing in again', () {
    setUp(
      () => service.set(
        error: const AppException(AppErrorCode.healthDataAppIdentityRequired),
      ),
    );

    testWidgets('is explained before it signs out', (tester) async {
      await pumpScreen(tester);
      expect(find.text(l10n.healthDataSignInMessage), findsOneWidget);
      expect(find.text(l10n.healthDataSignInKeepsData), findsOneWidget);
      expect(signIns, 0);
      await tapText(tester, l10n.healthDataSignInButton);
      expect(signIns, 1);
      // The login screen is on top now, and leads back to where the import was
      // opened from.
      expect(find.byType(DailyHealthDataScreen), findsNothing);
      expect(find.text('opener'), findsOneWidget);
    }, variant: both);

    testWidgets('tells when the session cannot be ended', (tester) async {
      signInError = const AppException(AppErrorCode.secureStorageDeleteFailed);
      await pumpScreen(tester);
      await tapText(tester, l10n.healthDataSignInButton);
      expect(find.text(l10n.errorSecureStorageDeleteFailed), findsOneWidget);
    });
  });

  group('without health data on the phone', () {
    testWidgets('Health Connect is offered', (tester) async {
      sdkStatus = HealthSdkStatus.needsProviderInstall;
      service.set(isSetUp: false);
      await pumpScreen(tester);
      expect(find.text(l10n.healthDataInstallDescription), findsOneWidget);
      await tapText(tester, l10n.healthSyncInstallProvider);
      expect(access.installCount, 1);

      // Installed when the user returns.
      sdkStatus = HealthSdkStatus.available;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text(l10n.healthDataContinue), findsOneWidget);
    }, variant: onlyAndroid);

    testWidgets('says it is not available', (tester) async {
      sdkStatus = HealthSdkStatus.unsupported;
      service.set(isSetUp: false);
      await pumpScreen(tester);
      expect(find.text(l10n.healthSyncUnsupported), findsOneWidget);
    });
  });

  testWidgets('every text is readable in dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    /// The text of buttons lies on their own color.
    void expectReadable() {
      final texts = find.descendant(
        // Not the icons, which are no Text.
        of: find.descendant(
          of: find.byType(AdaptiveScaffold).last,
          matching: find.byType(Text),
        ),
        matching: find.byType(RichText),
      );
      final inButtons = find
          .descendant(
            of: find.byType(AdaptiveButton),
            matching: find.byType(RichText),
          )
          .evaluate()
          .toSet();
      for (final element in texts.evaluate()) {
        if (inButtons.contains(element)) continue;
        final text = (element.widget as RichText).text;
        expect(
          contrastRatio(
            CupertinoDynamicColor.resolve(text.style!.color!, element),
            Theme.of(element).colorScheme.surface,
          ),
          greaterThan(minTextContrast),
          reason: text.toPlainText(),
        );
      }
    }

    service.set(isSetUp: false);
    await pumpScreen(tester);
    expectReadable();

    service.available = [
      record(
        HealthMetricKind.weight,
        0,
        70.4,
        payload: const {'body_fat_percent': 18.2},
      ),
    ];
    store.known = [
      HealthMetricEntry.of(service.available.single, updatedAt: DateTime.now()),
    ];
    await tapText(tester, l10n.healthDataContinue);
    expectReadable();
    await tapText(tester, 'Today');
    expectReadable();
    Navigator.of(tester.element(find.text('18.2%'))).pop();
    await tester.pumpAndSettle();

    await tapText(tester, l10n.healthSyncViewImported);
    service.progress(1, 30);
    await tester.pump();
    expectReadable();

    service.set(
      error: const AppException(AppErrorCode.healthDataAppIdentityRequired),
    );
    await tester.pumpAndSettle();
    expectReadable();
  }, variant: both);

  testWidgets('fits with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    service.available = [record(HealthMetricKind.steps, 0, 6238)];
    await pumpScreen(tester);
    service.progress(1, 30);
    await tester.pump();
    expect(find.text(l10n.healthDataStop), findsOneWidget);
  }, variant: both);
}
