import 'dart:async';

import 'package:async/async.dart';
import 'package:endurain/app/app_infrastructure.dart';
import 'package:endurain/app/modules/auth_module.dart';
import 'package:endurain/app/modules/sensors_module.dart';
import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:endurain/core/services/platform/share_service.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/controllers/activity_recording_controller.dart';
import 'package:endurain/features/activity/controllers/audio_announcement_settings_controller.dart';
import 'package:endurain/features/activity/controllers/favorite_activity_types_controller.dart';
import 'package:endurain/features/activity/controllers/finished_recording_controller.dart';
import 'package:endurain/features/activity/controllers/local_activity_history_controller.dart';
import 'package:endurain/features/activity/controllers/split_settings_controller.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/audio_announcement_settings_repository.dart';
import 'package:endurain/features/activity/repositories/auto_pause_settings_repository.dart';
import 'package:endurain/features/activity/repositories/favorite_activity_types_repository.dart';
import 'package:endurain/features/activity/repositories/health_heart_rate_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/repositories/recording_screen_settings_repository.dart';
import 'package:endurain/features/activity/repositories/split_settings_repository.dart';
import 'package:endurain/features/activity/repositories/sqflite_activity_store.dart';
import 'package:endurain/features/activity/repositories/start_countdown_settings_repository.dart';
import 'package:endurain/features/activity/services/activity_finalizer.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/activity_recording_service.dart';
import 'package:endurain/features/activity/services/activity_upload_file.dart';
import 'package:endurain/features/activity/services/activity_upload_queue.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/features/activity/services/audio_announcement_preview_adapter.dart';
import 'package:endurain/features/activity/services/health_heart_rate_policy.dart';
import 'package:endurain/features/activity/services/local_activity_file_storage.dart';
import 'package:endurain/features/activity/services/local_activity_summary_builder.dart';
import 'package:endurain/features/activity/services/native_activity_recorder_channel.dart';
import 'package:endurain/features/activity/services/recording_live_activity_adapter.dart';
import 'package:endurain/features/activity/services/recording_live_activity_publisher.dart';
import 'package:endurain/features/activity/services/recording_sensor_handoff.dart';
import 'package:endurain/features/activity/services/start_countdown_platform_adapter.dart';
import 'package:endurain/features/activity/services/uploaded_activity_metrics_service.dart';
import 'package:endurain/features/activity/services/uploaded_activity_type_service.dart';
import 'package:endurain/features/sensors/models/sensor_measurement.dart';
import 'package:flutter/foundation.dart';

/// Wires the activity recording + upload feature: local storage, the durable
/// upload queue, the app-lifetime recording controller, and the platform
/// recorder.
///
/// Also connects the sensors feature to it: maps the per-kind sensor streams
/// and device ids to the recording pipeline's own kinds, and gives
/// [sensorHandoff] the sensors to reconnect. Depends on [AppInfrastructure], [AuthModule], and [SensorsModule].
class ActivityModule {
  ActivityModule({
    required AppInfrastructure infra,
    required AuthModule auth,
    required SensorsModule sensors,
    Future<void> Function(ConnectionProfile profile)? reconcileProfile,
    Future<void> Function(LocalActivityRecord record)? queueHealthSave,
    Future<bool> Function(String recordId)? isFileStillNeeded,
    Future<void> Function()? onRecordingStored,
    required Future<bool> Function() canSaveWorkouts,
  }) : _infra = infra,
       _auth = auth,
       _sensors = sensors,
       _reconcileProfile = reconcileProfile,
       _queueHealthSave = queueHealthSave,
       _isFileStillNeeded = isFileStillNeeded,
       _onRecordingStored = onRecordingStored,
       _canSaveWorkouts = canSaveWorkouts;

  final AppInfrastructure _infra;
  final AuthModule _auth;
  final SensorsModule _sensors;

  /// Moves records of an earlier profile id onto the active profile before
  /// each upload drain. Supplied by the composition root, which owns the
  /// cross-feature legacy-profile migration.
  final Future<void> Function(ConnectionProfile profile)? _reconcileProfile;

  /// The save of recordings to Health, which the health feature owns: queues a
  /// stored recording, tells whether its activity file is still needed, and
  /// saves after a phone recording is stored.
  final Future<void> Function(LocalActivityRecord record)? _queueHealthSave;
  final Future<bool> Function(String recordId)? _isFileStillNeeded;
  final Future<void> Function()? _onRecordingStored;

