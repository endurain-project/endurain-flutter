import 'package:endurain/app/app_infrastructure.dart';
import 'package:endurain/app/modules/activity_module.dart';
import 'package:endurain/app/modules/auth_module.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/core/utils/sqlite_database_handle.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/controllers/health_access_controller.dart';
import 'package:endurain/features/health/controllers/health_sync_controller.dart';
import 'package:endurain/features/health/repositories/health_import_database.dart';
import 'package:endurain/features/health/repositories/health_import_repository.dart';
import 'package:endurain/features/health/repositories/health_metric_repository.dart';
import 'package:endurain/features/health/repositories/health_metric_settings_repository.dart';
import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/repositories/health_sync_settings_repository.dart';
import 'package:endurain/features/health/repositories/sqflite_health_import_store.dart';
import 'package:endurain/features/health/repositories/sqflite_health_metric_store.dart';
import 'package:endurain/features/health/repositories/sqflite_health_save_store.dart';
import 'package:endurain/features/health/services/health_access_adapter.dart';
import 'package:endurain/features/health/services/health_access_service.dart';
import 'package:endurain/features/health/services/health_auto_sync_service.dart';
import 'package:endurain/features/health/services/health_background_sync_adapter.dart';
import 'package:endurain/features/health/services/health_connect_app_name_channel.dart';
import 'package:endurain/features/health/services/health_metric_adapter.dart';
import 'package:endurain/features/health/services/health_metric_import_service.dart';
import 'package:endurain/features/health/services/health_metric_reader.dart';
import 'package:endurain/features/health/services/health_metric_sender.dart';
import 'package:endurain/features/health/services/health_package_access_adapter.dart';
import 'package:endurain/features/health/services/health_package_metric_adapter.dart';
import 'package:endurain/features/health/services/health_package_platform_adapter.dart';
import 'package:endurain/features/health/services/health_package_workout_save_adapter.dart';
import 'package:endurain/features/health/services/health_platform_adapter.dart';
import 'package:endurain/features/health/services/health_save_queue.dart';
import 'package:endurain/features/health/services/health_sync_service.dart';
import 'package:endurain/features/health/services/health_workout_changes_reader.dart';
import 'package:endurain/features/health/services/health_workout_file_builder.dart';
import 'package:endurain/features/health/services/health_workout_save_adapter.dart';
import 'package:endurain/features/health/services/heart_rate_series_reader.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:health/health.dart';

/// Wires the Health platform sync feature (Apple HealthKit / Android Health
/// Connect): import provenance, sync settings, the sync and automatic-import
/// services, the background trigger, the route-owned sync controller, and
/// the save of recordings to Health.
///
/// Depends on [AppInfrastructure], [AuthModule] (for the active connection
/// profile), and [ActivityModule] (imported workouts become local activities
/// fed into the shared upload queue).
class HealthModule {
  HealthModule({
    required AppInfrastructure infra,
    required AuthModule auth,
    required ActivityModule activity,
    Future<bool> Function(String sourceId)? isRecordedElsewhere,
    VoidCallback? onDailyDataImported,
  }) : _infra = infra,
       _auth = auth,
       _activity = activity,
       _isRecordedElsewhere = isRecordedElsewhere,
       _onDailyDataImported = onDailyDataImported;

  final AppInfrastructure _infra;
  final AuthModule _auth;
  final ActivityModule _activity;
  final Future<bool> Function(String sourceId)? _isRecordedElsewhere;

  /// Called when an import changed the daily health data on the server.
  final VoidCallback? _onDailyDataImported;

  late final HealthSyncSettingsRepository syncSettings =
      HealthSyncSettingsRepository(
        preferences: _infra.preferences,
        storage: _infra.secureStorage,
      );

  /// What was imported, of workouts and of daily health data.
  late final SqliteDatabaseHandle _importDatabase = healthImportDatabase();

  late final HealthImportRepository importRepository = HealthImportRepository(
    store: SqfliteHealthImportStore(database: _importDatabase),
  );

  late final HealthPlatformAdapter _platformAdapter = createPlatformAdapter();

