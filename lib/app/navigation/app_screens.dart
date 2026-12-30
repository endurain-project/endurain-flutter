import 'dart:async';

import 'package:endurain/app/app_services.dart';
import 'package:endurain/features/activity/controllers/auto_pause_settings_controller.dart';
import 'package:endurain/features/activity/controllers/health_heart_rate_settings_controller.dart';
import 'package:endurain/features/activity/controllers/recording_screen_settings_controller.dart';
import 'package:endurain/features/activity/controllers/recording_start_controller.dart';
import 'package:endurain/features/activity/controllers/start_countdown_settings_controller.dart';
import 'package:endurain/features/activity/screens/activity_details_screen.dart';
import 'package:endurain/features/activity/screens/activity_history_screen.dart';
import 'package:endurain/features/activity/screens/audio_announcement_settings_screen.dart';
import 'package:endurain/features/activity/screens/auto_pause_settings_screen.dart';
import 'package:endurain/features/activity/screens/favorite_activity_types_settings_screen.dart';
import 'package:endurain/features/activity/screens/recording_screen_settings_screen.dart';
import 'package:endurain/features/activity/screens/split_settings_screen.dart';
import 'package:endurain/features/activity/screens/start_countdown_settings_screen.dart';
import 'package:endurain/features/activity/widgets/activity_recording_overlay.dart';
import 'package:endurain/features/activity/widgets/health_heart_rate_setting.dart';
import 'package:endurain/features/auth/controllers/account_deletion_controller.dart';
import 'package:endurain/features/auth/controllers/auth_session_controller.dart';
import 'package:endurain/features/auth/controllers/login_controller.dart';
import 'package:endurain/features/auth/controllers/sign_up_controller.dart';
import 'package:endurain/features/auth/screens/delete_account_screen.dart';
import 'package:endurain/features/auth/screens/login_screen.dart';
import 'package:endurain/features/auth/services/auth_coordinator.dart';
import 'package:endurain/features/auth/services/sign_up_service.dart';
import 'package:endurain/features/auth/widgets/server_banner.dart';
import 'package:endurain/features/health/screens/daily_health_data_screen.dart';
import 'package:endurain/features/health/screens/health_access_screen.dart';
import 'package:endurain/features/health/screens/health_sync_screen.dart';
import 'package:endurain/features/health/widgets/health_data_import_tile.dart';
import 'package:endurain/features/health_records/screens/health_records_screen.dart';
import 'package:endurain/features/map/controllers/tile_server_settings_controller.dart';
import 'package:endurain/features/map/screens/map_screen.dart';
import 'package:endurain/features/map/screens/tile_server_settings_screen.dart';
import 'package:endurain/features/sensors/models/sensor_bluetooth_state.dart';
import 'package:endurain/features/sensors/screens/sensor_settings_screen.dart';
import 'package:endurain/features/settings/controllers/settings_controller.dart';
import 'package:endurain/features/settings/models/bluetooth_access_state.dart';
import 'package:endurain/features/settings/repositories/server_settings_repository.dart';
import 'package:endurain/features/settings/screens/device_access_screen.dart';
import 'package:endurain/features/settings/screens/diagnostics_screen.dart';
import 'package:endurain/features/settings/screens/language_settings_screen.dart';
import 'package:endurain/features/settings/screens/server_settings_screen.dart';
import 'package:endurain/features/settings/screens/settings_destinations.dart';
import 'package:endurain/features/settings/screens/settings_screen.dart';
import 'package:endurain/features/settings/screens/units_settings_screen.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/widgets.dart';

/// Builds every screen the app shows, handing each only the dependencies it
/// declares.
///
/// This is the one place screens meet [AppServices]: a screen's constructor
/// lists what it really uses (a controller, a repository, a factory), so a
/// feature never reaches into the whole service graph. Wiring a new
/// dependency into a screen means editing it here, not the screen.
class AppScreens {
  const AppScreens(this._services, {required this._signInAgain});

  final AppServices _services;

  /// Ends the session, keeps the data on this phone, and opens the login
  /// screen.
  final Future<void> Function() _signInAgain;

  /// The map tab, with the recording overlay laid over it.
  Widget map(BuildContext context) {
    final activity = _services.activity;
    return MapScreen(
      activityController: activity.recordingController,
      locationService: _services.infra.location,
      urlLauncher: _services.infra.urlLauncher,
      mapSettings: _services.createMapSettingsRepository(),
      sensorServices: _services.sensors.services,
      // The real app resumes a recording the OS killed mid-activity.
      recoverActiveRecordingOnOpen: true,
      recordingOverlayBuilder:
          (
            context,
            controller, {
            required trailingReservedWidth,
            required docked,
          }) => ActivityRecordingOverlay(
            controller: controller,
            trailingReservedWidth: trailingReservedWidth,
            docked: docked,
            createStartController: () => RecordingStartController(
              recording: controller,
              countdownSettings: activity.startCountdownSettings,
              platform: activity.startCountdownPlatform,
              healthHeartRate: activity.healthHeartRate,
            ),
            readAudioAnnouncementSettings: () =>
                activity.audioAnnouncementSettingsController.settings,
            readSplitSettings: () => activity.splitSettingsController.settings,
            readFavoriteActivityTypes: () =>
                activity.favoriteActivityTypesController.favorites.types,
            historyBuilder: activityHistory,
          ),
    );
  }

