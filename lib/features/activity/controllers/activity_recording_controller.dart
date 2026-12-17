// Recording type relationships (controller -> service -> recorder):
// the durable session model survives app restarts; the ephemeral state model
// drives the live UI.

import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/location/location_settings.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/utils/id_generation.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/activity_upload_state.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_screen_view.dart';
import 'package:endurain/features/activity/models/stored_activity_file.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/auto_pause_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/repositories/recording_screen_settings_repository.dart';
import 'package:endurain/features/activity/services/activity_finalizer.dart';
import 'package:endurain/features/activity/services/activity_recording_service.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/features/activity/services/recording_live_activity_adapter.dart';
import 'package:endurain/features/activity/services/recording_live_activity_publisher.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

class ActivityRecordingController extends SafeNotifier {
  ActivityRecordingController({
    required this._recordingService,
    required this._uploadService,
    required this._localActivityRepository,
    required this._finalizer,
    this._retentionSettingsRepository,
    this._autoPauseSettingsRepository,
    this._recordingScreenSettings,
    Future<bool> Function()? isUploadAuthorized,
    Future<ConnectionProfile?> Function()? activeConnectionProfile,
    DiagnosticsRecorder? diagnostics,
    String Function()? localActivityIdProvider,
    DateTime Function()? now,
    RecordingLiveActivityPublisher? liveActivity,
    this._onRecordingStored,
    this._ownsService = true,
  }) : _liveActivity =
           liveActivity ??
           RecordingLiveActivityPublisher(
             adapter: const UnsupportedRecordingLiveActivityAdapter(),
           ),
       _isUploadAuthorized = isUploadAuthorized ?? _alwaysAuthorized,
       _activeConnectionProfile = activeConnectionProfile ?? _noActiveProfile,
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder(),
       _localActivityIdProvider = localActivityIdProvider ?? localActivityId,
       _now = now ?? DateTime.now {
    _stateSubscription = _recordingService.stateStream.listen(_setState);
  }

  static Future<bool> _alwaysAuthorized() async => true;
  static Future<ConnectionProfile?> _noActiveProfile() async => null;

  final ActivityRecordingService _recordingService;
  final ActivityUploadService _uploadService;
  final LocalActivityRepository _localActivityRepository;
  final ActivityFinalizer _finalizer;
  final ActivityRetentionSettingsRepository? _retentionSettingsRepository;
  final AutoPauseSettingsRepository? _autoPauseSettingsRepository;
  final RecordingScreenSettingsRepository? _recordingScreenSettings;
  final Future<bool> Function() _isUploadAuthorized;
  final Future<ConnectionProfile?> Function() _activeConnectionProfile;
  final DiagnosticsRecorder _diagnostics;
  final String Function() _localActivityIdProvider;
  final DateTime Function() _now;
  final RecordingLiveActivityPublisher _liveActivity;

  /// Runs once a finished recording is stored (saving it to Health).
  final Future<void> Function()? _onRecordingStored;
  final bool _ownsService;
  late final StreamSubscription<ActivityRecordingState> _stateSubscription;

  ActivityRecordingState _state = ActivityRecordingState();
  ActivityType _selectedActivityType = ActivityType.run;
  String? _completedLocalActivityId;
  LocalActivityRecord? _completedLocalActivityRecord;
  ActivityUploadStatus _uploadStatus = ActivityUploadStatus.idle;
  AppException? _uploadError;
  Future<void>? _activeUpload;
  Future<bool>? _activeRecovery;
  Future<void>? _activeFinalize;
  BackgroundLocationConfig? _backgroundConfig;
  RecordingScreenView _screenView = RecordingScreenView.map;

  ActivityRecordingState get state => _state;

  ActivityType get selectedActivityType => _selectedActivityType;

  /// Whether the large stats replace the map; idle starts on the map.
  bool get showsStats =>
      _screenView == RecordingScreenView.stats && _state.canShowStatsView;

  void toggleScreenView() {
    _screenView = _screenView.other;
    notify();
  }

  /// The saved record of the finished recording on screen, or `null` until it
  /// is stored.
  LocalActivityRecord? get completedRecord => _completedLocalActivityRecord;

  ActivityUploadStatus get uploadStatus => _uploadStatus;

  AppException? get uploadError => _uploadError;

