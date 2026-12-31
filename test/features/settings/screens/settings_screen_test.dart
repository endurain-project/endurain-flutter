import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/services/platform/package_info_service.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/settings/controllers/locale_controller.dart';
import 'package:endurain/features/settings/controllers/settings_controller.dart';
import 'package:endurain/features/settings/repositories/locale_settings_repository.dart';
import 'package:endurain/features/settings/screens/settings_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/fake_url_launcher_service.dart';
import '../../../helpers/settings_destinations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();

  setUp(() {
    PlatformUtils.debugIsApplePlatformOverride = false;
    FlutterSecureStorage.setMockInitialValues(<String, String>{
      'server_url': 'https://endurain.example.test',
    });
  });

  tearDown(PlatformUtils.debugResetOverrides);

  LocaleController buildLocaleController() => LocaleController(
    repository: LocaleSettingsRepository(preferences: FakePreferencesStore()),
  );

  SettingsController buildSettingsController() => SettingsController(
    packageInfoService: const _FakePackageInfoService(version: '1.2.3'),
    secureStorage: SecureStorageService(),
  );

  testWidgets('offers the import of daily health data to signed-in users', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);

    Future<void> pumpSettings({
      required bool isGuest,
      required bool healthSyncEnabled,
    }) async {
      await tester.pumpWidget(
        AdaptiveApp(
          key: UniqueKey(),
          title: 'Test',
          home: SettingsScreen(
            destinations: placeholderSettingsDestinations(
              dailyHealthData: (context) => const Text('the import'),
            ),
            healthSyncEnabled: healthSyncEnabled,
            isGuest: isGuest,
            controller: buildSettingsController(),
            localeController: localeController,
            urlLauncherService: FakeUrlLauncherService(launched: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pumpSettings(isGuest: true, healthSyncEnabled: true);
    expect(find.text(l10n.healthDataTitle), findsNothing);
    await pumpSettings(isGuest: false, healthSyncEnabled: false);
    expect(find.text(l10n.healthDataTitle), findsNothing);

    await pumpSettings(isGuest: false, healthSyncEnabled: true);
    await tester.tap(find.text(l10n.healthDataTitle));
    await tester.pumpAndSettle();
    expect(find.text('the import'), findsOneWidget);
  });

  testWidgets('SettingsScreen shows navigation and package version', (
    tester,
  ) async {
    // Tall enough that the lazy list builds every entry.
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(),
          healthSyncEnabled: true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: FakeUrlLauncherService(launched: true),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text(l10n.settingsScreen), findsOneWidget);
    expect(find.text(l10n.serverSettings), findsOneWidget);
    expect(
      find.text(l10n.connectedToServer('https://endurain.example.test')),
      findsOneWidget,
    );
    expect(find.text(l10n.language), findsOneWidget);
    expect(find.text(l10n.languageSystemDefault), findsOneWidget);
    expect(find.text(l10n.activityHistoryTitle), findsOneWidget);
    // The file retention switch lives on the activity history screen now.
    expect(find.text(l10n.activityRetainUploadedFiles), findsNothing);
    expect(find.text(l10n.deviceAccessTitle), findsOneWidget);
    expect(find.text(l10n.diagnostics), findsOneWidget);
    expect(find.text(l10n.sourceCode), findsOneWidget);
    expect(find.text(l10n.sourceCodeSubtitle), findsOneWidget);
    expect(find.textContaining('Endurain • 1.2.3'), findsOneWidget);
    expect(find.text(l10n.endurainTrademarkNotice), findsOneWidget);
  });

  testWidgets('SettingsScreen keeps its entries reachable with large text', (
    tester,
  ) async {
    // What the signed-out banner leaves of an iPhone screen at the largest
    // text size.
    await tester.binding.setSurfaceSize(const Size(402, 260));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(),
          healthSyncEnabled: true,
          isGuest: true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: FakeUrlLauncherService(launched: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final signIn = find.text(l10n.signInConnectServer);
    await tester.ensureVisible(signIn);
    await tester.pump();
    expect(signIn.hitTestable(), findsOneWidget);
    // Far past the end, where the notice is.
    await tester.drag(find.byType(ListView), const Offset(0, -20000));
    await tester.pumpAndSettle();
    // Taller than the screen at this size; its last line is what counts.
    expect(
      tester.getBottomLeft(find.text(l10n.endurainTrademarkNotice)).dy,
      lessThanOrEqualTo(260),
    );
  });

  testWidgets('SettingsScreen flags a plain HTTP server as not secure', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{
      'server_url': 'http://192.168.1.10:8080',
    });
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(),
          healthSyncEnabled: true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: FakeUrlLauncherService(launched: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        '${l10n.connectedToServer('http://192.168.1.10:8080')}\n'
        '${l10n.serverNotSecure}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('SettingsScreen groups entries under section headers', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(),
          healthSyncEnabled: true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: FakeUrlLauncherService(launched: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    double top(String text) => tester.getTopLeft(find.text(text)).dy;

    // Each entry sits below its own section header and above the next one.
    final layout = <String, List<String>>{
      l10n.settingsSectionAccount: [l10n.serverSettings],
      l10n.settingsSectionGeneral: [
        l10n.language,
        l10n.unitsTitle,
        l10n.mapTilesSettingsTitle,
      ],
      l10n.settingsSectionRecording: [
        l10n.favoriteActivitiesSettingsTitle,
        l10n.startCountdownSettingsTitle,
        l10n.activityAutoPauseTitle,
        l10n.audioAnnouncementsTitle,
      ],
      l10n.settingsSectionDevices: [l10n.sensorsTitle],
      l10n.settingsSectionData: [l10n.activityHistoryTitle],
      l10n.settingsSectionPrivacySupport: [
        l10n.deviceAccessTitle,
        l10n.diagnostics,
        l10n.privacyPolicy,
        l10n.sourceCode,
      ],
    };
    final headers = layout.keys.toList();
    for (var i = 0; i < headers.length; i++) {
      final header = headers[i];
      expect(find.text(header), findsOneWidget);
      for (final entry in layout[header]!) {
        expect(top(entry), greaterThan(top(header)), reason: entry);
        if (i + 1 < headers.length) {
          expect(top(entry), lessThan(top(headers[i + 1])), reason: entry);
        }
      }
    }
  });

  testWidgets('SettingsScreen opens the source code repository', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);
    final launcher = FakeUrlLauncherService(launched: true);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(),
          healthSyncEnabled: true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: launcher,
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text(l10n.sourceCode), 200);
    await tester.ensureVisible(find.text(l10n.sourceCode));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.sourceCode));
    await tester.pumpAndSettle();

    expect(launcher.launchedUris, [
      Uri.parse('https://github.com/endurain-project'),
    ]);
  });

  testWidgets('SettingsScreen opens the privacy policy', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);
    final launcher = FakeUrlLauncherService(launched: true);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(),
          healthSyncEnabled: true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: launcher,
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text(l10n.privacyPolicy), 200);
    await tester.ensureVisible(find.text(l10n.privacyPolicy));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.privacyPolicy));
    await tester.pumpAndSettle();

    expect(launcher.launchedUris, [
      Uri.parse('https://docs.endurain.com/privacy/mobile-app-privacy-policy/'),
    ]);
  });

  testWidgets('SettingsScreen warns when the source code link fails', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);
    final launcher = FakeUrlLauncherService(launched: false);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(),
          healthSyncEnabled: true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: launcher,
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text(l10n.sourceCode), 200);
    await tester.ensureVisible(find.text(l10n.sourceCode));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.sourceCode));
    await tester.pumpAndSettle();

    expect(launcher.launchedUris, [
      Uri.parse('https://github.com/endurain-project'),
    ]);
    expect(find.text(l10n.openLinkFailed), findsOneWidget);
  });

  testWidgets('SettingsScreen shows a sign-in entry in guest mode', (
    tester,
  ) async {
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);

    var signInTapped = false;
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(),
          healthSyncEnabled: true,
          isGuest: true,
          onSignIn: () => signInTapped = true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: FakeUrlLauncherService(launched: true),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Guests see the connect-a-server entry instead of server settings.
    expect(find.text(l10n.signInConnectServer), findsOneWidget);
    expect(find.text(l10n.serverSettings), findsNothing);
    // Tile URLs are stored per server, so guests have no Map tiles entry.
    expect(find.text(l10n.mapTilesSettingsTitle), findsNothing);

    await tester.tap(find.text(l10n.signInConnectServer));
    await tester.pumpAndSettle();
    expect(signInTapped, isTrue);
  });

  testWidgets('SettingsScreen opens the destination its entry names', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(
            language: (_) => const Text('language destination'),
            units: (_) => const Text('units destination'),
          ),
          healthSyncEnabled: true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: FakeUrlLauncherService(launched: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.unitsTitle));
    await tester.pumpAndSettle();

    expect(find.text('units destination'), findsOneWidget);
    expect(find.text('language destination'), findsNothing);
  });

  testWidgets('SettingsScreen opens the favorite activities', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(
            favoriteActivities: (_) =>
                const Text('favorite activities destination'),
          ),
          healthSyncEnabled: true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: FakeUrlLauncherService(launched: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.favoriteActivitiesSettingsSubtitle), findsOneWidget);
    await tester.tap(find.text(l10n.favoriteActivitiesSettingsTitle));
    await tester.pumpAndSettle();

    expect(find.text('favorite activities destination'), findsOneWidget);
  });

  testWidgets('SettingsScreen hides Health Sync when the build omits it', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(),
          healthSyncEnabled: false,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: FakeUrlLauncherService(launched: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.healthAccessScreenTitle), findsNothing);
    expect(find.text(l10n.sensorsTitle), findsOneWidget);
  });

  testWidgets('SettingsScreen opens Health access, guests included', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(
            health: (_) => const Text('health destination'),
          ),
          healthSyncEnabled: true,
          isGuest: true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: FakeUrlLauncherService(launched: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The import uploads to a server, so guests have no direct entry for it.
    expect(find.text(l10n.healthSyncSettingsTitle), findsNothing);

    await tester.tap(find.text(l10n.healthAccessScreenTitle));
    await tester.pumpAndSettle();

    expect(find.text('health destination'), findsOneWidget);
  });

  testWidgets('SettingsScreen opens Health sync directly when signed in', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final localeController = buildLocaleController();
    addTearDown(localeController.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: SettingsScreen(
          destinations: placeholderSettingsDestinations(
            healthSync: (_) => const Text('health sync destination'),
          ),
          healthSyncEnabled: true,
          controller: buildSettingsController(),
          localeController: localeController,
          urlLauncherService: FakeUrlLauncherService(launched: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.healthAccessScreenTitle), findsOneWidget);
    await tester.tap(find.text(l10n.healthSyncSettingsTitle));
    await tester.pumpAndSettle();

    expect(find.text('health sync destination'), findsOneWidget);
  });
}

class _FakePackageInfoService extends PackageInfoService {
  const _FakePackageInfoService({required this.version});

  final String version;

  @override
  Future<PackageInfo> fromPlatform() async {
    return PackageInfo(
      appName: 'Endurain',
      packageName: 'com.endurain.mobile',
      version: version,
      buildNumber: '1',
    );
  }
}