  /// [child] with the strip about the server: the warning while the
  /// signed-in server is older than this app supports, the hint to sign in
  /// (which runs [onSignIn]) while [session] has no server.
  Widget serverBanner({
    required AuthSessionController session,
    required VoidCallback onSignIn,
    required Widget child,
  }) {
    return ServerBanner(
      session: session,
      compatibility: _services.auth.serverCompatibility,
      onSignIn: onSignIn,
      child: child,
    );
  }

  /// The health tab. [onSignIn] is what a guest's sign-in button does.
  Widget healthRecords(
    BuildContext context, {
    required bool isGuest,
    VoidCallback? onSignIn,
  }) {
    final healthRecords = _services.healthRecords;
    final compatibility = _services.auth.serverCompatibility;
    final dailyImport = _services.health.dailyImport;
    void openImport() =>
        unawaited(adaptivePush<void>(context, dailyHealthData));
    return ListenableBuilder(
      listenable: Listenable.merge([compatibility, dailyImport.status]),
      builder: (context, _) {
        final status = dailyImport.status.value;
        return HealthRecordsScreen(
          createController: healthRecords.createOverviewController,
          repositories: healthRecords.repositories,
          isGuest: isGuest,
          onSignIn: onSignIn,
          unsupportedServerVersion: compatibility.unsupportedVersion,
          importTile: status.isSupported
              ? HealthDataImportTile(
                  status: status,
                  storeName: dailyImport.storeName,
                  onOpen: openImport,
                )
              : null,
          importButton: status.isSupported
              ? AdaptiveButton(
                  label: AppLocalizations.of(context)!
                      .healthDataImportFrom(dailyImport.storeName),
                  onPressed: openImport,
                  expand: true,
                )
              : null,
        );
      },
    );
  }

  /// The settings tab. [onLogout] is forwarded to the server settings page,
  /// [onSignIn] is what a guest's "connect a server" entry does.
  Widget settings(
    BuildContext context, {
    required bool isGuest,
    VoidCallback? onLogout,
    VoidCallback? onSignIn,
  }) {
    final infra = _services.infra;
    return SettingsScreen(
      destinations: _settingsDestinations(onLogout, isGuest: isGuest),
      localeController: infra.localeController,
      urlLauncherService: infra.urlLauncher,
      healthSyncEnabled: _services.config.healthSyncEnabled,
      isGuest: isGuest,
      onSignIn: onSignIn,
      createController: () => SettingsController(
        packageInfoService: infra.packageInfo,
        secureStorage: infra.secureStorage,
        connectionChanges: _services.connectionChanges,
      ),
    );
  }

  /// The login route.
  Widget login({VoidCallback? onLoginSuccess, VoidCallback? onCancel}) {
    final infra = _services.infra;
    final auth = _services.auth;
    return LoginScreen(
      onLoginSuccess: onLoginSuccess,
      onCancel: onCancel,
      urlLauncherService: infra.urlLauncher,
      createSignUpController: (serverUrl, settings) => SignUpController(
        signUpService: SignUpService(
          http: auth.http,
          config: _services.config,
          endpoints: infra.endpoints,
        ),
        serverUrl: serverUrl,
        serverSettings: settings,
      ),
      createController: () => LoginController(
        authCoordinator: AuthCoordinator(
          authService: auth.service,
          ssoService: auth.sso,
          serverDiscoveryService: auth.serverDiscovery,
          serverSettingsService: auth.serverSettings,
          serverVersionService: auth.serverVersion,
        ),
        appLinksService: infra.appLinks,
        saveServerSettings: _services
            .createMapSettingsRepository()
            .saveFromServerSettings,
        config: _services.config,
        diagnostics: infra.diagnostics,
      ),
    );
  }

  /// The local activity history, opened from Settings and from a finished
  /// recording.
  Widget activityHistory(BuildContext context) {
    return ActivityHistoryScreen(
      urlLauncher: _services.infra.urlLauncher,
      createController: _services.createLocalActivityHistoryController,
      mapSettingsRepository: _services.createMapSettingsRepository(),
    );
  }

  /// Maps the sensors feature's Bluetooth state onto what the Device access
  /// screen shows, so `settings` never imports `sensors`.
  Future<BluetoothAccessState> _bluetoothAccess(
    Future<SensorBluetoothState> Function() read,
  ) async {
    return switch (await read()) {
      SensorBluetoothState.ready => BluetoothAccessState.ready,
      SensorBluetoothState.off => BluetoothAccessState.off,
      SensorBluetoothState.unauthorized => BluetoothAccessState.blocked,
      SensorBluetoothState.unsupported => BluetoothAccessState.unavailable,
      SensorBluetoothState.unknown => BluetoothAccessState.notDetermined,
    };
  }

