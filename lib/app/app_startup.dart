import 'dart:async';
import 'dart:io';

import 'package:endurain/app/app_services.dart';
import 'package:endurain/core/auth/fresh_install_session_guard.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/services/platform/device_info_service.dart';
import 'package:endurain/core/services/platform/package_info_service.dart';
import 'package:flutter/foundation.dart';

/// The launch steps of the app and of the headless health-sync engine, run
/// by `main.dart` around `runApp`.
///
/// Every step that reads storage or a platform channel is bounded and
/// best-effort: a failing or stalled keychain, preference store or plugin must
/// never keep the app from reaching `runApp`, nor a background sync from
/// reporting back.
class AppStartup {
  AppStartup(this._services, {this._logErrorsToConsole = kDebugMode});

  final AppServices _services;

  /// Whether framework and platform errors are also printed to the console.
  /// Only debug builds print them: the printed text skips the redaction
  /// diagnostics apply, and a release build's log is readable over adb.
  final bool _logErrorsToConsole;

  static const Duration _stepTimeout = Duration(seconds: 3);
  static const Duration _crashReportingTimeout = Duration(seconds: 5);
  static const Duration _contextTimeout = Duration(seconds: 2);

  /// Runtime configuration, from the values the build defines.
  static AppConfig configFromEnvironment() {
    return AppConfig(
      healthSyncEnabled: const bool.fromEnvironment(
        'ENABLE_HEALTH_SYNC',
        defaultValue: true,
      ),
      // Managed diagnostics DSN, injected at build time by the official CI via
      // `--dart-define=ENDURAIN_CRASH_REPORTING_DSN=...`. Source and F-Droid
      // builds omit it, so no fork points its opt-in crash reports at the
      // Endurain-operated endpoint by default. An empty value means "no
      // managed default", which keeps remote reporting inactive.
      crashReportingDsn: const String.fromEnvironment(
        'ENDURAIN_CRASH_REPORTING_DSN',
      ),
      // Origin of the managed ("Endurain Cloud") service. No managed service
      // exists yet, so every current build leaves this empty and treats every
      // origin as a user-chosen self-hosted instance. Setting it must be
      // paired with the OS-level pins in the Android network security config
      // and the iOS Info.plist.
      cloudBaseUrl: const String.fromEnvironment('ENDURAIN_CLOUD_BASE_URL'),
      allowedTileServerHosts: AppConfig.parseTileServerHostAllowlist(
        const String.fromEnvironment('ENDURAIN_ALLOWED_TILE_HOSTS'),
      ),
    );
  }

  /// Everything that must finish before the first frame: the fresh-install
  /// session check, diagnostics, the legacy account hint and the persisted
  /// preferences the first screens read.
  Future<void> prepare() async {
    final infra = _services.infra;

    // A reinstalled iOS app must not start signed in with the keychain left
    // behind by the previous install. This runs before anything reads the
    // preferences or the session, since the first preference access records
    // state that makes a fresh install look like an upgrade.
    await _bestEffort(
      () => FreshInstallSessionGuard(
        preferences: infra.preferences,
        secureStorage: infra.secureStorage,
      ).run(),
      _stepTimeout,
    );

    // The diagnostics store reads preferences and local files.
    await _bestEffort(infra.diagnostics.initialize, _stepTimeout);
    final context = await launchContext(infra.packageInfo, infra.deviceInfo);
    infra.diagnostics
      ..setContext(context)
      ..recordBreadcrumbSync(
        DiagnosticsEvents.appStarted,
        details: {'version': context['appVersion']},
      );

    // Before anything reaches a server, which may need one of them. It never
    // throws.
    await infra.userCertificates.trustInstalled();

    // Before anything reaches the server: a v0.21 server refuses the tokens
    // of a session stored before its upgrade, and the app then clears it.
    // Remember which pre-v0.21 account it was so its local data can follow
    // the account to its new id at the next sign-in. It never throws.
    await _services.legacyProfileAdoption.captureLegacyHint().timeout(
      _stepTimeout,
      onTimeout: () {},
    );

    // The persisted preferences below are independent of each other, so
    // they load together instead of one after the other.
    await Future.wait([
      // The persisted language (BCP 47), so the UI starts in the user's
      // chosen locale rather than flashing the system one.
      infra.localeController.load(),
      // The unit preference, so stats never flash metric before switching
      // to imperial.
      infra.measurementSystemController.load(),
      // The audio-announcement preference, so a recording started before the
      // settings screen is ever opened still uses the user's saved choice.
      _services.activity.audioAnnouncementSettingsController.load(),
      // The split length, read from the announcement settings the first time
      // after an update, and used by the on-screen splits and announcements.
      _services.activity.splitSettingsController.load(),
      // The favorite activity types, listed first by the activity picker and
      // sent to the watches.
      _services.activity.favoriteActivityTypesController.load(),
      // Remote crash reporting, only if the user previously opted in. No-op
      // (and no network) otherwise; it reads preferences and may start a
      // network transport.
      _bestEffort(
        infra.crashReporting.initializeIfEnabled,
        _crashReportingTimeout,
      ),
    ]);
  }

