import 'dart:async';

import 'package:endurain/core/location/location_settings.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/utils/id_generation.dart';
import 'package:endurain/features/activity/controllers/finished_recording_controller.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/activity_upload_state.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/recording_screen_view.dart';
import 'package:endurain/features/activity/repositories/auto_pause_settings_repository.dart';
import 'package:endurain/features/activity/repositories/recording_screen_settings_repository.dart';
import 'package:endurain/features/activity/services/activity_recording_service.dart';
import 'package:endurain/features/activity/services/health_heart_rate_policy.dart';
import 'package:endurain/features/activity/services/recording_live_activity_adapter.dart';
import 'package:endurain/features/activity/services/recording_live_activity_publisher.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// Drives the live recording and what the map shows of it. What happens to
/// the recording once it is over lives in [finished].
class ActivityRecordingController extends SafeNotifier {
  ActivityRecordingController({
    required this._recordingService,
    required this.finished,
    this._autoPauseSettingsRepository,
    this._recordingScreenSettings,
    this._healthHeartRate,
    Future<ConnectionProfile?> Function()? activeConnectionProfile,
    String Function()? localActivityIdProvider,
    RecordingLiveActivityPublisher? liveActivity,
    this._ownsService = true,
  }) : _liveActivity =
           liveActivity ??
           RecordingLiveActivityPublisher(
             adapter: const UnsupportedRecordingLiveActivityAdapter(),
           ),
       _activeConnectionProfile = activeConnectionProfile ?? _noActiveProfile,
       _localActivityIdProvider = localActivityIdProvider ?? localActivityId {
    _stateSubscription = _recordingService.stateStream.listen(_setState);
  }

  static Future<ConnectionProfile?> _noActiveProfile() async => null;

  final ActivityRecordingService _recordingService;

  /// The finished recording: its saved record, upload and deletion. Owned and
  /// disposed by this controller.
  final FinishedRecordingController finished;
  final AutoPauseSettingsRepository? _autoPauseSettingsRepository;
  final RecordingScreenSettingsRepository? _recordingScreenSettings;
  final HealthHeartRatePolicy? _healthHeartRate;
  final Future<ConnectionProfile?> Function() _activeConnectionProfile;
  final String Function() _localActivityIdProvider;
  final RecordingLiveActivityPublisher _liveActivity;
  final bool _ownsService;
  late final StreamSubscription<ActivityRecordingState> _stateSubscription;

  ActivityRecordingState _state = ActivityRecordingState();
  ActivityType _selectedActivityType = ActivityType.run;
  Future<bool>? _activeRecovery;
  Future<void>? _activeFinalize;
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

  /// Supplies the localized notification text used to keep location tracking
  /// alive while the app is backgrounded during a recording.
  void configureBackgroundTracking(BackgroundLocationConfig config) {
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
      // Starting a new activity dismisses the summary of a finished one still
      // on screen, once it is saved, instead of silently doing nothing. An
      // upload in flight keeps the summary, so its result is not lost.
      await _activeFinalize;
      if (finished.uploadStatus == ActivityUploadStatus.uploading) {
        return;
      }
      await clearCompleted();
      if (_state.status != ActivityRecordingStatus.idle) {
        return;
      }
    }
    finished.clear();
    selectActivityType(type);
    final localActivityId = _localActivityIdProvider();
    final profile = await _activeConnectionProfile();
    final autoPauseRepository = _autoPauseSettingsRepository;
    if (autoPauseRepository != null) {
      _recordingService.configureAutoPause(
        await autoPauseRepository.getConfigOrDefault(),
      );
    }
    _recordingService.configureHealthHeartRate(
      enabled: await _healthHeartRate?.isUsed() ?? false,
    );
    _screenView = await _preferredScreenView();
    await _recordingService.start(
      activityType: _selectedActivityType,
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

  /// See [ActivityRecordingService.markLap]; the new lap arrives as state.
  Future<void> markLap() => _recordingService.markLap();

  /// Applies the saved auto-pause setting to the recording in progress, if
  /// there is one. Called after the user changes it.
  Future<void> applyAutoPauseSettings() async {
    final repository = _autoPauseSettingsRepository;
    if (repository != null) {
      await _recordingService.updateAutoPause(
        await repository.getConfigOrDefault(),
      );
    }
  }

  Future<void> stop() async {
    await _recordingService.stop();
    final completedState = _recordingService.state;
    if (completedState.status == ActivityRecordingStatus.completed) {
      await _finalizeCompletedState(completedState);
      return;
    }
    finished.clear();
    _setState(completedState);
  }

  /// Saves the completed recording once; a caller arriving while a save is in
  /// flight awaits it rather than writing the same GPX file a second time.
  Future<void> _finalizeCompletedState(ActivityRecordingState completedState) {
    return _activeFinalize ??= _finalizeCompleted(completedState)
        .whenComplete(() => _activeFinalize = null);
  }

  Future<void> _finalizeCompleted(ActivityRecordingState completedState) async {
    final id = _recordingService.localSessionId ?? _localActivityIdProvider();
    final error = await finished.save(
      state: completedState,
      id: id,
      pages: _recordingService.storedTrackRuns(),
      connectionOrigin: _recordingService.connectionOrigin,
      connectionProfileId: _recordingService.connectionProfileId,
    );
    if (error != null) {
      _setState(
        completedState.copyWith(
          status: ActivityRecordingStatus.failed,
          lastError: error,
        ),
      );
      return;
    }
    await _recordingService.acknowledgeFinalized();
    _setState(
      completedState.copyWith(localActivityId: id),
      isDurablyFinalized: true,
    );
    await finished.handOver();
  }

  /// Drops the recording, and deletes it from the phone when it was saved.
  /// A save in flight ends first, so that its record is deleted too.
  Future<void> discard() async {
    await _activeFinalize;
    if (await finished.delete()) {
      await _release();
    }
  }

  /// Dismisses the finished recording; what was saved stays on the phone.
  ///
  /// A save in flight ends first: it reads the points from the recorder's
  /// store, which dismissing empties. When it fails, the recording is kept so
  /// that the save can be tried again.
  Future<void> clearCompleted() async {
    await _activeFinalize;
    if (_state.status == ActivityRecordingStatus.completed) {
      await _release();
    }
  }

  Future<void> _release() async {
    await _recordingService.discard();
    _screenView = RecordingScreenView.map;
    // The state first: the summary reads the record while it is completed.
    _setState(_recordingService.state);
    finished.clear();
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

  @override
  void dispose() {
    unawaited(_stateSubscription.cancel());
    finished.dispose();
    if (_ownsService) {
      _recordingService.dispose();
    }
    super.dispose();
  }
}