  /// The import of steps, sleep, weight and water. It sends them to a server,
  /// so it is not offered to guests.
  Widget dailyHealthData(BuildContext context) => DailyHealthDataScreen(
    createController: _services.health.createDailyDataController,
    onSignInAgain: _signInAgain,
  );

  SettingsDestinations _settingsDestinations(
    VoidCallback? onLogout, {
    required bool isGuest,
  }) {
    final infra = _services.infra;
    final activity = _services.activity;
    final sensors = _services.sensors;
    final health = _services.health;
    final healthSyncEnabled = _services.config.healthSyncEnabled;
    Widget healthSync(BuildContext context) => HealthSyncScreen(
      createController: health.createSyncController,
      // Standalone (not beside a history list), so it owns its controller.
      activityDetailsBuilder: (context, recordId) => ActivityDetailsScreen(
        recordId: recordId,
        urlLauncher: infra.urlLauncher,
        createController: _services.createLocalActivityHistoryController,
      ),
    );
    // The import uploads to a server, so a guest's Health screen leaves it
    // out.
    Widget healthAccess(BuildContext context) => HealthAccessScreen(
      createController: health.createAccessController,
      importScreen: isGuest ? null : healthSync,
    );

    return SettingsDestinations(
      serverSettings: (context) => ServerSettingsScreen(
        onLogout: onLogout,
        repository: ServerSettingsRepository(
          storage: infra.secureStorage,
          authService: _services.auth.service,
          sessionStore: _services.auth.session,
          logoutAndDeleteLocalData:
              _services.localDataDeletion.signOutAndDelete,
        ),
        deleteAccount: onLogout == null
            ? null
            : (context) => DeleteAccountScreen(
                urlLauncherService: infra.urlLauncher,
                onAccountDeleted: onLogout,
                createController: () => AccountDeletionController(
                  service: _services.auth.accountDeletion,
                  isRecordingInProgress: activity.hasRecordingInProgress,
                  signOutAndDeleteLocalData:
                      _services.localDataDeletion.signOutAndDelete,
                ),
              ),
      ),
      language: (context) =>
          LanguageSettingsScreen(localeController: infra.localeController),
      units: (context) =>
          UnitsSettingsScreen(controller: infra.measurementSystemController),
      tileServer: (context) => TileServerSettingsScreen(
        createController: () => TileServerSettingsController(
          repository: _services.createMapSettingsRepository(),
          config: _services.config,
          loadServerUrl: infra.secureStorage.getServerUrl,
        ),
      ),
      startCountdown: (context) => StartCountdownSettingsScreen(
        createController: () => StartCountdownSettingsController(
          repository: activity.startCountdownSettings,
        ),
      ),
      autoPause: (context) => AutoPauseSettingsScreen(
        createController: () => AutoPauseSettingsController(
          repository: activity.autoPauseSettings,
          onSaved: () async {
            await activity.recordingController.applyAutoPauseSettings();
            await _services.watch.companion.publishSettings();
          },
        ),
      ),
      recordingScreen: (context) => RecordingScreenSettingsScreen(
        createController: () => RecordingScreenSettingsController(
          repository: activity.recordingScreenSettings,
        ),
      ),
      splits: (context) =>
          SplitSettingsScreen(controller: activity.splitSettingsController),
      favoriteActivities: (context) => FavoriteActivityTypesSettingsScreen(
        controller: activity.favoriteActivityTypesController,
      ),
      audioAnnouncements: (context) => AudioAnnouncementSettingsScreen(
        controller: activity.audioAnnouncementSettingsController,
        splitSettings: activity.splitSettingsController,
      ),
      sensors: (context) => SensorSettingsScreen(
        heartRateService: sensors.heartRate,
        powerService: sensors.power,
        cadenceService: sensors.cadence,
        openAppSettings: infra.location.openAppSettings,
        heartRateSetting: HealthHeartRateSetting(
          createController: () => HealthHeartRateSettingsController(
            policy: activity.healthHeartRate,
          ),
        ),
      ),
      health: healthAccess,
      healthSync: healthSync,
      dailyHealthData: dailyHealthData,
      activityHistory: activityHistory,
      deviceAccess: (context) => DeviceAccessScreen(
        locationService: infra.location,
        createHealthController: health.createAccessController,
        healthAccess: healthAccess,
        healthSyncEnabled: healthSyncEnabled,
        checkBluetoothAccess: () =>
            _bluetoothAccess(sensors.heartRate.currentBluetoothState),
        requestBluetoothAccess: () async {
          await sensors.heartRate.ensurePermissions();
          return _bluetoothAccess(sensors.heartRate.currentBluetoothState);
        },
      ),
      diagnostics: (context) => DiagnosticsScreen(
        diagnostics: infra.diagnostics,
        crashReporting: infra.crashReporting,
      ),
    );
  }
}