  /// Supplies the localized notification text used to keep location tracking
  /// alive while the app is backgrounded during a recording.
  void configureBackgroundTracking(BackgroundLocationConfig config) {
    _backgroundConfig = config;
    _recordingService.configureBackgroundTracking(config);
  }

  /// Supplies the localized spoken-announcement configuration used for the
  /// next recording start. See `ActivityRecordingService.configureAudioAnnouncements`.
  void configureAudioAnnouncements(AudioAnnouncementConfig config) {
    _recordingService.configureAudioAnnouncements(config);
  }

  /// Supplies the localized labels of the recording's Live Activity. Called
  /// again when the language or the unit preference changes.
  void configureLiveActivity(RecordingLiveActivityLabels labels) {
    _liveActivity.configure(labels);
  }

  void selectActivityType(ActivityType type) {
    if (_state.isActive || _state.status == ActivityRecordingStatus.stopping) {
      return;
    }
    if (_selectedActivityType == type) {
      return;
    }
    _selectedActivityType = type;
    notify();
  }

  Future<void> start(ActivityType type) async {
    await _activeRecovery;
    if (_state.isActive || _state.status == ActivityRecordingStatus.stopping) {
      return;
    }
    if (_state.status == ActivityRecordingStatus.completed) {
      // A finished activity still on screen is already saved; starting a new
      // one dismisses its summary instead of silently doing nothing. An
      // upload in flight keeps the summary, so its result is not lost.
      if (_uploadStatus == ActivityUploadStatus.uploading) {
        return;
      }
      await clearCompleted();
      if (_state.status == ActivityRecordingStatus.completed) {
        return;
      }
    }
    _completedLocalActivityId = null;
    _completedLocalActivityRecord = null;
    _setUploadState(ActivityUploadStatus.idle);
    selectActivityType(type);
    final localActivityId = _localActivityIdProvider();
    final profile = await _activeConnectionProfile();
    final autoPauseRepository = _autoPauseSettingsRepository;
    if (autoPauseRepository != null) {
      _recordingService.configureAutoPause(
        await autoPauseRepository.getConfigOrDefault(),
      );
    }
    _screenView = await _preferredScreenView();
    await _recordingService.start(
      activityType: _selectedActivityType,
      backgroundConfig: _backgroundConfig,
      localSessionId: localActivityId,
      connectionOrigin: profile?.origin,
      connectionProfileId: profile?.id,
    );
    _selectedActivityType =
        _recordingService.state.activityType ?? _selectedActivityType;
    _setState(_recordingService.state);
    if (_recordingService.state.status == ActivityRecordingStatus.completed) {
      await _finalizeCompletedState(_recordingService.state);
    }
  }

  /// Attempts to restore a recoverable active recording left behind by a
  /// previous app run (e.g. after the process was killed mid-recording).
  ///
  /// Returns `true` when an active or completed recording was restored.
  Future<bool> recoverActiveRecording() {
    return _activeRecovery ??= _recoverActiveRecording().whenComplete(
      () => _activeRecovery = null,
    );
  }

  Future<bool> _recoverActiveRecording() async {
    final recovered = await _recordingService.recoverActiveSession();
    if (recovered) {
      _screenView = await _preferredScreenView();
      _selectedActivityType =
          _recordingService.state.activityType ?? _selectedActivityType;
      _setState(_recordingService.state);
      if (_recordingService.state.status == ActivityRecordingStatus.completed) {
        await _finalizeCompletedState(_recordingService.state);
      }
    }
    return recovered;
  }

  Future<void> pause() async {
    await _recordingService.pause();
    _setState(_recordingService.state);
  }

  Future<void> resume() async {
    if (_state.canRecover &&
        _recordingService.state.status == ActivityRecordingStatus.completed) {
      await _finalizeCompletedState(_recordingService.state);
      return;
    }
    await _recordingService.resume();
    _setState(_recordingService.state);
    if (_recordingService.state.status == ActivityRecordingStatus.completed) {
      await _finalizeCompletedState(_recordingService.state);
    }
  }

  Future<void> stop() async {
    await _recordingService.stop();
    final completedState = _recordingService.state;
    if (completedState.status == ActivityRecordingStatus.completed) {
      await _finalizeCompletedState(completedState);
      return;
    }
    _completedLocalActivityId = null;
    _completedLocalActivityRecord = null;
    _setState(completedState);
  }