  /// Whether the health feature may save workouts, the access a workout
  /// session on the iPhone needs too.
  final Future<bool> Function() _canSaveWorkouts;

  Future<Map<String, dynamic>> _fetchServerActivity(
    String activityId, {
    String? expectedOrigin,
    String? expectedProfileId,
  }) => _auth.apiClient.getJsonObject(
    _infra.endpoints.activityEndpoint(activityId),
    failureCode: AppErrorCode.activityUploadFailed,
    expectedOrigin: expectedOrigin,
    expectedProfileId: expectedProfileId,
  );

  /// The files built for uploads, in the temporary directory.
  late final ActivityUploadFiles uploadFiles = ActivityUploadFiles();

  late final ActivityUploadService upload = ActivityUploadService(
    uploadFiles: uploadFiles,
    uploadFile: _auth.apiClient.uploadFile,
    config: ActivityUploadConfig.fromEndpoints(_infra.endpoints),
    retryPolicy: const ActivityUploadRetryPolicy(maxAttempts: 3),
    activeConnectionProfile: _auth.session.getConnectionProfile,
    isFileStillNeeded: _isFileStillNeeded,
    ensureServerSupported: _auth.serverCompatibility.ensureSupported,
    fetchIngestionJob: (endpoint, {expectedOrigin, expectedProfileId}) async {
      final read = await _auth.apiClient.getJsonObjectWithHeaders(
        endpoint,
        failureCode: AppErrorCode.activityUploadFailed,
        expectedOrigin: expectedOrigin,
        expectedProfileId: expectedProfileId,
      );
      return (job: read.body, retryAfter: ApiResponse.retryAfter(read.headers));
    },
    uploadedMetrics: UploadedActivityMetricsService(
      fetchActivity: _fetchServerActivity,
      diagnostics: _infra.diagnostics,
    ),
    uploadedType: UploadedActivityTypeService(
      fetchActivity: _fetchServerActivity,
      setActivityType:
          (
            activityId,
            type, {
            required ifMatch,
            expectedOrigin,
            expectedProfileId,
          }) => _auth.apiClient.patchJsonObject(
            _infra.endpoints.activityEndpoint(activityId),
            body: {'activity_type': type.apiValue},
            ifMatch: ifMatch,
            failureCode: AppErrorCode.activityUploadFailed,
            expectedOrigin: expectedOrigin,
            expectedProfileId: expectedProfileId,
          ),
      diagnostics: _infra.diagnostics,
    ),
  );

  late final LocalActivityFileStorage fileStorage = LocalActivityFileStorage();

  late final LocalActivityRepository localActivities = LocalActivityRepository(
    fileStorage: fileStorage,
    store: SqfliteActivityStore(),
  );

  /// Builds the GPX, summary and pending record of a completed activity; shared
  /// by the phone recorder and the watch ingestion.
  late final ActivityFinalizer finalizer = ActivityFinalizer(
    repository: localActivities,
    summaryBuilder: const LocalActivitySummaryBuilder(),
    queueHealthSave: _queueHealthSave,
  );

  late final ActivityRetentionSettingsRepository retentionSettings =
      ActivityRetentionSettingsRepository(preferences: _infra.preferences);

  late final AudioAnnouncementSettingsRepository audioAnnouncementSettings =
      AudioAnnouncementSettingsRepository(preferences: _infra.preferences);

  /// App-lifetime controller for the audio-announcement preferences. Owned
  /// here (not the settings screen) so the value configured for the next
  /// recording start always reflects the latest saved preference, even if the
  /// settings screen was never opened this session.
  late final AudioAnnouncementSettingsController
  audioAnnouncementSettingsController = AudioAnnouncementSettingsController(
    repository: audioAnnouncementSettings,
    previewAdapter: createAudioAnnouncementPreviewAdapter(),
  );

  /// Builds the announcement preview adapter for the current platform. Only
  /// Android and iOS host the native speech engine.
  AudioAnnouncementPreviewAdapter createAudioAnnouncementPreviewAdapter() {
    if (isMobilePlatform) {
      return MethodChannelAudioAnnouncementPreviewAdapter();
    }
    return const UnsupportedAudioAnnouncementPreviewAdapter();
  }

  late final SplitSettingsRepository splitSettings = SplitSettingsRepository(
    preferences: _infra.preferences,
  );

