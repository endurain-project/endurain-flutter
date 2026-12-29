import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/services/platform/health_connect_settings_service.dart';
import 'package:endurain/core/utils/error_localizations.dart';
import 'package:endurain/features/health/models/health_access.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/screens/health_access_screen.dart';
import 'package:endurain/features/health/services/health_data_types.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../fakes/fake_health_access_adapter.dart';
import '../fakes/fake_health_access_service.dart';

void main() {
  final l10n = AppLocalizationsEn();

  final someReads = reportedReads({
    HealthDataKind.workouts,
    HealthDataKind.heartRate,
  });
  final allReads = reportedReads(healthConnectReadPermissions.keys.toSet());
  const importKey = Key('import');

  Future<void> pumpScreen(
    WidgetTester tester,
    FakeHealthAccessService service, {
    bool signedIn = true,
    HealthConnectSettingsService? settingsService,
    HealthSaveSettingsRepository? saveSettings,
  }) async {
    await tester.binding.setSurfaceSize(const Size(800, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final controller = healthAccessControllerFor(
      service,
      saveSettings: saveSettings,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: HealthAccessScreen(
          controller: controller,
          importScreen: signedIn ? (_) => const SizedBox(key: importKey) : null,
          settingsService: settingsService ?? _FakeSettings(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows each Health Connect write and read, then asks once', (
    tester,
  ) async {
    final service =
        FakeHealthAccessService(
            access: HealthAccess(
              sdkStatus: HealthSdkStatus.available,
              write: allWrites,
              read: someReads,
              needsRequest: true,
            ),
          )
          ..accessAfterRequest = HealthAccess(
            sdkStatus: HealthSdkStatus.available,
            write: allWrites,
            read: allReads,
          );
    await pumpScreen(tester, service);

    expect(find.text(l10n.healthAccessDistance), findsNWidgets(2));
    expect(find.text(l10n.healthAccessAllowed), findsNWidgets(6));
    expect(find.text(l10n.healthAccessNeedsAttention), findsNWidgets(2));
    expect(find.text(l10n.healthSaveAccessMissing), findsNothing);
    expect(find.text(l10n.healthAccessReadNoticeIos), findsNothing);

    await tester.tap(find.text(l10n.healthAccessAllow));
    await tester.pumpAndSettle();

    expect(service.requestCount, 1);
    expect(find.text(l10n.healthAccessAllowed), findsNWidgets(8));
    expect(find.text(l10n.healthAccessAllow), findsNothing);
  });

  testWidgets('says when the save switch could not be saved', (tester) async {
    final preferences = FakePreferencesStore()..failWrites = true;
    await pumpScreen(
      tester,
      FakeHealthAccessService(
        access: HealthAccess(
          sdkStatus: HealthSdkStatus.available,
          write: allWrites,
          read: allReads,
        ),
      ),
      saveSettings: HealthSaveSettingsRepository(preferences: preferences),
    );

    await tester.tap(find.text(l10n.healthSaveToggleLabel));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorSettingSaveFailed), findsOneWidget);
    // Still on, so what the app saves is still listed.
    expect(find.text(l10n.healthAccessAllowed), findsNWidgets(8));
  });

  testWidgets('leaves the import out for a guest', (tester) async {
    await pumpScreen(
      tester,
      FakeHealthAccessService(
        access: HealthAccess(
          sdkStatus: HealthSdkStatus.available,
          write: allWrites,
          read: allReads,
        ),
      ),
      signedIn: false,
    );

    expect(find.text(l10n.healthAccessImportSignedOut), findsOneWidget);
    expect(find.text(l10n.healthSyncSettingsTitle), findsNothing);
    expect(
      find.text(l10n.healthAccessWorkouts),
      findsOneWidget,
      reason: 'save',
    );
    expect(find.text(l10n.healthAccessAllowed), findsNWidgets(4));
  });

  testWidgets('opens the import from its section', (tester) async {
    await pumpScreen(
      tester,
      FakeHealthAccessService(
        access: HealthAccess(
          sdkStatus: HealthSdkStatus.available,
          write: allWrites,
          read: allReads,
        ),
      ),
    );

    await tester.tap(find.text(l10n.healthSyncSettingsTitle));
    await tester.pumpAndSettle();

    expect(find.byKey(importKey), findsOneWidget);
  });

  testWidgets('says when saving is not allowed and hides it when off', (
    tester,
  ) async {
    final saveSettings = HealthSaveSettingsRepository(
      preferences: FakePreferencesStore(),
    );
    await pumpScreen(
      tester,
      FakeHealthAccessService(
        access: const HealthAccess(sdkStatus: HealthSdkStatus.available),
      ),
      saveSettings: saveSettings,
    );

    expect(find.text(l10n.healthSaveAccessMissing), findsOneWidget);

    await tester.tap(find.text(l10n.healthSaveToggleLabel));
    await tester.pumpAndSettle();

    expect(await saveSettings.isEnabled(), isFalse);
    expect(find.text(l10n.healthSaveAccessMissing), findsNothing);
  });

  testWidgets('gives directions on iOS once no request would ask', (
    tester,
  ) async {
    final service = FakeHealthAccessService(
      access: const HealthAccess(
        sdkStatus: HealthSdkStatus.available,
        write: HealthDataAccessDetails(
          kinds: [HealthDataKind.workouts, HealthDataKind.energy],
          allowed: {HealthDataKind.workouts, HealthDataKind.energy},
        ),
        read: undisclosedReads,
      ),
    );
    await pumpScreen(tester, service);

    expect(find.text(l10n.healthAccessManagedBySystem), findsNWidgets(3));
    expect(find.text(l10n.healthAccessEnergy), findsOneWidget);
    expect(find.text(l10n.healthAccessReadNoticeIos), findsOneWidget);
    expect(find.text(l10n.healthAccessAllow), findsNothing);

    await tester.tap(find.text(l10n.healthAccessHowToChange));
    await tester.pumpAndSettle();

    expect(find.text(l10n.healthAccessHowToChangeIos), findsOneWidget);
    expect(service.requestCount, 0);
  });

  testWidgets('opens Health Connect once no request would ask', (tester) async {
    final settings = _FakeSettings();
    await pumpScreen(
      tester,
      FakeHealthAccessService(
        access: HealthAccess(
          sdkStatus: HealthSdkStatus.available,
          write: allWrites,
          read: allReads,
        ),
      ),
      settingsService: settings,
    );

    await tester.tap(find.text(l10n.healthAccessOpenHealthConnect));
    await tester.pumpAndSettle();

    expect(settings.openCalls, 1);
  });

  group('Health Connect denial guidance', () {
    Future<_FakeSettings> pumpDenied(
      WidgetTester tester, {
      bool settingsNeeded = true,
    }) async {
      final settings = _FakeSettings();
      final service = FakeHealthAccessService(
        access: HealthAccess(
          sdkStatus: HealthSdkStatus.available,
          read: reportedReads({}),
          needsRequest: true,
        ),
      )..settingsNeeded = settingsNeeded;
      await pumpScreen(tester, service, settingsService: settings);
      await tester.tap(find.text(l10n.healthAccessAllow));
      await tester.pumpAndSettle();
      return settings;
    }

    testWidgets('opens the Health Connect permission screen on request', (
      tester,
    ) async {
      final settings = await pumpDenied(tester);

      expect(find.text(l10n.healthAccessBlockedMessage), findsOneWidget);
      await tester.tap(find.text(l10n.healthAccessOpenHealthConnect).last);
      await tester.pumpAndSettle();

      expect(settings.openCalls, 1);
    });

    testWidgets('does nothing when the guidance is cancelled', (tester) async {
      final settings = await pumpDenied(tester);

      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();

      expect(settings.openCalls, 0);
    });

    testWidgets('shows no guidance when the request could ask', (tester) async {
      await pumpDenied(tester, settingsNeeded: false);

      expect(find.text(l10n.healthAccessBlockedMessage), findsNothing);
    });

    testWidgets('never calls the Android channel on iOS', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final settings = await pumpDenied(tester);

      expect(find.text(l10n.healthAccessBlockedMessage), findsNothing);
      expect(settings.openCalls, 0);
    });
  });

  testWidgets('offers to install Health Connect when it is missing', (
    tester,
  ) async {
    final service = FakeHealthAccessService(
      access: const HealthAccess(
        sdkStatus: HealthSdkStatus.needsProviderInstall,
      ),
    );
    await pumpScreen(tester, service);

    await tester.tap(find.text(l10n.healthSyncInstallProvider));
    await tester.pumpAndSettle();

    expect(service.installCount, 1);
  });

  testWidgets('shows a failed first load and tries again', (tester) async {
    final service = FakeHealthAccessService(
      access: HealthAccess(
        sdkStatus: HealthSdkStatus.available,
        write: allWrites,
        read: allReads,
      ),
    )..nextError = const AppException(AppErrorCode.healthUnavailable);
    await pumpScreen(tester, service);

    expect(find.byType(AdaptiveLoadingIndicator), findsNothing);
    expect(
      find.text(
        localizedErrorMessage(
          const AppException(AppErrorCode.healthUnavailable),
          l10n,
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text(l10n.tryAgain));
    await tester.pumpAndSettle();

    expect(find.text(l10n.healthAccessSaveSection), findsOneWidget);
  });

  testWidgets('says when Health is not available', (tester) async {
    await pumpScreen(
      tester,
      FakeHealthAccessService(
        access: const HealthAccess(sdkStatus: HealthSdkStatus.unsupported),
      ),
    );

    expect(find.text(l10n.healthSyncUnsupported), findsOneWidget);
  });
}

class _FakeSettings implements HealthConnectSettingsService {
  int openCalls = 0;

  @override
  Future<bool> openPermissions() async {
    openCalls++;
    return true;
  }
}