  /// Saves the completed recording once; a caller arriving while a save is in
  /// flight awaits it rather than writing the same GPX file a second time.
  Future<void> _finalizeCompletedState(ActivityRecordingState completedState) {
    return _activeFinalize ??= _finalizeCompleted(completedState)
        .whenComplete(() => _activeFinalize = null);
  }

  Future<void> _finalizeCompleted(ActivityRecordingState completedState) async {
    final localRecord = await _saveCompletedActivity(completedState);
    if (localRecord == null) {
      return;
    }
    await _recordingService.acknowledgeFinalized();
    _setState(
      completedState.copyWith(localActivityId: localRecord.id),
      isDurablyFinalized: true,
    );
    unawaited(_onRecordingStored?.call());
    if (await _isUploadAuthorized()) {
      unawaited(uploadCompletedGpx());
    } else {
      // Saved as pending; the upload queue sends it after the next sign-in.
      _setUploadState(ActivityUploadStatus.awaitingSignIn);
    }
  }

  Future<void> discard() async {
    try {
      final localActivityId =
          _completedLocalActivityId ?? _state.localActivityId;
      if (localActivityId != null) {
        await _localActivityRepository.delete(localActivityId);
      }
    } on AppException catch (error) {
      _setUploadState(ActivityUploadStatus.cleanupFailed, error: error);
      return;
    }
    await clearCompleted();
  }

  Future<void> clearCompleted() async {
    _setUploadState(ActivityUploadStatus.idle);
    await _recordingService.discard();
    _completedLocalActivityId = null;
    _completedLocalActivityRecord = null;
    _screenView = RecordingScreenView.map;
    _setState(_recordingService.state);
  }

  Future<void> uploadCompletedGpx() {
    if (_uploadStatus == ActivityUploadStatus.uploading) {
      return _activeUpload ?? Future<void>.value();
    }
    if ((_completedLocalActivityId ?? _state.localActivityId) == null ||
        _state.status != ActivityRecordingStatus.completed) {
      return Future<void>.value();
    }

    final upload = _uploadCompletedGpx();
    _activeUpload = upload.whenComplete(() => _activeUpload = null);
    return _activeUpload!;
  }

  Future<bool> openLocationSettings() {
    return _recordingService.openAppSettings();
  }

  /// See [ActivityRecordingService.isLocationReady].
  Future<bool> isLocationReady() {
    return _recordingService.isLocationReady();
  }

  Future<RecordingScreenView> _preferredScreenView() async =>
      await _recordingScreenSettings?.getView() ?? RecordingScreenView.stats;

  Future<LocalActivityRecord?> _saveCompletedActivity(
    ActivityRecordingState completedState,
  ) async {
    try {
      final localActivityId =
          _recordingService.localSessionId ?? _localActivityIdProvider();
      // A recovered completed session can be finalized again when the app
      // died after saving it but before acknowledging the native session.
      // Keep the saved record (it may already be uploaded) instead of
      // replacing it with a fresh pending one.
      final existing = await _localActivityRepository.get(localActivityId);
      if (existing != null) {
        _completedLocalActivityId = existing.id;
        _completedLocalActivityRecord = existing;
        return existing;
      }
      final file = await _writeCompletedGpx(completedState, localActivityId);
      if (file == null) {
        return null;
      }
      final localRecord = await _finalizer.persist(
        state: completedState,
        id: localActivityId,
        file: file,
        connectionOrigin: _recordingService.connectionOrigin,
        connectionProfileId: _recordingService.connectionProfileId,
      );
      _completedLocalActivityId = localRecord.id;
      _completedLocalActivityRecord = localRecord;
      return localRecord;
    } on AppException catch (error) {
      _failLocalSave(completedState, error);
      return null;
    } catch (error) {
      _failLocalSave(
        completedState,
        AppException(AppErrorCode.activityLocalSaveFailed, cause: error),
      );
      return null;
    }
  }