  late final HealthSyncService syncService = HealthSyncService(
    adapter: _platformAdapter,
    access: _accessAdapter,
    importRepository: importRepository,
    localActivities: _activity.localActivities,
    uploadQueue: _activity.uploadQueue,
    fileBuilder: const HealthWorkoutFileBuilder(),
    syncSettings: syncSettings,
    diagnostics: _infra.diagnostics,
    healthSyncEnabled: _infra.config.healthSyncEnabled,
    activeConnectionProfile: _auth.session.getConnectionProfile,
    isRecordedElsewhere: _isRecordedElsewhere,
  );

  late final HealthBackgroundSyncAdapter _backgroundSync = isMobilePlatform
      ? const MethodChannelHealthBackgroundSyncAdapter()
      : const UnsupportedHealthBackgroundSyncAdapter();

  late final HealthAutoSyncService autoSyncService = HealthAutoSyncService(
    syncService: syncService,
    adapter: _platformAdapter,
    background: _backgroundSync,
    settings: syncSettings,
    importRepository: importRepository,
    dailyImport: dailyImport,
    dailySettings: _dailySettings,
    uploadQueue: _activity.uploadQueue,
    diagnostics: _infra.diagnostics,
    healthSyncEnabled: _infra.config.healthSyncEnabled,
    activeConnectionProfile: _auth.session.getConnectionProfile,
  );

  late final HealthMetricSettingsRepository _dailySettings =
      HealthMetricSettingsRepository(
        preferences: _infra.preferences,
        storage: _infra.secureStorage,
      );

  late final HealthMetricRepository _dailyRepository = HealthMetricRepository(
    store: SqfliteHealthMetricStore(database: _importDatabase),
  );

  /// The import of steps, sleep, weight and water. Lives as long as the app;
  /// its `status` is what the Health tab and the import screen show.
  late final HealthMetricImportService dailyImport = HealthMetricImportService(
    adapter: _metricAdapter,
    reader: HealthMetricReader(adapter: _metricAdapter),
    sender: HealthMetricSender(
      apiClient: _auth.apiClient,
      endpoints: _infra.endpoints,
      ensureServerSupported: _auth.serverCompatibility.ensureSupported,
    ),
    repository: _dailyRepository,
    settings: _dailySettings,
    sdkStatus: _platformAdapter.getSdkStatus,
    activeConnectionProfile: _auth.session.getConnectionProfile,
    diagnostics: _infra.diagnostics,
    healthSyncEnabled: _infra.config.healthSyncEnabled,
    onServerChanged: _onDailyDataImported,
  );

  late final HealthMetricAdapter _metricAdapter = isMobilePlatform
      ? HealthPackageMetricAdapter(
          hasHistoryAccess: _platformAdapter.hasHistoryAccess,
          // Apple Health gives the name of an app itself.
          androidAppName: defaultTargetPlatform == TargetPlatform.iOS
              ? null
              : const HealthConnectAppNameChannel().nameOf,
          diagnostics: _infra.diagnostics,
        )
      : const UnsupportedHealthMetricAdapter();

  /// Makes this (the app's) engine run the background syncs the platform
  /// starts while the app is running, instead of a headless engine.
  Future<void> listenForBackgroundSync() {
    return _backgroundSync.listen(autoSyncService.syncInBackground);
  }

  /// Runs the one background sync a headless engine was started for.
  /// Returns whether it ran without failures; it never throws.
  Future<bool> runBackgroundSync() => autoSyncService.syncInBackground();

  /// Tells the platform the headless engine's sync is over, so it can be
  /// destroyed.
  Future<void> reportBackgroundSyncFinished({required bool succeeded}) {
    return _backgroundSync.reportFinished(succeeded: succeeded);
  }

  late final HealthSaveSettingsRepository saveSettings =
      HealthSaveSettingsRepository(preferences: _infra.preferences);

  late final HealthWorkoutSaveAdapter _workoutSaveAdapter =
      isMobilePlatform && _infra.config.healthSyncEnabled
      ? HealthPackageWorkoutSaveAdapter()
      : const UnsupportedHealthWorkoutSaveAdapter();

