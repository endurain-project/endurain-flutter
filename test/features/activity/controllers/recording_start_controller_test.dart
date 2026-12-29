import 'dart:async';

import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/controllers/activity_recording_controller.dart';
import 'package:endurain/features/activity/controllers/recording_start_controller.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/repositories/start_countdown_settings_repository.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/activity_recording_service.dart';
import 'package:endurain/features/activity/services/health_heart_rate_policy.dart';
import 'package:endurain/features/activity/services/start_countdown.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_location_platform_adapter.dart';
import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/fake_start_countdown_platform.dart';
import '../../../helpers/geolocator_activity_location_recorder.dart';
import '../../../helpers/health_heart_rate_factory.dart';
import '../../../helpers/in_memory_active_activity_store.dart';
import '../../../helpers/recording_controller_factory.dart';

const _startedMessage = 'Recording started';

final _announcements = AudioAnnouncementConfig.build(
  l10n: AppLocalizationsEn(),
  settings: AudioAnnouncementSettings.defaults(),
  interval: const SplitSettings().intervalFor(
    ActivityType.ride,
    measurementSystem: MeasurementSystem.metric,
  ),
  activityType: ActivityType.ride,
  measurementSystem: MeasurementSystem.metric,
  languageTag: 'en',
);

/// Keeps the request a recording was started with.
class _Recorder extends GeolocatorActivityLocationRecorder {
  _Recorder(FakeLocationPlatformAdapter location)
    : super(
        store: InMemoryActiveActivityStore(),
        positions: location.positions,
      );

  ActivityRecorderStartRequest? request;

  @override
  Future<void> start(ActivityRecorderStartRequest request) {
    this.request = request;
    return super.start(request);
  }
}

/// Stands in for the countdown screen: ends with [outcome], after speaking
/// the cues when it was given a voice.
class _Countdown {
  _Countdown({this.outcome = StartCountdownOutcome.start, this.whileShown});

  final StartCountdownOutcome outcome;
  final FutureOr<void> Function()? whileShown;
  final List<int> shownSeconds = [];

  Future<StartCountdownOutcome> show({
    required int seconds,
    void Function(int secondsLeft)? onCue,
  }) async {
    shownSeconds.add(seconds);
    for (final secondsLeft in [3, 2, 1]) {
      onCue?.call(secondsLeft);
    }
    await whileShown?.call();
    return outcome;
  }
}