  /// Streams the GPX from the recorder's store. A file that cannot be stored
  /// fails like any local save (rethrown); a document that cannot be built
  /// fails as a GPX generation failure and returns null.
  Future<StoredActivityFile?> _writeCompletedGpx(
    ActivityRecordingState completedState,
    String localActivityId,
  ) async {
    try {
      return await _finalizer.writeGpx(
        state: completedState,
        pages: _recordingService.storedTrackRuns(),
        id: localActivityId,
      );
    } on AppException {
      rethrow;
    } catch (error) {
      // Sanitized breadcrumb only — record the error type, never coordinates,
      // so a field report can pinpoint a GPX-generation failure (the one path
      // that can lose a just-finished workout) without leaking GPS data.
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.activityGpxGenerationFailed,
        details: diagnosticErrorDetails(error),
      );
      _setState(
        completedState.copyWith(
          status: ActivityRecordingStatus.failed,
          lastError: ActivityRecordingError.gpxGenerationFailed,
        ),
      );
      return null;
    }
  }

  void _failLocalSave(
    ActivityRecordingState completedState,
    AppException error,
  ) {
    _completedLocalActivityId = null;
    _completedLocalActivityRecord = null;
    _setUploadState(ActivityUploadStatus.failed, error: error);
    _setState(
      completedState.copyWith(
        status: ActivityRecordingStatus.failed,
        lastError: ActivityRecordingError.localSaveFailed,
      ),
    );
  }

  Future<void> _uploadCompletedGpx() async {
    _setUploadState(ActivityUploadStatus.uploading);
    try {
      final record = await _completedRecordForUpload();
      final uploaded = await _uploadService.performUploadAttempt(
        record: record,
        repository: _localActivityRepository,
        retentionRepository: _retentionSettingsRepository,
        now: _now,
      );
      _completedLocalActivityRecord = uploaded;
      if (uploaded.lastUploadErrorCode ==
          AppErrorCode.activityGpxCleanupFailed) {
        _setUploadState(
          ActivityUploadStatus.cleanupFailed,
          error: const AppException(AppErrorCode.activityGpxCleanupFailed),
        );
        return;
      }
      _setUploadState(ActivityUploadStatus.uploaded);
    } catch (error) {
      final appError = error is AppException
          ? error
          : AppException(AppErrorCode.activityUploadFailed, cause: error);
      _uploadError = appError;
      _setUploadState(ActivityUploadStatus.failed, error: appError);
    }
  }

  Future<LocalActivityRecord> _completedRecordForUpload() async {
    final localActivityId = _completedLocalActivityId ?? _state.localActivityId;
    if (localActivityId == null) {
      throw const AppException(AppErrorCode.activityLocalActivityNotFound);
    }
    final cachedRecord = _completedLocalActivityRecord;
    if (cachedRecord != null && cachedRecord.id == localActivityId) {
      return cachedRecord;
    }
    final record = await _localActivityRepository.get(localActivityId);
    if (record == null) {
      throw const AppException(AppErrorCode.activityLocalActivityNotFound);
    }
    _completedLocalActivityRecord = record;
    return record;
  }

  /// Updates the recorded state and notifies listeners.
  ///
  /// Failed finalization remains visible until an explicit retry has committed
  /// the activity durably. Recorder events alone cannot claim save success.
  void _setState(
    ActivityRecordingState state, {
    bool isDurablyFinalized = false,
  }) {
    if (!isDurablyFinalized &&
        _state.status == ActivityRecordingStatus.failed &&
        (_state.lastError == ActivityRecordingError.localSaveFailed ||
            _state.lastError == ActivityRecordingError.gpxGenerationFailed) &&
        (state.status == ActivityRecordingStatus.stopping ||
            state.status == ActivityRecordingStatus.completed)) {
      return;
    }
    if (state.status == ActivityRecordingStatus.completed &&
        state.localActivityId == null &&
        _state.localActivityId != null) {
      state = state.copyWith(localActivityId: _state.localActivityId);
    }
    _state = state;
    _liveActivity.update(
      state,
      localSessionId: _recordingService.localSessionId,
    );
    notify();
  }

  void _setUploadState(ActivityUploadStatus status, {AppException? error}) {
    _uploadStatus = status;
    _uploadError = error;
    notify();
  }

  @override
  void dispose() {
    unawaited(_stateSubscription.cancel());
    if (_ownsService) {
      _recordingService.dispose();
    }
    super.dispose();
  }
}