  /// Routes framework and platform errors to local diagnostics and to remote
  /// crash reporting (a no-op unless the user opted in). Outside debug builds
  /// a platform error is reported handled, so the engine does not print it.
  void installErrorHandlers() {
    final diagnostics = _services.infra.diagnostics;
    FlutterError.onError = (details) {
      if (_logErrorsToConsole) {
        FlutterError.presentError(details);
      }
      diagnostics.recordFlutterErrorSync(details);
      _reportCrash(
        details.exception,
        details.stack ?? StackTrace.empty,
        DiagnosticsSources.flutter,
      );
    };
    PlatformDispatcher.instance.onError = (error, stackTrace) {
      diagnostics.recordErrorSync(
        error,
        stackTrace,
        source: DiagnosticsSources.platformDispatcher,
      );
      _reportCrash(error, stackTrace, DiagnosticsSources.platformDispatcher);
      return !_logErrorsToConsole;
    };
  }

  /// Records an error that escaped to the root zone, which runs outside the
  /// widget tree.
  void recordUncaughtError(Object error, StackTrace stackTrace) {
    _services.infra.diagnostics.recordErrorSync(
      error,
      stackTrace,
      source: DiagnosticsSources.rootZone,
    );
    _reportCrash(error, stackTrace, DiagnosticsSources.rootZone);
  }

  /// Starts the work that runs once the first frame is scheduled. Each step is
  /// self-guarded and inert where its platform support is missing.
  void startBackgroundWork() {
    // Reconnect any remembered heart-rate, power, and cadence sensors so they
    // are ready before the user starts recording. Touching each coordinator
    // also starts it listening for Bluetooth becoming ready.
    unawaited(_services.sensors.reconnectRemembered(activateBluetooth: true));
    // Run the automatic health imports the platform starts in the background
    // while the app is running on this engine, instead of on a headless one.
    unawaited(_services.health.listenForBackgroundSync());
    // Save recordings whose save to Health is still pending, asking for access
    // once if one waits for it: app resume alone would miss a cold launch.
    unawaited(_services.health.saveQueue.drainAskingForAccess());
    // Pull any workout a paired companion watch finished while the app was
    // not running. Touching the coordinator also starts it listening for
    // watch push events; app resume alone would miss a cold launch.
    unawaited(_services.watch.companion.syncPendingSessions());
    // Send the auto-pause choice the watch apps follow; the watch keeps the
    // latest one, and a change made in the settings is sent right away.
    unawaited(_services.watch.companion.publishSettings());
  }

  /// The headless engine's whole job: import new health workouts without UI,
  /// then report back so the platform can destroy the engine.
  Future<void> runHealthBackgroundSync() async {
    final diagnostics = _services.infra.diagnostics;
    await _bestEffort(diagnostics.initialize, _stepTimeout);
    await _services.infra.userCertificates.trustInstalled();
    final succeeded = await _services.health.runBackgroundSync();
    await _bestEffort(diagnostics.flush, _stepTimeout);
    await _services.health.reportBackgroundSyncFinished(succeeded: succeeded);
  }

  /// The report header for this launch: which build, on which device and OS.
  /// Both lookups run at once and are bounded and best-effort, so a slow
  /// platform channel cannot delay startup by more than [_contextTimeout].
  static Future<Map<String, Object?>> launchContext(
    PackageInfoService packageInfo,
    DeviceInfoService deviceInfo,
  ) async {
    final (version, device) = await (
      packageInfo
          .fromPlatform()
          .then<String?>((info) => '${info.version}+${info.buildNumber}')
          .timeout(_contextTimeout)
          .catchError((Object _) => null),
      deviceInfo
          .diagnosticsSummary()
          .timeout(_contextTimeout)
          .catchError((Object _) => const <String, Object?>{}),
    ).wait;
    return {
      'appVersion': version ?? 'unknown',
      'buildMode': kReleaseMode
          ? 'release'
          : kProfileMode
          ? 'profile'
          : 'debug',
      'platform': Platform.operatingSystem,
      // Dart's own OS string, kept only when the device lookup failed: on
      // Android it is a kernel version, not the Android release.
      'osVersion': Platform.operatingSystemVersion,
      ...device,
      'launchedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  void _reportCrash(Object error, StackTrace stackTrace, String source) {
    unawaited(
      _services.infra.crashReporting.recordError(
        error,
        stackTrace,
        source: source,
      ),
    );
  }

  /// Runs [step] within [timeout], ignoring its failure or stall: the step is
  /// optional for the launch that runs it.
  static Future<void> _bestEffort(
    Future<void> Function() step,
    Duration timeout,
  ) async {
    try {
      await step().timeout(timeout);
    } catch (_) {}
  }
}