  /// App-lifetime controller for the split preferences, shared by the on-screen
  /// splits, the announcements and the settings page.
  late final SplitSettingsController splitSettingsController =
      SplitSettingsController(repository: splitSettings);

  /// App-lifetime controller for the favorite activity types, shared by the
  /// activity picker, the settings page and the settings sent to the watches.
  late final FavoriteActivityTypesController favoriteActivityTypesController =
      FavoriteActivityTypesController(
        repository: FavoriteActivityTypesRepository(
          preferences: _infra.preferences,
        ),
      );

  late final RecordingScreenSettingsRepository recordingScreenSettings =
      RecordingScreenSettingsRepository(preferences: _infra.preferences);

  late final AutoPauseSettingsRepository autoPauseSettings =
      AutoPauseSettingsRepository(preferences: _infra.preferences);

  /// Whether recordings on this iPhone read heart rate from Apple Health.
  late final HealthHeartRatePolicy healthHeartRate = HealthHeartRatePolicy(
    settings: HealthHeartRateSettingsRepository(
      preferences: _infra.preferences,
    ),
    canReadLive: () async =>
        defaultTargetPlatform == TargetPlatform.iOS &&
        await _infra.deviceInfo.iosMajorVersion() >= 26 &&
        await _canSaveWorkouts(),
    isSensorConnected: () => _sensors.heartRate.isConnected,
  );

  late final StartCountdownSettingsRepository startCountdownSettings =
      StartCountdownSettingsRepository(preferences: _infra.preferences);

  /// Native support for the start countdown (spoken cues, iOS warm-up). Only
  /// Android and iOS host the native recorder channel.
  late final StartCountdownPlatformAdapter startCountdownPlatform =
      isMobilePlatform
      ? MethodChannelStartCountdownPlatformAdapter()
      : const UnsupportedStartCountdownPlatformAdapter();

  /// App-lifetime durable upload queue. Drains locally-stored activities whose
  /// upload has not yet succeeded; triggered on app-resume (see `app.dart`) and
  /// whenever connectivity is restored.
  late final ActivityUploadQueue uploadQueue = ActivityUploadQueue(
    repository: localActivities,
    uploadService: upload,
    retentionSettingsRepository: retentionSettings,
    isUploadAuthorized: _auth.service.isAuthenticated,
    activeConnectionProfile: _auth.session.getConnectionProfile,
    reconcileProfile: _reconcileProfile,
    diagnostics: _infra.diagnostics,
    connectivitySignal: _infra.connectivity.onOnlineChanged,
  );

  /// Decides who holds the sensor links during a recording. Its
  /// `canReconnectSensors` is the gate of the [SensorsModule].
  late final RecordingSensorHandoff sensorHandoff = RecordingSensorHandoff(
    platform: defaultTargetPlatform,
    reconnectSensors: _sensors.reconnectRemembered,
  );

  /// App-lifetime controller for the active recording session. Owned here so it
  /// survives tab navigation and can be used by non-map screens. Consumers
  /// obtain it from the app scope and must NOT dispose it.
  late final ActivityRecordingController recordingController =
      _buildRecordingController();

  ActivityRecordingController _buildRecordingController() {
    final controller = ActivityRecordingController(
      recordingService: createRecordingService(),
      finished: FinishedRecordingController(
        uploadService: upload,
        repository: localActivities,
        finalizer: finalizer,
        retentionSettingsRepository: retentionSettings,
        isUploadAuthorized: _auth.service.isAuthenticated,
        onStored: _onRecordingStored,
        diagnostics: _infra.diagnostics,
      ),
      autoPauseSettingsRepository: autoPauseSettings,
      recordingScreenSettings: recordingScreenSettings,
      healthHeartRate: healthHeartRate,
      activeConnectionProfile: _auth.session.getConnectionProfile,
      liveActivity: RecordingLiveActivityPublisher(
        // The native recorders show it: iOS on its Live Activity, Android in
        // the recording notification.
        adapter: isMobilePlatform
            ? MethodChannelRecordingLiveActivityAdapter()
            : const UnsupportedRecordingLiveActivityAdapter(),
        diagnostics: _infra.diagnostics,
      ),
    );
    controller.addListener(
      () => sensorHandoff.onRecordingStatus(controller.state.status),
    );
    return controller;
  }