  /// Saves recordings to Health. After a pass that saved or dropped saves,
  /// the upload queue deletes the activity files it kept for them.
  late final HealthSaveQueue saveQueue = HealthSaveQueue(
    store: SqfliteHealthSaveStore(),
    settings: saveSettings,
    adapter: _workoutSaveAdapter,
    requestAccess: accessService.requestAccess,
    canSave: accessService.canSave,
    isAppOnScreen: () =>
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
    localActivities: _activity.localActivities,
    onSavesSettled: _activity.uploadQueue.drain,
    diagnostics: _infra.diagnostics,
  );

  /// The access to Health, shared by saving and importing.
  late final HealthAccessService accessService = HealthAccessService(
    platform: _platformAdapter,
    access: _accessAdapter,
    saveSettings: saveSettings,
    activeConnectionProfile: _auth.session.getConnectionProfile,
    diagnostics: _infra.diagnostics,
    healthSyncEnabled: _infra.config.healthSyncEnabled,
    // Recordings waiting for access are saved after any request.
    onAccessRequested: () => saveQueue.drain(),
  );

  late final HealthAccessAdapter _accessAdapter = isMobilePlatform
      ? HealthPackageAccessAdapter(deviceInfo: _infra.deviceInfo)
      : const UnsupportedHealthAccessAdapter();

  /// Creates a route-owned controller of the Health access screen.
  HealthAccessController createAccessController() {
    return HealthAccessController(
      service: accessService,
      saveSettings: saveSettings,
      saveQueue: saveQueue,
    );
  }

  /// Creates a route-owned controller for health-platform workout sync.
  ///
  /// Health UI state contains profile-scoped rows and selections, so it must
  /// not outlive the route or survive a logout/login transition.
  HealthSyncController createSyncController() {
    return HealthSyncController(
      service: syncService,
      access: accessService,
      autoSync: autoSyncService,
      diagnostics: _infra.diagnostics,
      uploadCompletedSignal: _activity.uploadQueue.onDrainCompleted,
    );
  }

  /// Creates a route-owned controller of the screen that imports daily health
  /// data. The import itself is [dailyImport], which outlives the screen.
  DailyHealthDataController createDailyDataController() {
    return DailyHealthDataController(
      service: dailyImport,
      settings: _dailySettings,
      repository: _dailyRepository,
      adapter: _metricAdapter,
      access: accessService,
      autoSync: autoSyncService,
      sdkStatus: _platformAdapter.getSdkStatus,
      activeConnectionProfile: _auth.session.getConnectionProfile,
      diagnostics: _infra.diagnostics,
    );
  }

  /// Builds the concrete health-platform adapter for the current platform.
  ///
  /// Returns [HealthPackagePlatformAdapter] on Android/iOS; falls back to
  /// [UnsupportedHealthPlatformAdapter] on all other platforms (e.g. macOS,
  /// Linux, Windows, or the host test runner).
  HealthPlatformAdapter createPlatformAdapter() {
    if (isMobilePlatform) {
      final isIos = defaultTargetPlatform == TargetPlatform.iOS;
      const healthKitWorkouts = MethodChannelHealthWorkoutChangesReader();
      return HealthPackagePlatformAdapter(
        health: Health(),
        diagnostics: _infra.diagnostics,
        // The plugin reduces condensed HealthKit heart rate series to one
        // value each, so iOS reads heart rate through its own channel.
        heartRateSeriesReader: isIos
            ? const MethodChannelHeartRateSeriesReader()
            : null,
        // The plugin tracks changes only in Health Connect; on iOS they come
        // from HealthKit anchored queries over a channel of the app's own.
        workoutChangesReader: isIos ? healthKitWorkouts : null,
        // Nor does it tell where iOS 27 limited history access begins.
        readableHistoryStart: isIos
            ? healthKitWorkouts.readableHistoryStart
            : null,
        // Health Connect gives only the package name of an app.
        androidAppName: isIos
            ? null
            : const HealthConnectAppNameChannel().nameOf,
      );
    }
    return const UnsupportedHealthPlatformAdapter();
  }
}