void main() {
  late _Recorder recorder;
  late ActivityRecordingController recording;

  /// Builds the controller under test over a real recording controller.
  Future<RecordingStartController> build(
    FakeStartCountdownPlatform platform, {
    bool countdown = true,
    bool voice = true,
    LocationAccess permission = LocationAccess.whileInUse,
    bool Function()? accountReadable,
    HealthHeartRatePolicy? healthHeartRate,
  }) async {
    final location = FakeLocationPlatformAdapter(permission: permission);
    recorder = _Recorder(location);
    final heartRate = healthHeartRate ?? createTestHealthHeartRate();
    recording = createTestRecordingController(
      healthHeartRate: heartRate,
      recordingService: ActivityRecordingService(
        locationService: LocationService(platformAdapter: location),
        recorder: recorder,
      ),
      activeConnectionProfile: () async => accountReadable?.call() ?? true
          ? null
          : throw const AppException(AppErrorCode.secureStorageReadFailed),
    );
    final settings = StartCountdownSettingsRepository(
      preferences: FakePreferencesStore(),
    );
    await settings.setEnabled(countdown);
    await settings.setSeconds(5);
    await settings.setVoiceEnabled(voice);
    final controller = RecordingStartController(
      recording: recording,
      countdownSettings: settings,
      platform: platform,
      healthHeartRate: heartRate,
    );
    addTearDown(() async {
      if (recording.state.isActive) await recording.discard();
      recording.dispose();
      await location.close();
    });
    return controller;
  }

  Future<void> start(
    RecordingStartController controller,
    _Countdown countdown, {
    HealthHeartRateQuestion? askHealthHeartRate,
  }) => controller.start(
    ActivityType.ride,
    announcements: _announcements,
    startedMessage: _startedMessage,
    showCountdown: countdown.show,
    askHealthHeartRate: askHealthHeartRate ?? () => fail('Nothing to ask'),
  );

  group('RecordingStartController', () {
    test('records right away without a countdown', () async {
      final platform = FakeStartCountdownPlatform();
      final controller = await build(platform, countdown: false);
      addTearDown(controller.dispose);
      final countdown = _Countdown();

      await start(controller, countdown);

      expect(recording.state.status, ActivityRecordingStatus.recording);
      expect(recorder.request?.activityType, ActivityType.ride);
      expect(recorder.request?.audioAnnouncementConfig, same(_announcements));
      expect(platform.notificationRequests, 1);
      expect(countdown.shownSeconds, isEmpty);
      expect(platform.warmUpsStarted, 0);
      expect(platform.cues, isEmpty);
    });

    test('keeps the app warm from the countdown until it records', () async {
      final platform = FakeStartCountdownPlatform();
      final controller = await build(platform);
      addTearDown(controller.dispose);
      final countdown = _Countdown(
        whileShown: () {
          expect(platform.notificationRequests, 1);
          expect(platform.warmUpCountdownSeconds, [5]);
          expect(recording.state.status, ActivityRecordingStatus.idle);
        },
      );
      final warmUpsEndedWhileStarting = <int>{};
      recording.addListener(
        () => warmUpsEndedWhileStarting.add(platform.warmUpsEnded),
      );

      await start(controller, countdown);

      expect(countdown.shownSeconds, [5]);
      expect(recording.state.status, ActivityRecordingStatus.recording);
      expect(warmUpsEndedWhileStarting, {0});
      expect(platform.warmUpsEnded, 1);
      expect(platform.cues, ['3', '2', '1', _startedMessage]);
    });

    test('says nothing when the voice is off', () async {
      final platform = FakeStartCountdownPlatform();
      final controller = await build(platform, voice: false);
      addTearDown(controller.dispose);

      await start(controller, _Countdown());

      expect(recording.state.status, ActivityRecordingStatus.recording);
      expect(platform.cues, isEmpty);
    });

    test('does not record when the countdown is cancelled', () async {
      final platform = FakeStartCountdownPlatform();
      final controller = await build(platform);
      addTearDown(controller.dispose);

      await start(
        controller,
        _Countdown(outcome: StartCountdownOutcome.cancel),
      );

      expect(recorder.request, isNull);
      expect(platform.warmUpsEnded, 1);
      expect(platform.cues, isNot(contains(_startedMessage)));
    });

    test('skips the countdown when location is not ready', () async {
      final platform = FakeStartCountdownPlatform();
      final controller = await build(
        platform,
        permission: LocationAccess.deniedForever,
      );
      addTearDown(controller.dispose);
      final countdown = _Countdown();

      await start(controller, countdown);

      expect(countdown.shownSeconds, isEmpty);
      expect(platform.warmUpsStarted, 0);
      expect(platform.cues, isEmpty);
      expect(
        recording.state.lastError,
        ActivityRecordingError.locationPermissionDeniedForever,
      );
    });

    test('ends the warm-up when the recording cannot start, and can start '
        'again', () async {
      final platform = FakeStartCountdownPlatform();
      var accountReadable = false;
      final controller = await build(
        platform,
        accountReadable: () => accountReadable,
      );
      addTearDown(controller.dispose);

      await expectLater(
        start(controller, _Countdown()),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.secureStorageReadFailed,
          ),
        ),
      );
      expect(platform.warmUpsEnded, 1);
      expect(platform.cues, isNot(contains(_startedMessage)));

      accountReadable = true;
      await start(controller, _Countdown());
      expect(recording.state.status, ActivityRecordingStatus.recording);
    });

    test('records although every native call fails', () async {
      final platform = FakeStartCountdownPlatform(
        failure: Exception('no native support'),
      );
      final controller = await build(platform);
      addTearDown(controller.dispose);

      await start(controller, _Countdown());

      expect(recording.state.status, ActivityRecordingStatus.recording);
      expect(platform.notificationRequests, 1);
      expect(platform.warmUpsStarted, 1);
      expect(platform.warmUpsEnded, 1);
      expect(platform.cues, ['3', '2', '1', _startedMessage]);
    });

    test('ignores a second start while one is under way', () async {
      final platform = FakeStartCountdownPlatform();
      final controller = await build(platform);
      addTearDown(controller.dispose);
      final countdown = _Countdown();

      await Future.wait([
        start(controller, countdown),
        start(controller, countdown),
      ]);

      expect(countdown.shownSeconds, [5]);
      expect(platform.notificationRequests, 1);
    });

    for (final countdownEnabled in [true, false]) {
      test('does not go on once disposed during the notification request, '
          'countdown ${countdownEnabled ? 'on' : 'off'}', () async {
        final platform = FakeStartCountdownPlatform();
        final controller = await build(platform, countdown: countdownEnabled);
        platform.onNotificationRequest = controller.dispose;
        final countdown = _Countdown();

        await start(controller, countdown);

        expect(countdown.shownSeconds, isEmpty);
        expect(platform.warmUpsStarted, 0);
        expect(recorder.request, isNull);
      });
    }

    test('shows no countdown once disposed during the warm-up', () async {
      final platform = FakeStartCountdownPlatform();
      final controller = await build(platform);
      platform.onWarmUp = controller.dispose;
      final countdown = _Countdown();

      await start(controller, countdown);

      expect(countdown.shownSeconds, isEmpty);
      expect(platform.warmUpsEnded, 1);
      expect(recorder.request, isNull);
    });

    test('does not record once disposed during the countdown', () async {
      final platform = FakeStartCountdownPlatform();
      final controller = await build(platform);

      await start(controller, _Countdown(whileShown: controller.dispose));

      expect(recorder.request, isNull);
      expect(platform.warmUpsEnded, 1);
    });

    group('heart rate from Apple Health', () {
      for (final choice in [true, false]) {
        test(
          'is asked about once and then follows the answer $choice',
          () async {
            final preferences = FakePreferencesStore();
            final platform = FakeStartCountdownPlatform();
            final controller = await build(
              platform,
              countdown: false,
              healthHeartRate: createTestHealthHeartRate(
                preferences: preferences,
                canReadLive: () async => true,
              ),
            );
            addTearDown(controller.dispose);
            var questions = 0;
            Future<bool?> ask() async {
              questions++;
              // Settled before the permission prompt and the recording.
              expect(platform.notificationRequests, 0);
              expect(recorder.request, isNull);
              return choice;
            }

            await start(controller, _Countdown(), askHealthHeartRate: ask);

            expect(questions, 1);
            expect(recorder.request?.healthHeartRateEnabled, choice);

            await recording.discard();
            await start(controller, _Countdown());
            expect(recorder.request?.healthHeartRateEnabled, choice);
          },
        );
      }

      test('stays off and is asked again when the question was left '
          'unanswered or the answer could not be saved', () async {
        final preferences = FakePreferencesStore();
        final controller = await build(
          FakeStartCountdownPlatform(),
          countdown: false,
          healthHeartRate: createTestHealthHeartRate(
            preferences: preferences,
            canReadLive: () async => true,
          ),
        );
        addTearDown(controller.dispose);

        await start(
          controller,
          _Countdown(),
          askHealthHeartRate: () async => null,
        );
        expect(recording.state.status, ActivityRecordingStatus.recording);
        expect(recorder.request?.healthHeartRateEnabled, isFalse);
        await recording.discard();

        preferences.failWrites = true;
        var questions = 0;
        await start(
          controller,
          _Countdown(),
          askHealthHeartRate: () async {
            questions++;
            return true;
          },
        );
        expect(questions, 1);
        expect(recording.state.status, ActivityRecordingStatus.recording);
        expect(recorder.request?.healthHeartRateEnabled, isFalse);
      });

      test('does not record once disposed during the question', () async {
        final controller = await build(
          FakeStartCountdownPlatform(),
          countdown: false,
          healthHeartRate: createTestHealthHeartRate(
            canReadLive: () async => true,
          ),
        );

        await start(
          controller,
          _Countdown(),
          askHealthHeartRate: () async {
            controller.dispose();
            return true;
          },
        );

        expect(recorder.request, isNull);
      });
    });
  });
}
