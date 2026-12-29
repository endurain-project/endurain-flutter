import 'dart:async';
import 'dart:io';

import 'package:endurain/app/app_services.dart';
import 'package:endurain/app/app_startup.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/services/platform/device_info_service.dart';
import 'package:endurain/core/services/platform/package_info_service.dart';
import 'package:endurain/core/services/platform/user_certificate_service.dart';
import 'package:endurain/features/health/services/health_background_sync_adapter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const MethodChannel _pathProviderChannel = MethodChannel(
  'plugins.flutter.io/path_provider',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory supportDirectory;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    PackageInfo.setMockInitialValues(
      appName: 'Endurain',
      packageName: 'com.endurain.endurain',
      version: '1.2.3',
      buildNumber: '45',
      buildSignature: '',
    );
    supportDirectory = Directory.systemTemp.createTempSync('app_startup_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          _pathProviderChannel,
          (_) async => supportDirectory.path,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_pathProviderChannel, null);
    supportDirectory.deleteSync(recursive: true);
  });

  /// Services whose diagnostics are opted in, so the report shows what the
  /// launch recorded.
  Future<AppServices> servicesWithDiagnostics() async {
    final services = AppServices(
      config: const AppConfig(healthSyncEnabled: false),
    );
    await services.infra.diagnostics.setEnabled(true);
    return services;
  }

  test('configFromEnvironment uses the defaults without build defines', () {
    final config = AppStartup.configFromEnvironment();

    expect(config.healthSyncEnabled, isTrue);
    expect(config.crashReportingDsn, isEmpty);
    expect(config.cloudBaseUrl, isEmpty);
    expect(
      config.allowedTileServerHosts,
      AppConfig.parseTileServerHostAllowlist(''),
    );
  });

  test('launchContext describes the build and the device', () async {
    final context = await AppStartup.launchContext(
      const PackageInfoService(),
      DeviceInfoService(),
    );

    expect(context['appVersion'], '1.2.3+45');
    expect(context['buildMode'], 'debug');
    expect(context['platform'], Platform.operatingSystem);
    expect(context['osVersion'], isA<String>());
    expect(DateTime.parse(context['launchedAt']! as String).isUtc, isTrue);
  });

  test('launchContext falls back when the package lookup fails', () async {
    final context = await AppStartup.launchContext(
      const _FailingPackageInfoService(),
      DeviceInfoService(),
    );

    expect(context['appVersion'], 'unknown');
  });

  test('prepare records the launch in diagnostics', () async {
    final services = await servicesWithDiagnostics();

    await AppStartup(services).prepare();

    final report = await services.infra.diagnostics.readReport();
    expect(report!.context['appVersion'], '1.2.3+45');
    expect(
      report.breadcrumbs.map((breadcrumb) => breadcrumb.event),
      contains(DiagnosticsEvents.appStarted),
    );
  });

  test('prepare still finishes when diagnostics cannot start', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          _pathProviderChannel,
          (_) async => throw PlatformException(code: 'unavailable'),
        );
    final services = AppServices(
      config: const AppConfig(healthSyncEnabled: false),
    );

    await expectLater(AppStartup(services).prepare(), completes);
    expect(services.infra.diagnostics.isEnabled, isFalse);
  });

  test('prepare trusts the installed certificates first', () async {
    // Crash reporting, which may connect to a server, starts together with
    // the preferences, one of which asks for the device's units.
    final calls = <String>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in [
      UserCertificateService.channelName,
      'endurain/device_settings',
    ]) {
      final channel = MethodChannel(name);
      messenger.setMockMethodCallHandler(channel, (_) async {
        calls.add(name);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    }

    await AppStartup(
      AppServices(config: const AppConfig(healthSyncEnabled: false)),
    ).prepare();

    expect(calls, [
      UserCertificateService.channelName,
      'endurain/device_settings',
    ]);
  });

  test('recordUncaughtError records a root-zone error', () async {
    final services = await servicesWithDiagnostics();

    AppStartup(services)
        .recordUncaughtError(StateError('escaped'), StackTrace.current);

    final report = await services.infra.diagnostics.readReport();
    expect(report!.errors.single.source, DiagnosticsSources.rootZone);
  });

  test('installErrorHandlers records framework and platform errors', () async {
    final previousFlutterHandler = FlutterError.onError;
    final previousPlatformHandler = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = previousFlutterHandler;
      PlatformDispatcher.instance.onError = previousPlatformHandler;
    });
    final services = await servicesWithDiagnostics();

    AppStartup(services).installErrorHandlers();
    // Keep the framework's console dump of the reported error out of the
    // test output; the handler under test still runs.
    final presentError = FlutterError.presentError;
    FlutterError.presentError = (_) {};
    addTearDown(() => FlutterError.presentError = presentError);
    FlutterError.onError!(
      FlutterErrorDetails(exception: StateError('framework')),
    );
    final handled = PlatformDispatcher.instance.onError!(
      StateError('platform'),
      StackTrace.current,
    );

    expect(handled, isFalse);
    final report = await services.infra.diagnostics.readReport();
    expect(
      report!.errors.map((error) => error.source),
      containsAll([
        DiagnosticsSources.flutter,
        DiagnosticsSources.platformDispatcher,
      ]),
    );
  });

  test(
    'installErrorHandlers keeps errors off the console in release builds',
    () async {
      final previousFlutterHandler = FlutterError.onError;
      final previousPlatformHandler = PlatformDispatcher.instance.onError;
      final presentError = FlutterError.presentError;
      addTearDown(() {
        FlutterError.onError = previousFlutterHandler;
        PlatformDispatcher.instance.onError = previousPlatformHandler;
        FlutterError.presentError = presentError;
      });
      final presented = <FlutterErrorDetails>[];
      FlutterError.presentError = presented.add;
      final services = await servicesWithDiagnostics();

      AppStartup(services, logErrorsToConsole: false).installErrorHandlers();
      FlutterError.onError!(
        FlutterErrorDetails(exception: StateError('framework')),
      );
      final handled = PlatformDispatcher.instance.onError!(
        StateError('platform'),
        StackTrace.current,
      );

      // Neither the framework nor the engine prints them: an error's text can
      // hold what diagnostics redact, and a release build's log is readable
      // over adb. Both still reach diagnostics.
      expect(presented, isEmpty);
      expect(handled, isTrue);
      final report = await services.infra.diagnostics.readReport();
      expect(
        report!.errors.map((error) => error.source),
        containsAll([
          DiagnosticsSources.flutter,
          DiagnosticsSources.platformDispatcher,
        ]),
      );
    },
  );

  test('runHealthBackgroundSync runs the sync and reports back', () async {
    final reports = <Object?>[];
    const channel = MethodChannel(
      HealthBackgroundSyncChannelContract.channelName,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method ==
              HealthBackgroundSyncChannelContract.reportFinished) {
            reports.add(call.arguments);
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    final services = await servicesWithDiagnostics();

    await AppStartup(services).runHealthBackgroundSync();

    // Signed out, the pass has nothing to import and still reports back, so
    // the platform can destroy the headless engine.
    expect(reports, hasLength(1));
    expect(
      (reports.single!
          as Map<Object?, Object?>)[HealthBackgroundSyncChannelContract
          .argSucceeded],
      isA<bool>(),
    );
  });

  test('runHealthBackgroundSync trusts the installed certificates '
      'before the sync', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const certificates = MethodChannel(UserCertificateService.channelName);
    const backgroundSync = MethodChannel(
      HealthBackgroundSyncChannelContract.channelName,
    );
    final asked = Completer<void>();
    final answer = Completer<Object?>();
    var reports = 0;
    messenger
      ..setMockMethodCallHandler(certificates, (_) {
        asked.complete();
        return answer.future;
      })
      ..setMockMethodCallHandler(backgroundSync, (call) async {
        if (call.method == HealthBackgroundSyncChannelContract.reportFinished) {
          reports++;
        }
        return null;
      });
    addTearDown(() {
      messenger
        ..setMockMethodCallHandler(certificates, null)
        ..setMockMethodCallHandler(backgroundSync, null);
    });
    final services = await servicesWithDiagnostics();

    final run = AppStartup(services).runHealthBackgroundSync();
    await asked.future.timeout(const Duration(seconds: 2));
    await pumpEventQueue();
    expect(reports, 0);

    answer.complete(<String>[]);
    await run;
    expect(reports, 1);
  });
}

class _FailingPackageInfoService extends PackageInfoService {
  const _FailingPackageInfoService();

  @override
  Future<PackageInfo> fromPlatform() =>
      Future.error(PlatformException(code: 'unavailable'));
}