  /// Builds a route-owned [LocalActivityHistoryController].
  ///
  /// [removeImportProvenance] clears any health-import provenance when a local
  /// activity is deleted; the composition root supplies the health default.
  /// [accountChanges] fires on sign-in and sign-out, so the history reloads
  /// for the account then signed in. Other overrides (typically injected in
  /// tests) take precedence over the app-lifetime services wired here.
  LocalActivityHistoryController createHistoryController({
    required Future<void> Function(String localActivityId)
    removeImportProvenance,
    required Listenable accountChanges,
    LocalActivityRepository? repository,
    ActivityUploadService? uploadService,
    ShareService? shareService,
    ActivityRetentionSettingsRepository? retentionSettingsRepository,
  }) {
    return LocalActivityHistoryController(
      activeConnectionProfile: _auth.session.getConnectionProfile,
      accountChanges: accountChanges,
      repository: repository ?? localActivities,
      uploadService: uploadService ?? upload,
      shareService: shareService ?? _infra.share,
      retentionSettingsRepository:
          retentionSettingsRepository ?? retentionSettings,
      diagnostics: _infra.diagnostics,
      removeImportProvenance: removeImportProvenance,
      uploadCompletedSignal: uploadQueue.onDrainCompleted,
    );
  }

  /// Builds the active-recording recorder: the native background-capable
  /// recorder on Android and iOS, the only platforms the app ships on.
  ///
  /// The Dart geolocator recorder and file store that used to back other
  /// platforms live in `test/helpers`; tests inject them through
  /// [ActivityRecordingService] directly.
  ActivityLocationRecorder createLocationRecorder({
    LocationService? locationService,
  }) {
    if (isMobilePlatform) {
      return NativeActivityRecorderChannel();
    }
    throw UnsupportedError(
      'Activity recording is only supported on Android and iOS.',
    );
  }

  /// Assembles a ready-to-use [ActivityRecordingService] for the current
  /// platform, wiring the correct recorder and the sensor sources.
  ActivityRecordingService createRecordingService({
    LocationService? locationService,
  }) {
    final loc = locationService ?? _infra.location;
    final recorderOwnsSensors = sensorHandoff.recorderOwnsSensors;
    final recorder = createLocationRecorder(locationService: loc);
    return ActivityRecordingService(
      diagnostics: _infra.diagnostics,
      locationService: loc,
      recorder: recorder,
      sensorRecorder: switch (recorder) {
        final ActivitySensorRecorder sensorRecorder when !recorderOwnsSensors =>
          sensorRecorder,
        _ => null,
      },
      sensorReadings: recorderOwnsSensors ? null : _mergedSensorReadings(),
      prepareSensorSources: recorderOwnsSensors
          ? _nativeSensorSourcePreparers()
          : const {},
    );
  }

  /// Merges every Dart-side sensor stream into one [RecordedSensorSample]
  /// stream for the recording pipeline, tagging each reading with its kind.
  Stream<RecordedSensorSample> _mergedSensorReadings() {
    return StreamGroup.merge<RecordedSensorSample>([
      for (final entry in _sensors.services.entries)
        entry.value.measurements.map(
          (measurement) => RecordedSensorSample(
            kind: _recordedKindFor(entry.key),
            timestamp: measurement.timestamp,
            value: measurement.value,
          ),
        ),
    ]);
  }

  /// Native (Android) device-id resolvers per sensor kind, used to hand each
  /// paired sensor off to the foreground-service recorder at recording start.
  Map<RecordedSensorKind, Future<String?> Function()>
  _nativeSensorSourcePreparers() {
    return <RecordedSensorKind, Future<String?> Function()>{
      for (final kind in SensorMeasurementKind.values)
        _recordedKindFor(kind): () => _sensors.prepareNativeSource(kind),
    };
  }

  /// Maps a sensor-layer [SensorMeasurementKind] to the activity-layer
  /// [RecordedSensorKind] the recording pipeline consumes.
  RecordedSensorKind _recordedKindFor(SensorMeasurementKind kind) {
    return switch (kind) {
      SensorMeasurementKind.heartRate => RecordedSensorKind.heartRate,
      SensorMeasurementKind.power => RecordedSensorKind.power,
      SensorMeasurementKind.cadence => RecordedSensorKind.cadence,
    };
  }

  /// Whether a recording is active, stopping, or failed and recoverable, so
  /// deleting the local data now would miss the track it is about to store.
  bool hasRecordingInProgress() {
    final state = recordingController.state;
    return state.isActive ||
        state.status == ActivityRecordingStatus.stopping ||
        state.canRecover;
  }
}
