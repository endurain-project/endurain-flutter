import 'dart:async';

import 'package:endurain/features/activity/controllers/activity_recording_controller.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/repositories/start_countdown_settings_repository.dart';
import 'package:endurain/features/activity/services/health_heart_rate_policy.dart';
import 'package:endurain/features/activity/services/start_countdown.dart';
import 'package:endurain/features/activity/services/start_countdown_platform_adapter.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// Shows a countdown of [seconds] and completes with how it ended. [onCue]
/// receives each of the last seconds to speak; null when nothing is spoken.
typedef StartCountdownPresenter = Future<StartCountdownOutcome> Function({
  required int seconds,
  void Function(int secondsLeft)? onCue,
});

/// Asks whether recordings may use heart rate from Apple Health, which ends a
/// workout running in another app. Null when it was dismissed unanswered.
typedef HealthHeartRateQuestion = Future<bool?> Function();

/// Takes a recording from the tap on Start to the first point: the question
/// about heart rate from Apple Health, the notification permission, the
/// optional countdown with its warm-up and spoken cues, and the start itself.
///
/// Owned by the recording UI. Disposing it ends a start that is under way, so
/// nothing records after the user has left the screen.
class RecordingStartController extends SafeNotifier {
  RecordingStartController({
    required this._recording,
    required this._countdownSettings,
    required this._platform,
    required this._healthHeartRate,
  });

  final ActivityRecordingController _recording;
  final StartCountdownSettingsRepository _countdownSettings;
  final StartCountdownPlatformAdapter _platform;
  final HealthHeartRatePolicy _healthHeartRate;

  /// Set for the whole start, from before its first await, so a second tap
  /// cannot begin a second one.
  bool _isStarting = false;

  /// Starts recording [type], after a countdown shown with [showCountdown]
  /// when the user turned it on. Does nothing while a start is under way.
  ///
  /// [askHealthHeartRate] runs before the first recording that could use heart
  /// rate from Apple Health, and again only while it is left unanswered.
  ///
  /// [announcements] applies to the recording, and its voice options to the
  /// countdown's cues; [startedMessage] is spoken once a countdown has led to a
  /// running recording.
  ///
  /// Throws an `AppException` when nothing records, for example because the
  /// account the recording belongs to could not be read; the user can start
  /// again.
  Future<void> start(
    ActivityType type, {
    required AudioAnnouncementConfig announcements,
    required String startedMessage,
    required StartCountdownPresenter showCountdown,
    required HealthHeartRateQuestion askHealthHeartRate,
  }) async {
    if (_isStarting) {
      return;
    }
    _isStarting = true;
    try {
      await _settleHealthHeartRate(askHealthHeartRate);
      if (isDisposed) {
        return;
      }
      await _start(type, announcements, startedMessage, showCountdown);
    } finally {
      _isStarting = false;
    }
  }

  /// Asks about heart rate from Apple Health when it was never decided. An
  /// answer that cannot be stored never blocks recording: the recording goes
  /// without that heart rate, and the next one asks again.
  Future<void> _settleHealthHeartRate(HealthHeartRateQuestion ask) async {
    if (!await _healthHeartRate.needsChoice() || isDisposed) {
      return;
    }
    final choice = await ask();
    if (choice != null) {
      await _bestEffort(() => _healthHeartRate.setEnabled(choice));
    }
  }

  Future<void> _start(
    ActivityType type,
    AudioAnnouncementConfig announcements,
    String startedMessage,
    StartCountdownPresenter showCountdown,
  ) async {
    final countdown = await _countdownSettings.getConfig();
    if (isDisposed) {
      return;
    }
    // Asked here, with the user looking at the app and just before the first
    // foreground notification, rather than on app launch. The answer never
    // blocks recording.
    await _bestEffort(_platform.requestNotificationPermission);
    if (isDisposed) {
      return;
    }
    if (!countdown.enabled) {
      await _record(type, announcements);
      return;
    }
    // Settle any location prompt now, while the phone is still in hand.
    final locationReady = await _recording.isLocationReady();
    if (isDisposed) {
      return;
    }
    if (!locationReady) {
      // Without a countdown, so the recording reports the problem right away.
      await _record(type, announcements);
      return;
    }

    Future<void> speak(String text) => _bestEffort(
      () => _platform.speakCue(
        text,
        duckOtherAudio: announcements.duckOtherAudio,
        languageTag: announcements.languageTag,
      ),
    );
    try {
      await _bestEffort(
        () => _platform.beginWarmUp(countdownSeconds: countdown.seconds),
      );
      if (isDisposed) {
        return;
      }
      final outcome = await showCountdown(
        seconds: countdown.seconds,
        onCue: countdown.voiceEnabled
            ? (secondsLeft) => unawaited(speak('$secondsLeft'))
            : null,
      );
      if (isDisposed || outcome == StartCountdownOutcome.cancel) {
        return;
      }
      await _record(type, announcements);
    } finally {
      // Ended only after the recorder has started, so the app stays awake
      // (and GPS warm) right up to the first point. On Android the recording
      // has taken over the warm-up's service by now, so this leaves it alone.
      await _bestEffort(_platform.endWarmUp);
    }
    if (countdown.voiceEnabled &&
        _recording.state.status == ActivityRecordingStatus.recording) {
      await speak(startedMessage);
    }
  }

  Future<void> _record(
    ActivityType type,
    AudioAnnouncementConfig announcements,
  ) {
    _recording.configureAudioAnnouncements(announcements);
    return _recording.start(type);
  }

  /// Runs a call that only supports the start: a missing speech engine or
  /// warm-up must never block a recording.
  Future<void> _bestEffort(Future<void> Function() call) async {
    try {
      await call();
    } catch (_) {}
  }
}
