import 'dart:async';

import 'package:async/async.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/location/location_settings.dart';
import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/models/active_activity_session.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/activity_recording_service.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';
import 'package:endurain/features/activity/services/native_activity_recorder_channel.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/active_activity_session_x.dart';
import '../../../helpers/recorded_track_builders.dart';
import '../../../helpers/recording_location_platform_adapter.dart';

void main() {
  group('ActivityRecordingService', () {
    test('starts recording and emits state', () async {
      final startedAt = DateTime.utc(2026, 5, 30, 10);
      final recorder = _ControllableRecorder();
      final diagnostics = _FakeDiagnosticsRecorder();
      final service = _buildService(
        recorder: recorder,
        diagnostics: diagnostics,
        now: () => startedAt,
      );
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);

      expect(service.state.status, ActivityRecordingStatus.recording);
      expect(service.state.activityType, ActivityType.run);
      expect(service.state.startedAt, startedAt);
      expect(service.state.track.pointCount, 0);
      expect(service.state.track.segmentCount, 1);
      expect(service.state.track.lastSegmentHasPoints, isFalse);
      expect(recorder.startCount, 1);
      expect(
        diagnostics.events,
        containsAllInOrder([
          DiagnosticsEvents.activityStartRequested,
          DiagnosticsEvents.activityStarted,
        ]),
      );
    });

    test(
      'reconnects to a live recording without changing its session',
      () async {
        final startedAt = DateTime.utc(2026, 5, 30, 10);
        final recorder = _ControllableRecorder()
          ..recoveredSession = ActiveActivitySession(
            localSessionId: 'existing_session',
            activityType: ActivityType.ride,
            status: ActiveActivityStatus.recording,
            startedAt: startedAt,
            resumedAt: startedAt.add(const Duration(minutes: 4)),
            elapsedDurationSeconds: 60,
            connectionOrigin: 'https://example.com',
            connectionProfileId: 'existing_profile',
          );
        recorder.emitPoints([_point(latitude: 41.1, longitude: -8.6)]);
        final service = _buildService(
          recorder: recorder,
          now: () => startedAt.add(const Duration(minutes: 5)),
        );
        addTearDown(service.dispose);

        expect(await service.recoverActiveSession(), isTrue);
        expect(service.state.status, ActivityRecordingStatus.recording);
        expect(service.state.elapsedDurationSeconds, 120);
        expect(service.state.startedAt, startedAt);
        expect(service.state.endedAt, isNull);
        expect(service.localSessionId, 'existing_session');
        expect(service.connectionOrigin, 'https://example.com');
        expect(service.connectionProfileId, 'existing_profile');

        recorder.emitPoints([
          _point(
            latitude: 41.2,
            longitude: -8.7,
            timestamp: startedAt.add(const Duration(minutes: 5)),
          ),
        ]);
        await pumpEventQueue();

        expect(service.state.track.pointCount, 2);
        expect(recorder.startCount, 0);
        expect(recorder.pauseCount, 0);
        expect(recorder.resumeCount, 0);
        expect(recorder.discardCount, 0);
      },
    );

    group('recovery handoff', () {
      final startedAt = DateTime.utc(2026, 5, 30, 10);

      _ControllableRecorder recorderFor(ActiveActivityStatus status) {
        return _ControllableRecorder()
          ..recoveredSession = ActiveActivitySession(
            localSessionId: 'existing_session',
            activityType: ActivityType.run,
            status: status,
            startedAt: startedAt,
          );
      }

      for (final status in [
        ActiveActivityStatus.recording,
        ActiveActivityStatus.paused,
        ActiveActivityStatus.failed,
      ]) {
        test('preserves a $status session before its first fix', () async {
          final recorder = recorderFor(status);
          final service = _buildService(recorder: recorder);
          addTearDown(service.dispose);

          expect(await service.recoverActiveSession(), isTrue);
          expect(
            service.state.status,
            status == ActiveActivityStatus.recording
                ? ActivityRecordingStatus.recording
                : ActivityRecordingStatus.paused,
          );
          expect(service.localSessionId, 'existing_session');
          expect(service.state.track.pointCount, 0);
          expect(service.state.endedAt, isNull);
          expect(recorder.discardCount, 0);
        });
      }

      test('replays overlapping and late batches exactly once', () async {
        final recorder = recorderFor(ActiveActivityStatus.recording);
        final first = _point(latitude: 41.1, longitude: -8.6);
        final overlapping = _point(latitude: 41.2, longitude: -8.7);
        final late = _point(latitude: 41.3, longitude: -8.8);
        recorder.emitPoints([first]);
        final drain = Completer<List<RecordedActivityPoint>>();
        recorder.drainOverride = (_) => drain.future;
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        final recovery = service.recoverActiveSession();
        await pumpEventQueue();
        recorder.emitPoints([overlapping]);
        await pumpEventQueue();
        drain.complete([first, overlapping]);
        recorder.emitPoints([late]);
        expect(await recovery, isTrue);
        await pumpEventQueue();

        expect(_latitudes(service.state), [41.1, 41.2, 41.3]);
        expect(recorder.discardCount, 0);
      });

      test('times out a reading held during recovery from when it arrived', () {
        fakeAsync((async) {
          var now = DateTime.utc(2026, 5, 30, 10);
          final recorder = recorderFor(ActiveActivityStatus.recording);
          final drain = Completer<List<RecordedActivityPoint>>();
          recorder.drainOverride = (_) => drain.future;
          final service = _buildService(recorder: recorder, now: () => now);
          void elapse(int seconds) {
            for (var i = 0; i < seconds; i++) {
              now = now.add(const Duration(seconds: 1));
              async.elapse(const Duration(seconds: 1));
            }
          }

          unawaited(service.recoverActiveSession());
          async.flushMicrotasks();
          recorder._controller.add(
            ActivityRecorderEvent.sensorReading(
              RecordedSensorSample(
                kind: RecordedSensorKind.heartRate,
                timestamp: now,
                value: 142,
              ),
              localSessionId: 'existing_session',
            ),
          );
          async.flushMicrotasks();
          elapse(7);
          drain.complete(const []);
          async.flushMicrotasks();

          expect(service.state.currentHeartRateBpm, 142);
          elapse(2);
          expect(service.state.currentHeartRateBpm, 142);
          elapse(1);
          expect(service.state.currentHeartRateBpm, isNull);

          service.dispose();
          async.flushMicrotasks();
        });
      });

      test('times out a reading held behind an auto-resume from when it '
          'arrived', () {
        fakeAsync((async) {
          var now = DateTime.utc(2026, 5, 30, 10);
          ActiveActivitySession session(
            ActiveActivityStatus status, {
            DateTime? resumedAt,
          }) => ActiveActivitySession(
            localSessionId: 'existing_session',
            activityType: ActivityType.run,
            status: status,
            startedAt: startedAt,
            elapsedDurationSeconds: 60,
            resumedAt: resumedAt,
            pausedAutomatically: status == ActiveActivityStatus.paused,
          );
          final recorder = _ControllableRecorder()
            ..recoveredSession = session(ActiveActivityStatus.paused);
          final drain = Completer<List<RecordedActivityPoint>>();
          recorder.drainOverride = (_) => drain.future;
          final service = _buildService(recorder: recorder, now: () => now);
          void elapse(int seconds) {
            for (var i = 0; i < seconds; i++) {
              now = now.add(const Duration(seconds: 1));
              async.elapse(const Duration(seconds: 1));
            }
          }

          unawaited(service.recoverActiveSession());
          async.flushMicrotasks();
          recorder.emitAutoResumed(
            session(ActiveActivityStatus.recording, resumedAt: now),
          );
          elapse(3);
          recorder._controller.add(
            ActivityRecorderEvent.sensorReading(
              RecordedSensorSample(
                kind: RecordedSensorKind.heartRate,
                timestamp: now,
                value: 142,
              ),
              localSessionId: 'existing_session',
            ),
          );
          async.flushMicrotasks();
          elapse(4);
          drain.complete(const []);
          async.flushMicrotasks();

          expect(service.state.status, ActivityRecordingStatus.recording);
          elapse(5);
          expect(service.state.currentHeartRateBpm, 142);
          elapse(1);
          expect(service.state.currentHeartRateBpm, isNull);

          service.dispose();
          async.flushMicrotasks();
        });
      });

      test('fills a missing live batch from durable storage', () async {
        final recorder = recorderFor(ActiveActivityStatus.recording);
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);
        await service.recoverActiveSession();

        recorder._drained.add(_point(latitude: 41.1, longitude: -8.6));
        recorder.emitPoints([_point(latitude: 41.2, longitude: -8.7)]);
        await pumpEventQueue();

        expect(_latitudes(service.state), [41.1, 41.2]);
        expect(service.state.status, ActivityRecordingStatus.recording);
      });

      test('ignores batches belonging to another session', () async {
        final recorder = recorderFor(ActiveActivityStatus.recording);
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);
        await service.recoverActiveSession();

        recorder._controller.add(
          ActivityRecorderEvent.pointBatchAvailable(
            [_point(latitude: 41.1, longitude: -8.6)],
            localSessionId: 'different_session',
            pointOffset: 0,
          ),
        );
        await pumpEventQueue();

        expect(service.state.track.pointCount, 0);
        expect(service.localSessionId, 'existing_session');
      });

      test('keeps a failure delivered during recovery visible', () async {
        final recorder = recorderFor(ActiveActivityStatus.recording);
        final drain = Completer<List<RecordedActivityPoint>>();
        recorder.drainOverride = (_) => drain.future;
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        final recovery = service.recoverActiveSession();
        await pumpEventQueue();
        recorder.emitFailure(ActivityRecorderFailureReason.permissionLost);
        await pumpEventQueue();
        drain.complete([_point(latitude: 41.1, longitude: -8.6)]);
        expect(await recovery, isTrue);

        expect(service.state.status, ActivityRecordingStatus.failed);
        expect(
          service.state.lastError,
          ActivityRecordingError.locationPermissionDenied,
        );
        expect(service.state.track.pointCount, 1);
        expect(recorder.discardCount, 0);
      });

      test('retries a failed drain without discarding the session', () async {
        final recorder = recorderFor(ActiveActivityStatus.recording)
          ..drainOverride = (_) async => throw StateError('read failed');
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        expect(await service.recoverActiveSession(), isTrue);
        expect(service.state.status, ActivityRecordingStatus.failed);
        expect(service.state.lastError, ActivityRecordingError.localSaveFailed);
        expect(recorder.discardCount, 0);

        recorder.drainOverride = null;
        expect(await service.recoverActiveSession(), isTrue);
        expect(service.state.status, ActivityRecordingStatus.recording);
        expect(recorder.recoverCount, 2);
      });

      test(
        'recovers an existing session when native start rejects replacement',
        () async {
          final recorder = recorderFor(ActiveActivityStatus.recording);
          recorder.startErrors.add(
            PlatformException(
              code: NativeActivityRecorderChannelContract.errorInvalidState,
            ),
          );
          recorder.emitPoints([_point(latitude: 41.1, longitude: -8.6)]);
          final service = _buildService(recorder: recorder);
          addTearDown(service.dispose);

          await service.start(activityType: ActivityType.ride);

          expect(recorder.startCount, 1);
          expect(recorder.discardCount, 0);
          expect(service.localSessionId, 'existing_session');
          expect(service.state.status, ActivityRecordingStatus.recording);
          expect(service.state.activityType, ActivityType.run);
          expect(service.state.track.pointCount, 1);
        },
      );

      test('does not re-adopt a session once it is completed', () async {
        final recorder = recorderFor(ActiveActivityStatus.recording)
          ..recoveredSession = null;
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);
        await service.start(activityType: ActivityType.walk);
        recorder.emitPoints([_point(latitude: 41.1, longitude: -8.6)]);
        await pumpEventQueue();
        await service.stop();
        expect(service.state.status, ActivityRecordingStatus.completed);
        recorder.recoveredSession = ActiveActivitySession(
          localSessionId: 'existing_session',
          activityType: ActivityType.walk,
          status: ActiveActivityStatus.completed,
          startedAt: startedAt,
        );
        final states = <ActivityRecordingState>[];
        final subscription = service.stateStream.listen(states.add);
        addTearDown(subscription.cancel);

        expect(await service.recoverActiveSession(), isFalse);
        await pumpEventQueue();

        expect(recorder.recoverCount, 0);
        expect(states, isEmpty);
        expect(service.state.status, ActivityRecordingStatus.completed);
      });

      test('waits for a stop in flight instead of re-adopting', () async {
        final recorder = recorderFor(ActiveActivityStatus.recording)
          ..recoveredSession = null;
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);
        await service.start(activityType: ActivityType.walk);
        recorder.emitPoints([_point(latitude: 41.1, longitude: -8.6)]);
        await pumpEventQueue();
        final gate = Completer<void>();
        recorder.stopGate = gate.future;
        recorder.recoveredSession = ActiveActivitySession(
          localSessionId: 'existing_session',
          activityType: ActivityType.walk,
          status: ActiveActivityStatus.stopping,
          startedAt: startedAt,
        );
        final statuses = <ActivityRecordingStatus>[];
        final subscription = service.stateStream.listen(
          (state) => statuses.add(state.status),
        );
        addTearDown(subscription.cancel);

        final stopping = service.stop();
        await pumpEventQueue();
        final recovery = service.recoverActiveSession();
        await pumpEventQueue();
        expect(recorder.recoverCount, 0);
        gate.complete();
        await stopping;

        expect(await recovery, isFalse);
        expect(recorder.recoverCount, 0);
        expect(statuses, isNot(contains(ActivityRecordingStatus.recording)));
        expect(service.state.status, ActivityRecordingStatus.completed);
      });

      test('coalesces recovery and blocks a concurrent start', () async {
        final recorder = recorderFor(ActiveActivityStatus.recording);
        final drain = Completer<List<RecordedActivityPoint>>();
        recorder.drainOverride = (_) => drain.future;
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        final recovery = service.recoverActiveSession();
        final second = service.recoverActiveSession();
        final start = service.start(activityType: ActivityType.ride);
        await pumpEventQueue();
        expect(recorder.startCount, 0);
        drain.complete([]);
        expect(await recovery, isTrue);
        expect(await second, isFalse);
        await start;

        expect(recorder.recoverCount, 1);
        expect(recorder.startCount, 0);
        expect(service.state.activityType, ActivityType.run);
      });

      test('does not emit or discard after disposal during recovery', () async {
        final recorder = recorderFor(ActiveActivityStatus.recording);
        final drain = Completer<List<RecordedActivityPoint>>();
        recorder.drainOverride = (_) => drain.future;
        final service = _buildService(recorder: recorder);

        final recovery = service.recoverActiveSession();
        await pumpEventQueue();
        service.dispose();
        drain.complete([]);

        expect(await recovery, isFalse);
        expect(recorder.discardCount, 0);
      });

      test(
        'concurrent resume requests only resume the recorder once',
        () async {
          final recorder = recorderFor(ActiveActivityStatus.paused);
          final service = _buildService(recorder: recorder);
          addTearDown(service.dispose);
          await service.recoverActiveSession();

          await Future.wait([service.resume(), service.resume()]);

          expect(service.state.status, ActivityRecordingStatus.recording);
          expect(recorder.resumeCount, 1);
        },
      );

      test('continues elapsed time and does not count an explicit pause', () {
        fakeAsync((clock) {
          final recorder = recorderFor(ActiveActivityStatus.recording)
            ..recoveredSession = ActiveActivitySession(
              localSessionId: 'existing_session',
              activityType: ActivityType.run,
              status: ActiveActivityStatus.recording,
              startedAt: startedAt.subtract(const Duration(minutes: 5)),
              resumedAt: startedAt.subtract(const Duration(minutes: 1)),
              elapsedDurationSeconds: 60,
            );
          final service = _buildService(
            recorder: recorder,
            now: clock.getClock(startedAt).now,
          );

          unawaited(service.recoverActiveSession());
          clock.flushMicrotasks();
          expect(service.state.elapsedDurationSeconds, 120);
          clock.elapse(const Duration(seconds: 5));
          expect(service.state.elapsedDurationSeconds, 125);
          unawaited(service.pause());
          clock.flushMicrotasks();
          clock.elapse(const Duration(seconds: 10));
          expect(service.state.elapsedDurationSeconds, 125);
          service.dispose();
          clock.flushMicrotasks();
        });
      });
    });

    test('forwards background config to the recorder', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      const config = BackgroundLocationConfig(
        notificationTitle: 'Recording activity',
        notificationText: 'Tracking your location.',
      );
      service.configureBackgroundTracking(config);
      await service.start(activityType: ActivityType.run);

      expect(recorder.lastStartRequest?.backgroundConfig, same(config));
    });

    test('forwards the audio announcement config to the recorder', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      const config = AudioAnnouncementConfig(
        maxSpeedMetersPerSecond: 12,
        enabled: true,
        duckOtherAudio: true,
        intervalUnit: SplitIntervalUnit.distance,
        distanceIntervalMeters: 1000,
        timeIntervalSeconds: 300,
        useImperialUnits: false,
        metric: AudioAnnouncementMetric.pace,
        languageTag: 'en-US',
        distanceUnitTemplate: '{value} km',
        metricUnitTemplate: '{value} per kilometer',
        metricLabel: 'Pace',
        messageTemplate:
            'Distance {distance}. Time {duration}. '
            'Lap {lapMetric}. Overall {overallMetric}.',
      );
      service.configureAudioAnnouncements(config);
      await service.start(activityType: ActivityType.run);

      expect(recorder.lastStartRequest?.audioAnnouncementConfig, same(config));
    });

    test('configureAudioAnnouncements applies to the next start', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      const config = AudioAnnouncementConfig(
        maxSpeedMetersPerSecond: 12,
        enabled: true,
        duckOtherAudio: false,
        intervalUnit: SplitIntervalUnit.time,
        distanceIntervalMeters: 1000,
        timeIntervalSeconds: 300,
        useImperialUnits: true,
        metric: AudioAnnouncementMetric.pace,
        languageTag: 'fr-FR',
        distanceUnitTemplate: '{value} mi',
        metricUnitTemplate: '{value} per mile',
        metricLabel: 'Allure',
        messageTemplate:
            'Distance {distance}. Temps {duration}. '
            'Tour {lapMetric}. Total {overallMetric}.',
      );
      service.configureAudioAnnouncements(config);

      await service.start(activityType: ActivityType.run);

      expect(recorder.lastStartRequest?.audioAnnouncementConfig, same(config));
    });

    test('uses configured background tracking for recording starts', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final recorder = _ControllableRecorder();
      final service = _buildService(
        recorder: recorder,
        locationService: _location(LocationAccess.always),
      );
      service.configureBackgroundTracking(
        const BackgroundLocationConfig(
          notificationTitle: 'Recording activity',
          notificationText: 'Tracking your location.',
        ),
      );
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);

      expect(service.state.status, ActivityRecordingStatus.recording);
      expect(recorder.lastStartRequest?.backgroundConfig, isNotNull);
    });

    test('a discard keeps the setup for the next recording', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);
      final announcements = _announcements();
      const background = BackgroundLocationConfig(
        notificationTitle: 'Recording activity',
        notificationText: 'Tracking your location.',
      );
      const autoPause = MovementAutoPauseConfig(enabled: true);
      service
        ..configureAudioAnnouncements(announcements)
        ..configureBackgroundTracking(background)
        ..configureAutoPause(autoPause);

      await service.discard();
      await service.start(activityType: ActivityType.run);

      final request = recorder.lastStartRequest;
      expect(request?.audioAnnouncementConfig, same(announcements));
      expect(request?.backgroundConfig, same(background));
      expect(request?.autoPauseConfig, same(autoPause));
    });

    test('records in the background on iOS with while-in-use access', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final recorder = _ControllableRecorder();
      final service = _buildService(
        recorder: recorder,
        locationService: _location(LocationAccess.whileInUse),
      );
      addTearDown(service.dispose);

      service.configureBackgroundTracking(
        const BackgroundLocationConfig(
          notificationTitle: 'Recording activity',
          notificationText: 'Tracking your location.',
        ),
      );
      await service.start(activityType: ActivityType.run);

      expect(service.state.status, ActivityRecordingStatus.recording);
      expect(recorder.startCount, 1);
    });

    // ── Stale native session self-heal (B2) ────────────────────────────────
    //
    // The native recorder rejects `start` with `invalid_state` while its
    // durable store still holds a recoverable session. A start that failed
    // before collecting any point used to leave one behind, permanently
    // blocking every later start until the process restarted.

    test('discards a stale native session and retries when start reports '
        'invalid_state', () async {
      final recorder = _ControllableRecorder();
      recorder.startErrors.add(
        PlatformException(
          code: NativeActivityRecorderChannelContract.errorInvalidState,
          message: 'A recoverable session already exists',
        ),
      );
      final diagnostics = _FakeDiagnosticsRecorder();
      final service = _buildService(
        recorder: recorder,
        diagnostics: diagnostics,
      );
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);

      // The stale session was discarded and start retried exactly once.
      expect(recorder.discardCount, 1);
      expect(recorder.startCount, 2);
      expect(service.state.status, ActivityRecordingStatus.recording);
      expect(service.state.lastError, isNull);
      expect(
        diagnostics.events,
        contains(DiagnosticsEvents.activityStaleSessionCleared),
      );
    });

    test(
      'does not retry start for a non invalid_state platform error',
      () async {
        final recorder = _ControllableRecorder();
        recorder.startErrors.add(
          PlatformException(
            code: NativeActivityRecorderChannelContract.errorServiceStartFailed,
            message: 'Unable to start recorder service',
          ),
        );
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);

        // No discard, no retry: a service-start failure is not a stale session.
        expect(recorder.discardCount, 0);
        expect(recorder.startCount, 1);
        expect(service.state.status, ActivityRecordingStatus.failed);
        expect(
          service.state.lastError,
          ActivityRecordingError.locationStreamFailed,
        );
      },
    );

    test('fails when the retry after invalid_state also fails', () async {
      final recorder = _ControllableRecorder();
      final staleError = PlatformException(
        code: NativeActivityRecorderChannelContract.errorInvalidState,
        message: 'A recoverable session already exists',
      );
      recorder.startErrors.addAll([staleError, staleError]);
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);

      expect(recorder.discardCount, 1);
      expect(recorder.startCount, 2);
      expect(service.state.status, ActivityRecordingStatus.failed);
      expect(
        service.state.lastError,
        ActivityRecordingError.locationStreamFailed,
      );
    });

    test('does not start when location services are disabled', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(
        recorder: recorder,
        locationService: LocationService(
          platformAdapter: RecordingLocationPlatformAdapter(
            serviceEnabled: false,
          ),
        ),
      );
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);

      expect(service.state.status, ActivityRecordingStatus.failed);
      expect(
        service.state.lastError,
        ActivityRecordingError.locationServiceDisabled,
      );
      expect(recorder.startCount, 0);
    });

    test('does not start when permission is denied', () async {
      final recorder = _ControllableRecorder();
      final adapter = RecordingLocationPlatformAdapter(
        permission: LocationAccess.denied,
        requestedPermission: LocationAccess.denied,
      );
      final service = _buildService(
        recorder: recorder,
        locationService: LocationService(platformAdapter: adapter),
      );
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);

      expect(service.state.status, ActivityRecordingStatus.failed);
      expect(
        service.state.lastError,
        ActivityRecordingError.locationPermissionDenied,
      );
      expect(adapter.requestPermissionCalled, isTrue);
      expect(recorder.startCount, 0);
    });

    test('does not start when permission is denied forever', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(
        recorder: recorder,
        locationService: _location(LocationAccess.deniedForever),
      );
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);

      expect(service.state.status, ActivityRecordingStatus.failed);
      expect(
        service.state.lastError,
        ActivityRecordingError.locationPermissionDeniedForever,
      );
      expect(recorder.startCount, 0);
    });

    test('does not start with approximate location only', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(
        recorder: recorder,
        locationService: LocationService(
          platformAdapter: RecordingLocationPlatformAdapter(
            accuracy: LocationPrecision.reduced,
            requestedAccuracy: LocationPrecision.reduced,
          ),
        ),
      );
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);

      expect(service.state.status, ActivityRecordingStatus.failed);
      expect(
        service.state.lastError,
        ActivityRecordingError.locationPrecisionRequired,
      );
      expect(recorder.startCount, 0);
    });

    test('does not resume once location became approximate', () async {
      final recorder = _ControllableRecorder();
      final adapter = RecordingLocationPlatformAdapter(
        requestedAccuracy: LocationPrecision.reduced,
      );
      final service = _buildService(
        recorder: recorder,
        locationService: LocationService(platformAdapter: adapter),
      );
      addTearDown(service.dispose);
      await service.start(activityType: ActivityType.run);
      await service.pause();

      adapter.accuracy = LocationPrecision.reduced;
      await service.resume();

      expect(service.state.status, ActivityRecordingStatus.paused);
      expect(
        service.state.lastError,
        ActivityRecordingError.locationPrecisionRequired,
      );
      expect(recorder.resumeCount, 0);
    });

    test('a resume refused again reports its error anew', () async {
      final adapter = RecordingLocationPlatformAdapter(
        requestedAccuracy: LocationPrecision.reduced,
      );
      final service = _buildService(
        recorder: _ControllableRecorder(),
        locationService: LocationService(platformAdapter: adapter),
      );
      addTearDown(service.dispose);
      await service.start(activityType: ActivityType.run);
      await service.pause();
      adapter.accuracy = LocationPrecision.reduced;

      await service.resume();
      final first = service.state;
      await service.resume();

      expect(first.lastError, ActivityRecordingError.locationPrecisionRequired);
      expect(service.state.lastError, first.lastError);
      expect(service.state.errorOccurrence, isNot(same(first.errorOccurrence)));
    });

    test('records recorder point batches as track points', () async {
      final recorder = _ControllableRecorder();
      final diagnostics = _FakeDiagnosticsRecorder();
      final service = _buildService(
        recorder: recorder,
        diagnostics: diagnostics,
      );
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);
      recorder.emitPoints([_point(latitude: 41.1, longitude: -8.6)]);
      await pumpEventQueue();

      expect(service.state.track.pointCount, 1);
      expect(_onlyPoint(service.state).latitude, 41.1);
      expect(_onlyPoint(service.state).longitude, -8.6);
      expect(
        diagnostics.events,
        contains(DiagnosticsEvents.activityPointMilestone),
      );
    });

    test('emits a single state update for a multi-point batch', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);
      final states = <ActivityRecordingState>[];
      final subscription = service.stateStream.listen(states.add);
      addTearDown(subscription.cancel);

      recorder.emitPoints([
        for (var i = 0; i < 10; i += 1)
          _point(latitude: 41 + i * 0.01, longitude: -8),
      ]);
      await pumpEventQueue();

      // The whole 10-point batch must produce exactly one emission, not one
      // per point.
      expect(states, hasLength(1));
      expect(states.single.track.pointCount, 10);
      expect(service.state.track.pointCount, 10);
      expect(service.state.track.segmentCount, 1);
    });

    test('updates elapsed duration while recording without GPS points', () {
      fakeAsync((async) {
        var now = DateTime.utc(2026, 5, 30, 10);
        final service = _buildService(
          recorder: _ControllableRecorder(),
          now: () => now,
        );

        unawaited(service.start(activityType: ActivityType.run));
        async.flushMicrotasks();

        expect(service.state.elapsedDurationSeconds, 0);

        now = now.add(const Duration(seconds: 1));
        async.elapse(const Duration(seconds: 1));

        expect(service.state.status, ActivityRecordingStatus.recording);
        expect(service.state.track.pointCount, 0);
        expect(service.state.elapsedDurationSeconds, 1);

        service.dispose();
      });
    });

    test('clears the live speed while no point arrives and shows it again '
        'once points do', () {
      fakeAsync((async) {
        var now = DateTime.utc(2026, 5, 30, 10);
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder, now: () => now);
        void elapse(int seconds) {
          for (var i = 0; i < seconds; i++) {
            now = now.add(const Duration(seconds: 1));
            async.elapse(const Duration(seconds: 1));
          }
        }

        unawaited(service.start(activityType: ActivityType.run));
        async.flushMicrotasks();
        elapse(5);
        recorder.emitPoints(_walk(6));
        async.flushMicrotasks();

        elapse(9);
        expect(service.state.liveSpeedMetersPerSecond, closeTo(2.5, 0.1));

        elapse(1);
        expect(service.state.status, ActivityRecordingStatus.recording);
        expect(service.state.liveSpeedMetersPerSecond, isNull);

        recorder.emitPoints(_walk(1, startIndex: 6));
        async.flushMicrotasks();
        expect(service.state.liveSpeedMetersPerSecond, closeTo(2.5, 0.1));

        service.dispose();
      });
    });

    test('does not count paused time in elapsed duration', () {
      fakeAsync((async) {
        var now = DateTime.utc(2026, 5, 30, 10);
        final service = _buildService(
          recorder: _ControllableRecorder(),
          now: () => now,
        );

        unawaited(service.start(activityType: ActivityType.ride));
        async.flushMicrotasks();
        now = now.add(const Duration(seconds: 3));
        unawaited(service.pause());
        async.flushMicrotasks();

        expect(service.state.status, ActivityRecordingStatus.paused);
        expect(service.state.elapsedDurationSeconds, 3);

        now = now.add(const Duration(seconds: 10));
        async.elapse(const Duration(seconds: 10));

        expect(service.state.elapsedDurationSeconds, 3);

        unawaited(service.resume());
        async.flushMicrotasks();
        now = now.add(const Duration(seconds: 2));
        async.elapse(const Duration(seconds: 2));

        expect(service.state.status, ActivityRecordingStatus.recording);
        expect(service.state.elapsedDurationSeconds, 5);

        service.dispose();
      });
    });

    test('pause and resume update state and delegate to recorder', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.ride);
      await service.pause();

      expect(service.state.status, ActivityRecordingStatus.paused);
      expect(recorder.pauseCount, 1);

      await service.resume();

      expect(service.state.status, ActivityRecordingStatus.recording);
      expect(recorder.resumeCount, 1);
    });

    test('pause and resume split track points into segments', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);
      recorder.emitPoints([_point(latitude: 41.1, longitude: -8.6)]);
      await pumpEventQueue();
      await service.pause();
      await service.resume();
      recorder.emitPoints([
        _point(latitude: 41.2, longitude: -8.7, segmentIndex: 1),
      ]);
      await pumpEventQueue();

      expect(service.state.track.pointCount, 2);
      expect(service.state.track.segmentCount, 2);
      final route = service.state.track.route;
      expect(route.first.single.latitude, 41.1);
      expect(route.last.single.latitude, 41.2);
    });

    group('manual laps', () {
      final startedAt = DateTime.utc(2026, 5, 30, 10);
      final firstMark = RecordingLapMark(
        at: startedAt.add(const Duration(milliseconds: 10500)),
        elapsedSeconds: 10,
      );

      test('a press records the mark and the distance up to it', () async {
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder, now: () => startedAt);
        addTearDown(service.dispose);
        await service.start(activityType: ActivityType.run);
        recorder.emitPoints(_walk(11));
        await pumpEventQueue();
        final distanceAtPress = service.state.track.stats.distanceMeters;

        recorder.lapMarks.add(firstMark);
        await service.markLap();
        recorder.emitPoints(_walk(10, startIndex: 11));
        await pumpEventQueue();

        expect(service.state.laps, [firstMark]);
        final laps = service.state.recordingLaps;
        expect(laps, hasLength(2));
        expect(laps.first.durationSeconds, 10);
        expect(laps.first.distanceMeters, distanceAtPress);
        expect(
          laps.last.distanceMeters,
          closeTo(
            service.state.track.stats.distanceMeters - distanceAtPress,
            1e-9,
          ),
        );
      });

      test('a recovered recording rebuilds the same lap distances', () async {
        final points = _walk(21);
        final recorder = _ControllableRecorder()
          ..recoveredSession = ActiveActivitySession(
            localSessionId: 'existing_session',
            activityType: ActivityType.run,
            status: ActiveActivityStatus.recording,
            startedAt: startedAt,
            laps: [firstMark],
          )
          ..drainOverride = (offset) async =>
              offset == 0 ? points : const <RecordedActivityPoint>[];
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        expect(await service.recoverActiveSession(), isTrue);

        final upToPress = trackOfPoints([
          for (final point in points.take(11)) point.toTrackPoint(),
        ], activityType: ActivityType.run);
        expect(service.state.laps, [firstMark]);
        expect(
          service.state.recordingLaps.first.distanceMeters,
          upToPress.stats.distanceMeters,
        );
      });

      test('a press while paused does not reach the recorder', () async {
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);
        await service.start(activityType: ActivityType.run);
        await service.pause();

        await service.markLap();

        expect(recorder.markLapCount, 0);
        expect(service.state.laps, isEmpty);
      });

      test('a press the recorder ignores adds no lap', () async {
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);
        await service.start(activityType: ActivityType.run);

        await service.markLap();

        expect(recorder.markLapCount, 1);
        expect(service.state.laps, isEmpty);
        expect(service.state.recordingLaps, isEmpty);
        expect(service.state.status, ActivityRecordingStatus.recording);
      });

      test('a press the recorder cannot save fails the recording', () async {
        final recorder = _ControllableRecorder()
          ..markLapError = PlatformException(
            code: NativeActivityRecorderChannelContract.errorStoreWriteFailed,
          );
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);
        await service.start(activityType: ActivityType.run);

        await service.markLap();

        expect(service.state.status, ActivityRecordingStatus.failed);
        expect(service.state.lastError, ActivityRecordingError.localSaveFailed);
      });
    });

    group('auto-pause bridging', () {
      ActiveActivitySession session({
        required ActiveActivityStatus status,
        required DateTime startedAt,
        int elapsedDurationSeconds = 0,
        bool pausedAutomatically = false,
        DateTime? resumedAt,
      }) {
        return ActiveActivitySession(
          localSessionId: 'session_1',
          activityType: ActivityType.run,
          status: status,
          startedAt: startedAt,
          elapsedDurationSeconds: elapsedDurationSeconds,
          pausedAutomatically: pausedAutomatically,
          resumedAt: resumedAt,
        );
      }

      test(
        'an autonomous auto-pause event pauses and freezes elapsed time',
        () async {
          final startedAt = DateTime.utc(2026, 6, 3, 9);
          final recorder = _ControllableRecorder();
          final service = _buildService(
            recorder: recorder,
            now: () => startedAt,
          );
          addTearDown(service.dispose);

          await service.start(activityType: ActivityType.run);
          recorder.emitAutoPaused(
            session(
              status: ActiveActivityStatus.paused,
              startedAt: startedAt,
              elapsedDurationSeconds: 42,
              pausedAutomatically: true,
            ),
          );
          await pumpEventQueue();

          expect(service.state.status, ActivityRecordingStatus.paused);
          expect(service.state.isAutoPaused, isTrue);
          expect(service.state.elapsedDurationSeconds, 42);
          // No recorder command was invoked (this is not a manual pause).
          expect(recorder.pauseCount, 0);
        },
      );

      test('a changed setting reaches the recorder only while a recording is '
          'active', () async {
        const config = MovementAutoPauseConfig(
          enabled: true,
          pauseDelay: Duration(seconds: 30),
        );
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        await service.updateAutoPause(config);
        expect(recorder.autoPauseUpdates, isEmpty);

        await service.start(activityType: ActivityType.run);
        await service.updateAutoPause(config);
        await service.pause();
        await service.updateAutoPause(const MovementAutoPauseConfig());

        expect(recorder.autoPauseUpdates.map((update) => update.enabled), [
          true,
          false,
        ]);
        expect(
          recorder.autoPauseUpdates.first.pauseDelay,
          const Duration(seconds: 30),
        );
      });

      test('an auto-resume event resumes recording, clears the indicator, and '
          'starts a new segment', () async {
        final startedAt = DateTime.utc(2026, 6, 3, 9);
        final resumedAt = startedAt.add(const Duration(minutes: 1));
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        recorder.emitPoints([_point(latitude: 41.1, longitude: -8.6)]);
        await pumpEventQueue();
        recorder.emitAutoPaused(
          session(
            status: ActiveActivityStatus.paused,
            startedAt: startedAt,
            pausedAutomatically: true,
          ),
        );
        await pumpEventQueue();
        recorder.emitAutoResumed(
          session(
            status: ActiveActivityStatus.recording,
            startedAt: startedAt,
            resumedAt: resumedAt,
          ),
        );
        recorder.emitPoints([
          _point(latitude: 41.2, longitude: -8.7, segmentIndex: 1),
        ]);
        await pumpEventQueue();

        expect(service.state.status, ActivityRecordingStatus.recording);
        expect(service.state.isAutoPaused, isFalse);
        expect(service.state.track.segmentCount, 2);
      });

      test(
        'an auto-resume event is ignored while manually paused (manual pause '
        'never auto-resumes)',
        () async {
          final recorder = _ControllableRecorder();
          final service = _buildService(recorder: recorder);
          addTearDown(service.dispose);

          await service.start(activityType: ActivityType.run);
          await service.pause();

          expect(service.state.status, ActivityRecordingStatus.paused);
          expect(service.state.isAutoPaused, isFalse);

          // A stray/buggy auto-resume event must never override a manual
          // pause.
          recorder.emitAutoResumed(
            session(
              status: ActiveActivityStatus.recording,
              startedAt: DateTime.utc(2026, 6, 3, 9),
            ),
          );
          await pumpEventQueue();

          expect(service.state.status, ActivityRecordingStatus.paused);
          expect(service.state.isAutoPaused, isFalse);
        },
      );

      test(
        'a duplicate auto-pause event while already paused is a no-op',
        () async {
          final startedAt = DateTime.utc(2026, 6, 3, 9);
          final recorder = _ControllableRecorder();
          final service = _buildService(recorder: recorder);
          addTearDown(service.dispose);

          await service.start(activityType: ActivityType.run);
          recorder.emitAutoPaused(
            session(
              status: ActiveActivityStatus.paused,
              startedAt: startedAt,
              elapsedDurationSeconds: 10,
              pausedAutomatically: true,
            ),
          );
          await pumpEventQueue();
          recorder.emitAutoPaused(
            session(
              status: ActiveActivityStatus.paused,
              startedAt: startedAt,
              elapsedDurationSeconds: 999,
              pausedAutomatically: true,
            ),
          );
          await pumpEventQueue();

          expect(service.state.elapsedDurationSeconds, 10);
        },
      );

      test('a manual pause while auto-paused becomes a manual pause', () async {
        final startedAt = DateTime.utc(2026, 6, 3, 9);
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        recorder.emitAutoPaused(
          session(
            status: ActiveActivityStatus.paused,
            startedAt: startedAt,
            pausedAutomatically: true,
          ),
        );
        await pumpEventQueue();
        await service.pause();

        expect(service.state.status, ActivityRecordingStatus.paused);
        expect(service.state.isAutoPaused, isFalse);
        // The recorder is told to pause, so it stops watching movement.
        expect(recorder.pauseCount, 1);

        recorder.emitAutoResumed(
          session(status: ActiveActivityStatus.recording, startedAt: startedAt),
        );
        await pumpEventQueue();
        expect(service.state.status, ActivityRecordingStatus.paused);
      });

      test(
        'sensor capture stops on auto-pause and restarts on auto-resume',
        () async {
          final startedAt = DateTime.utc(2026, 6, 3, 9);
          final storedSamples = <RecordedSensorSample>[];
          final pending = Completer<void>();
          final sensorRecorder = _StoredSensorRecorder(storedSamples)
            ..pendingWrite = pending.future;
          final readings = StreamController<({DateTime timestamp, int bpm})>();
          addTearDown(readings.close);
          final recorder = _ControllableRecorder();
          final service = _buildService(
            recorder: recorder,
            sensorRecorder: sensorRecorder,
            heartRateReadings: readings.stream,
          );
          addTearDown(service.dispose);

          await service.start(activityType: ActivityType.run);
          // 140 is in flight; 145 is queued behind it when the recorder
          // auto-pauses, so it must not reach the (now paused) recorder.
          readings
            ..add((timestamp: startedAt, bpm: 140))
            ..add((timestamp: startedAt, bpm: 145));
          await pumpEventQueue();
          recorder.emitAutoPaused(
            session(
              status: ActiveActivityStatus.paused,
              startedAt: startedAt,
              pausedAutomatically: true,
            ),
          );
          await pumpEventQueue();
          pending.complete();
          readings.add((timestamp: startedAt, bpm: 150));
          await pumpEventQueue();
          recorder.emitAutoResumed(
            session(
              status: ActiveActivityStatus.recording,
              startedAt: startedAt,
            ),
          );
          await pumpEventQueue();
          readings.add((timestamp: startedAt, bpm: 160));
          await pumpEventQueue();

          expect(storedSamples.map((sample) => sample.value), [140, 160]);
          expect(service.state.status, ActivityRecordingStatus.recording);
        },
      );

      test('a sample the recorder rejects as invalid_state is dropped, not a '
          'save failure', () async {
        final startedAt = DateTime.utc(2026, 6, 3, 9);
        final readings = StreamController<({DateTime timestamp, int bpm})>();
        addTearDown(readings.close);
        final recorder = _ControllableRecorder();
        final service = _buildService(
          recorder: recorder,
          sensorRecorder: _StoredSensorRecorder([])
            ..writeError = PlatformException(
              code: NativeActivityRecorderChannelContract.errorInvalidState,
            ),
          heartRateReadings: readings.stream,
        );
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        // Native already saved the session as auto-paused; Dart has not
        // heard the event yet.
        readings.add((timestamp: startedAt, bpm: 140));
        await pumpEventQueue();

        expect(service.state.status, ActivityRecordingStatus.recording);
        expect(service.state.lastError, isNull);
        await service.pause();
        expect(recorder.pauseCount, 1);
        expect(service.state.status, ActivityRecordingStatus.paused);
      });
    });

    group('point batch offsets', () {
      test('a pause during a gap drain is not a save failure', () async {
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);
        await service.start(activityType: ActivityType.run);

        // A batch was missed, so the next one triggers a gap drain.
        recorder._drained.add(_point(latitude: 41.0, longitude: -8.5));
        final drainGate = Completer<void>();
        recorder.drainOverride = (offset) async {
          await drainGate.future;
          return recorder._drained.sublist(offset);
        };
        recorder.emitPoints([_point(latitude: 41.1, longitude: -8.6)]);
        await pumpEventQueue();
        await service.pause();
        drainGate.complete();
        await pumpEventQueue();

        expect(service.state.status, ActivityRecordingStatus.paused);
        expect(service.state.lastError, isNull);
      });

      test('drains a gap longer than one page in pages', () async {
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);
        await service.start(activityType: ActivityType.run);
        final sessionId = service.localSessionId!;

        // 2500 points persisted while no batch reached Dart, then a batch.
        final missed = _walk(2500);
        recorder._drained.addAll(missed);
        final last = _walk(1, startIndex: 2500);
        recorder._drained.addAll(last);
        recorder._controller.add(
          ActivityRecorderEvent.pointBatchAvailable(
            last,
            localSessionId: sessionId,
            pointOffset: 2500,
          ),
        );
        await pumpEventQueue();

        expect(service.state.lastError, isNull);
        expect(service.state.track.pointCount, 2501);
        expect(recorder.drainLimits, hasLength(greaterThan(1)));
        expect(recorder.drainLimits, everyElement(1000));
        final expected = trackOfPoints([
          for (final point in [...missed, ...last]) point.toTrackPoint(),
        ], activityType: ActivityType.run);
        expect(
          service.state.track.stats.distanceMeters,
          expected.stats.distanceMeters,
        );
        expect(service.state.track.lastPoint!.timestamp, last.single.timestamp);
      });

      test('recovery rebuilds a track longer than one page', () async {
        final startedAt = DateTime.utc(2026, 5, 30, 10);
        final points = _walk(2300);
        final recorder = _ControllableRecorder()
          ..recoveredSession = ActiveActivitySession(
            localSessionId: 'long_session',
            activityType: ActivityType.run,
            status: ActiveActivityStatus.paused,
            startedAt: startedAt,
            elapsedDurationSeconds: 2300,
          );
        recorder._drained.addAll(points);
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        expect(await service.recoverActiveSession(), isTrue);

        expect(service.state.status, ActivityRecordingStatus.paused);
        expect(service.state.track.pointCount, 2300);
        expect(recorder.drainLimits, [1000, 1000, 1000]);
        final expected = trackOfPoints([
          for (final point in points) point.toTrackPoint(),
        ], activityType: ActivityType.run);
        expect(
          service.state.track.stats.distanceMeters,
          expected.stats.distanceMeters,
        );
        expect(
          service.state.track.stats.durationSeconds,
          expected.stats.durationSeconds,
        );
        expect(service.state.track.lastPoint!.timestamp, points.last.timestamp);
      });

      test(
        'offsets advance by the stored count when entries are skipped',
        () async {
          final recorder = _ControllableRecorder();
          final service = _buildService(recorder: recorder);
          addTearDown(service.dispose);
          await service.start(activityType: ActivityType.run);
          final sessionId = service.localSessionId!;
          var drains = 0;
          recorder.drainOverride = (offset) async {
            drains++;
            return const [];
          };

          // The recorder stored two entries; one was malformed and skipped.
          recorder._controller.add(
            ActivityRecorderEvent.pointBatchAvailable(
              RecordedActivityPointBatch([
                _point(latitude: 41.1, longitude: -8.6),
              ], sourceCount: 2),
              localSessionId: sessionId,
              pointOffset: 0,
            ),
          );
          recorder._controller.add(
            ActivityRecorderEvent.pointBatchAvailable(
              [_point(latitude: 41.2, longitude: -8.7)],
              localSessionId: sessionId,
              pointOffset: 2,
            ),
          );
          await pumpEventQueue();

          expect(drains, 0);
          expect(service.state.status, ActivityRecordingStatus.recording);
          expect(service.state.track.pointCount, 2);
        },
      );

      test(
        'an overlapping batch is trimmed by stored index past skipped entries',
        () async {
          final recorder = _ControllableRecorder();
          final service = _buildService(recorder: recorder);
          addTearDown(service.dispose);
          await service.start(activityType: ActivityType.run);
          final sessionId = service.localSessionId!;
          final first = _point(latitude: 41.1, longitude: -8.6);
          final second = _point(latitude: 41.2, longitude: -8.7);

          // Stored entries 0 (malformed, skipped) and 1 (first).
          recorder._controller.add(
            ActivityRecorderEvent.pointBatchAvailable(
              RecordedActivityPointBatch(
                [first],
                sourceCount: 2,
                sourceIndices: const [1],
              ),
              localSessionId: sessionId,
              pointOffset: 0,
            ),
          );
          // Redelivered from 0 with one more entry: only entry 2 is new. The
          // skipped entry 0 precedes the cut, so trimming the parsed list by
          // the overlap (2) would drop the new point as well.
          recorder._controller.add(
            ActivityRecorderEvent.pointBatchAvailable(
              RecordedActivityPointBatch(
                [first, second],
                sourceCount: 3,
                sourceIndices: const [1, 2],
              ),
              localSessionId: sessionId,
              pointOffset: 0,
            ),
          );
          await pumpEventQueue();

          expect(service.state.status, ActivityRecordingStatus.recording);
          expect(_latitudes(service.state), [41.1, 41.2]);
        },
      );

      test(
        'a batch only replaces the segment it extends and keeps earlier ones',
        () async {
          final recorder = _ControllableRecorder();
          final service = _buildService(recorder: recorder);
          addTearDown(service.dispose);
          await service.start(activityType: ActivityType.run);
          final sessionId = service.localSessionId!;
          void deliver(List<RecordedActivityPoint> points, int offset) {
            recorder._controller.add(
              ActivityRecorderEvent.pointBatchAvailable(
                points,
                localSessionId: sessionId,
                pointOffset: offset,
              ),
            );
          }

          deliver([_point(latitude: 41.1, longitude: -8.6)], 0);
          await pumpEventQueue();
          final firstTrack = service.state.track;
          final firstChunk = firstTrack.route.single;

          deliver([
            _point(latitude: 41.2, longitude: -8.6),
            _point(latitude: 41.3, longitude: -8.6, segmentIndex: 1),
          ], 1);
          await pumpEventQueue();
          final secondTrack = service.state.track;
          final secondChunk = secondTrack.route.last;

          deliver([
            _point(latitude: 41.4, longitude: -8.6, segmentIndex: 1),
          ], 3);
          await pumpEventQueue();

          final route = service.state.track.route;
          expect(service.state.track.segmentCount, 2);
          expect(route, hasLength(2));
          // The first segment grew once, then stayed put.
          expect(route.first.map((c) => c.latitude), [41.1, 41.2]);
          expect(identical(route.first, firstChunk), isFalse);
          expect(identical(route.first, secondTrack.route.first), isTrue);
          expect(route.last.map((c) => c.latitude), [41.3, 41.4]);
          expect(identical(route.last, secondChunk), isFalse);
          // Earlier snapshots keep exactly the points they had.
          expect(firstChunk, hasLength(1));
          expect(secondChunk, hasLength(1));
          expect(firstTrack.pointCount, 1);
          expect(secondTrack.pointCount, 3);
          expect(service.state.track.pointCount, 4);
        },
      );

      test('an overlapping plain list is trimmed by position', () async {
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);
        await service.start(activityType: ActivityType.run);
        final sessionId = service.localSessionId!;
        final first = _point(latitude: 41.1, longitude: -8.6);
        final second = _point(latitude: 41.2, longitude: -8.7);

        recorder._controller.add(
          ActivityRecorderEvent.pointBatchAvailable(
            [first],
            localSessionId: sessionId,
            pointOffset: 0,
          ),
        );
        recorder._controller.add(
          ActivityRecorderEvent.pointBatchAvailable(
            [first, second],
            localSessionId: sessionId,
            pointOffset: 0,
          ),
        );
        await pumpEventQueue();

        expect(_latitudes(service.state), [41.1, 41.2]);
      });
    });

    test('stop finalizes durable points and completes', () async {
      final recorder = _ControllableRecorder();
      var now = DateTime.utc(2026, 5, 30, 10);
      final service = _buildService(recorder: recorder, now: () => now);
      addTearDown(service.dispose);
      final states = <ActivityRecordingState>[];
      final subscription = service.stateStream.listen(states.add);
      addTearDown(subscription.cancel);

      await service.start(activityType: ActivityType.walk);
      recorder.emitPoints([_point(latitude: 41.1, longitude: -8.6)]);
      await pumpEventQueue();
      now = DateTime.utc(2026, 5, 30, 11);
      await service.stop();
      await pumpEventQueue();

      expect(
        states.map((state) => state.status),
        containsAllInOrder([
          ActivityRecordingStatus.recording,
          ActivityRecordingStatus.stopping,
          ActivityRecordingStatus.completed,
        ]),
      );
      expect(service.state.status, ActivityRecordingStatus.completed);
      expect(service.state.endedAt, DateTime.utc(2026, 5, 30, 11));
      expect(recorder.stopCount, 1);
    });

    test('stop completes with the pauses the recorder stored', () async {
      final pause = (
        start: DateTime.utc(2026, 5, 30, 10, 10),
        end: DateTime.utc(2026, 5, 30, 10, 12),
      );
      final recorder = _ControllableRecorder()
        ..stoppedSession = ActiveActivitySession(
          localSessionId: 'session_1',
          activityType: ActivityType.walk,
          status: ActiveActivityStatus.completed,
          startedAt: DateTime.utc(2026, 5, 30, 10),
          pauses: [pause],
        );
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.walk);
      recorder.emitPoints([_point(latitude: 41.1, longitude: -8.6)]);
      await pumpEventQueue();
      await service.stop();

      expect(service.state.status, ActivityRecordingStatus.completed);
      expect(service.state.pauses, [pause]);

      // The next recording has none of them.
      await service.start(activityType: ActivityType.walk);
      expect(service.state.pauses, isNull);
    });

    test('empty stop fails safely without completing', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);
      await service.stop();

      expect(service.state.status, ActivityRecordingStatus.failed);
      expect(service.state.lastError, ActivityRecordingError.emptyRecording);
      expect(recorder.stopCount, 1);
      expect(recorder.discardCount, 1);
    });

    test('stop drains points persisted while stopping', () async {
      final recorder = _ControllableRecorder(
        pointsPersistedOnStop: [_point(latitude: 41.1, longitude: -8.6)],
      );
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.walk);
      await service.stop();

      expect(service.state.status, ActivityRecordingStatus.completed);
      expect(service.state.track.pointCount, 1);
      expect(_onlyPoint(service.state).latitude, 41.1);
      expect(recorder.stopCount, 1);
    });

    test('duplicate start keeps current recording', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);
      final startedAt = service.state.startedAt;
      await service.start(activityType: ActivityType.ride);

      expect(service.state.status, ActivityRecordingStatus.recording);
      expect(service.state.activityType, ActivityType.run);
      expect(service.state.startedAt, startedAt);
      expect(recorder.startCount, 1);
    });

    test(
      'invalid pause moves to failed state without raw error details',
      () async {
        final service = _buildService(recorder: _ControllableRecorder());
        addTearDown(service.dispose);

        await service.pause();

        expect(service.state.status, ActivityRecordingStatus.failed);
        expect(
          service.state.lastError,
          ActivityRecordingError.invalidTransition,
        );
      },
    );

    test('invalid resume from idle moves to failed state', () async {
      final service = _buildService(recorder: _ControllableRecorder());
      addTearDown(service.dispose);

      await service.resume();

      expect(service.state.status, ActivityRecordingStatus.failed);
      expect(service.state.lastError, ActivityRecordingError.invalidTransition);
    });

    test('pausing twice is idempotent', () async {
      final service = _buildService(recorder: _ControllableRecorder());
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);
      await service.pause();
      await service.pause();

      expect(service.state.status, ActivityRecordingStatus.paused);
      expect(service.state.lastError, isNull);
    });

    test('resuming while already recording is a no-op', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);
      await service.resume();

      expect(service.state.status, ActivityRecordingStatus.recording);
      expect(service.state.lastError, isNull);
      expect(recorder.resumeCount, 0);
    });

    test('stopping while idle leaves the state untouched', () async {
      final service = _buildService(recorder: _ControllableRecorder());
      addTearDown(service.dispose);

      await service.stop();

      expect(service.state.status, ActivityRecordingStatus.idle);
      expect(service.state.lastError, isNull);
    });

    test('operations after dispose throw a guarded state error', () async {
      final service = _buildService(recorder: _ControllableRecorder());
      service.dispose();

      expect(
        () => service.start(activityType: ActivityType.run),
        throwsStateError,
      );
    });

    test('discard is idempotent and clears state', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.hike);
      await service.discard();
      await service.discard();

      expect(service.state.status, ActivityRecordingStatus.idle);
      expect(service.state.activityType, isNull);
      expect(service.state.track.pointCount, 0);
      expect(recorder.discardCount, greaterThanOrEqualTo(1));
    });

    test(
      'recorder errors fail recording without erasing durable data',
      () async {
        final recorder = _ControllableRecorder();
        final diagnostics = _FakeDiagnosticsRecorder();
        final service = _buildService(
          recorder: recorder,
          diagnostics: diagnostics,
        );
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        recorder.emitError(StateError('recorder failed'));
        await pumpEventQueue();

        expect(service.state.status, ActivityRecordingStatus.failed);
        expect(
          service.state.lastError,
          ActivityRecordingError.locationStreamFailed,
        );
        expect(recorder.discardCount, 0);
        expect(
          diagnostics.errorSources,
          contains(DiagnosticsSources.activityRecorder),
        );
      },
    );

    test('recorder failure events map to typed error keys', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.run);
      recorder.emitFailure(ActivityRecorderFailureReason.permissionLost);
      await pumpEventQueue();

      expect(service.state.status, ActivityRecordingStatus.failed);
      expect(
        service.state.lastError,
        ActivityRecordingError.locationPermissionDenied,
      );
    });

    test(
      'point milestone records counts without per-point gap details',
      () async {
        final recorder = _ControllableRecorder();
        final diagnostics = _FakeDiagnosticsRecorder();
        final service = _buildService(
          recorder: recorder,
          diagnostics: diagnostics,
        );
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        recorder.emitPoints([
          for (var i = 0; i < 26; i += 1)
            _point(latitude: 41 + i * 0.01, longitude: -8),
        ]);
        await pumpEventQueue();

        final details = diagnostics.detailsFor(
          DiagnosticsEvents.activityPointMilestone,
        );
        expect(details?['pointCount'], 26);
        expect(details?.containsKey('secondsSinceLastPoint'), isFalse);
      },
    );

    test('a start after a lost recording begins from scratch', () async {
      final time = DateTime.utc(2026, 5, 30, 10);
      final heartRate =
          StreamController<({DateTime timestamp, int bpm})>.broadcast();
      addTearDown(heartRate.close);
      final recorder = _ControllableRecorder();
      final service = _buildService(
        recorder: recorder,
        heartRateReadings: heartRate.stream,
      );
      addTearDown(service.dispose);
      await service.start(activityType: ActivityType.run);
      heartRate.add((timestamp: time, bpm: 142));
      await pumpEventQueue();
      recorder.emitPoints(_walk(3));
      await pumpEventQueue();
      expect(service.state.track.pointCount, 3);
      recorder.emitFailure(ActivityRecorderFailureReason.locationStreamFailed);
      await pumpEventQueue();
      // The recorder holds nothing to recover.
      recorder._drained.clear();

      await service.start(activityType: ActivityType.walk);
      recorder.emitPoints([
        _point(latitude: 41.1, longitude: -8.6, timestamp: time),
      ]);
      await pumpEventQueue();

      expect(service.state.status, ActivityRecordingStatus.recording);
      expect(_onlyPoint(service.state).latitude, 41.1);
      expect(_onlyPoint(service.state).heartRateBpm, isNull);
    });

    test('starts without a sensor that cannot be handed over', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(
        recorder: recorder,
        prepareHeartRateSource: () async => throw StateError('disconnected'),
        preparePowerSource: () async => 'power-1',
      );
      addTearDown(service.dispose);

      await service.start(activityType: ActivityType.ride);

      expect(service.state.status, ActivityRecordingStatus.recording);
      expect(recorder.lastStartRequest?.heartRateDeviceId, isNull);
      expect(recorder.lastStartRequest?.powerDeviceId, 'power-1');
    });

    group('point milestones', () {
      Iterable<Object?> milestones(_FakeDiagnosticsRecorder diagnostics) => [
        for (final (index, event) in diagnostics.events.indexed)
          if (event == DiagnosticsEvents.activityPointMilestone)
            diagnostics.breadcrumbDetails[index]['pointCount'],
      ];

      test('are counted anew for each recording', () async {
        final recorder = _ControllableRecorder();
        final diagnostics = _FakeDiagnosticsRecorder();
        final service = _buildService(
          recorder: recorder,
          diagnostics: diagnostics,
        );
        addTearDown(service.dispose);

        for (var recording = 0; recording < 2; recording++) {
          await service.start(activityType: ActivityType.run);
          recorder.emitPoints(_walk(26));
          await pumpEventQueue();
          await service.discard();
        }

        expect(milestones(diagnostics), [26, 26]);
      });

      test('go on from the points of a recovered recording', () async {
        final recorder = _ControllableRecorder()
          ..recoveredSession = ActiveActivitySession(
            localSessionId: 'existing_session',
            activityType: ActivityType.run,
            status: ActiveActivityStatus.recording,
            startedAt: DateTime.utc(2026, 5, 30, 10),
          );
        recorder._drained.addAll(_walk(30));
        final diagnostics = _FakeDiagnosticsRecorder();
        final service = _buildService(
          recorder: recorder,
          diagnostics: diagnostics,
        );
        addTearDown(service.dispose);
        await service.recoverActiveSession();

        recorder.emitPoints(_walk(24, startIndex: 30));
        await pumpEventQueue();
        expect(milestones(diagnostics), isEmpty);
        recorder.emitPoints(_walk(1, startIndex: 54));
        await pumpEventQueue();

        expect(milestones(diagnostics), [55]);
      });
    });

    test('fails when points the recorder announced are missing', () async {
      final recorder = _ControllableRecorder();
      final service = _buildService(recorder: recorder);
      addTearDown(service.dispose);
      await service.start(activityType: ActivityType.run);

      recorder._controller.add(
        ActivityRecorderEvent.pointBatchAvailable(
          _walk(1, startIndex: 5),
          localSessionId: recorder.lastStartRequest!.localSessionId,
          pointOffset: 5,
        ),
      );
      await pumpEventQueue();

      expect(service.state.status, ActivityRecordingStatus.failed);
      expect(service.state.lastError, ActivityRecordingError.localSaveFailed);
    });

    for (final (name, letGo) in [
      ('discard', (ActivityRecordingService service) => service.discard()),
      (
        'acknowledging a saved recording',
        (ActivityRecordingService service) => service.acknowledgeFinalized(),
      ),
    ]) {
      test('$name forgets the session', () async {
        final service = _buildService(recorder: _ControllableRecorder());
        addTearDown(service.dispose);
        await service.start(
          activityType: ActivityType.run,
          localSessionId: 'session',
          connectionOrigin: 'https://example.com',
          connectionProfileId: 'profile',
        );
        expect(service.localSessionId, 'session');

        await letGo(service);

        expect(service.localSessionId, isNull);
        expect(service.connectionOrigin, isNull);
        expect(service.connectionProfileId, isNull);
      });
    }

    group('heart rate stamping', () {
      final pointTime = DateTime.utc(2026, 5, 30, 10, 0, 30);

      test('stamps the nearest live reading onto recorded points', () async {
        final recorder = _ControllableRecorder();
        final heartRate =
            StreamController<({DateTime timestamp, int bpm})>.broadcast();
        addTearDown(heartRate.close);
        final service = _buildService(
          recorder: recorder,
          heartRateReadings: heartRate.stream,
        );
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        heartRate.add((timestamp: pointTime, bpm: 142));
        await pumpEventQueue();
        recorder.emitPoints([
          _point(latitude: 41.1, longitude: -8.6, timestamp: pointTime),
        ]);
        await pumpEventQueue();

        expect(_onlyPoint(service.state).heartRateBpm, 142);
      });

      test('exposes the live bpm immediately, before any point', () async {
        final recorder = _ControllableRecorder();
        final heartRate =
            StreamController<({DateTime timestamp, int bpm})>.broadcast();
        addTearDown(heartRate.close);
        final service = _buildService(
          recorder: recorder,
          heartRateReadings: heartRate.stream,
        );
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        expect(service.state.currentHeartRateBpm, isNull);

        heartRate.add((timestamp: pointTime, bpm: 142));
        await pumpEventQueue();

        // No GPS point recorded yet, but the live bpm is already surfaced.
        expect(service.state.track.pointCount, 0);
        expect(service.state.currentHeartRateBpm, 142);

        heartRate.add((timestamp: pointTime, bpm: 150));
        await pumpEventQueue();
        expect(service.state.currentHeartRateBpm, 150);
      });

      test('clears the live bpm once readings stop, not while a steady one '
          'repeats', () {
        fakeAsync((async) {
          var now = DateTime.utc(2026, 5, 30, 10);
          final heartRate =
              StreamController<({DateTime timestamp, int bpm})>.broadcast();
          final service = _buildService(
            recorder: _ControllableRecorder(),
            now: () => now,
            heartRateReadings: heartRate.stream,
          );
          void elapse(int seconds, {required bool sensorConnected}) {
            for (var i = 0; i < seconds; i++) {
              now = now.add(const Duration(seconds: 1));
              async.elapse(const Duration(seconds: 1));
              if (sensorConnected) {
                heartRate.add((timestamp: now, bpm: 142));
                async.flushMicrotasks();
              }
            }
          }

          unawaited(service.start(activityType: ActivityType.run));
          async.flushMicrotasks();

          elapse(30, sensorConnected: true);
          expect(service.state.currentHeartRateBpm, 142);

          elapse(9, sensorConnected: false);
          expect(service.state.currentHeartRateBpm, 142);
          elapse(1, sensorConnected: false);
          expect(service.state.currentHeartRateBpm, isNull);

          elapse(1, sensorConnected: true);
          expect(service.state.currentHeartRateBpm, 142);

          service.dispose();
          unawaited(heartRate.close());
          async.flushMicrotasks();
        });
      });

      test('shows the readings the recorder takes itself while no point '
          'arrives, until they stop or the recording pauses', () {
        fakeAsync((async) {
          var now = DateTime.utc(2026, 5, 30, 10);
          final recorder = _ControllableRecorder();
          final service = _buildService(recorder: recorder, now: () => now);
          void elapse(int seconds, {required bool sensorConnected}) {
            for (var i = 0; i < seconds; i++) {
              now = now.add(const Duration(seconds: 1));
              async.elapse(const Duration(seconds: 1));
              if (!sensorConnected) {
                continue;
              }
              for (final (kind, value) in [
                (RecordedSensorKind.heartRate, 142),
                (RecordedSensorKind.power, 240),
                (RecordedSensorKind.cadence, 88),
              ]) {
                recorder._controller.add(
                  ActivityRecorderEvent.sensorReading(
                    RecordedSensorSample(
                      kind: kind,
                      timestamp: now,
                      value: value,
                    ),
                    localSessionId: service.localSessionId!,
                  ),
                );
              }
              async.flushMicrotasks();
            }
          }

          List<int?> shown() => [
            service.state.currentHeartRateBpm,
            service.state.currentPowerWatts,
            service.state.currentCadenceRpm,
          ];

          unawaited(service.start(activityType: ActivityType.ride));
          async.flushMicrotasks();

          elapse(30, sensorConnected: true);
          expect(service.state.track.pointCount, 0);
          expect(shown(), [142, 240, 88]);

          elapse(9, sensorConnected: false);
          expect(shown(), [142, 240, 88]);
          elapse(1, sensorConnected: false);
          expect(shown(), [null, null, null]);

          elapse(1, sensorConnected: true);
          expect(shown(), [142, 240, 88]);

          unawaited(service.pause());
          async.flushMicrotasks();
          elapse(2, sensorConnected: true);
          expect(service.state.status, ActivityRecordingStatus.paused);
          expect(shown(), [null, null, null]);

          service.dispose();
          async.flushMicrotasks();
        });
      });

      test(
        'leaves heart rate null when no reading is within the window',
        () async {
          final recorder = _ControllableRecorder();
          final heartRate =
              StreamController<({DateTime timestamp, int bpm})>.broadcast();
          addTearDown(heartRate.close);
          final service = _buildService(
            recorder: recorder,
            heartRateReadings: heartRate.stream,
          );
          addTearDown(service.dispose);

          await service.start(activityType: ActivityType.run);
          // 30s before the point is outside the 10s freshness window.
          heartRate.add((
            timestamp: pointTime.subtract(const Duration(seconds: 30)),
            bpm: 142,
          ));
          await pumpEventQueue();
          recorder.emitPoints([
            _point(latitude: 41.1, longitude: -8.6, timestamp: pointTime),
          ]);
          await pumpEventQueue();

          expect(_onlyPoint(service.state).heartRateBpm, isNull);
        },
      );

      test('keeps heart rate through the finalized stopped state', () async {
        final recorder = _ControllableRecorder();
        final heartRate =
            StreamController<({DateTime timestamp, int bpm})>.broadcast();
        addTearDown(heartRate.close);
        final service = _buildService(
          recorder: recorder,
          heartRateReadings: heartRate.stream,
        );
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        heartRate.add((timestamp: pointTime, bpm: 150));
        await pumpEventQueue();
        recorder.emitPoints([
          _point(latitude: 41.1, longitude: -8.6, timestamp: pointTime),
        ]);
        await pumpEventQueue();

        await service.stop();
        await pumpEventQueue();

        expect(service.state.status, ActivityRecordingStatus.completed);
        expect(_onlyPoint(service.state).heartRateBpm, 150);
      });

      test('leaves heart rate null without a heart-rate source', () async {
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        recorder.emitPoints([
          _point(latitude: 41.1, longitude: -8.6, timestamp: pointTime),
        ]);
        await pumpEventQueue();

        expect(_onlyPoint(service.state).heartRateBpm, isNull);
      });

      test(
        'passes the prepared heart-rate device id to the recorder',
        () async {
          final recorder = _ControllableRecorder();
          final service = _buildService(
            recorder: recorder,
            prepareHeartRateSource: () async => 'AA:BB:CC',
          );
          addTearDown(service.dispose);

          await service.start(activityType: ActivityType.run);

          expect(recorder.lastStartRequest?.heartRateDeviceId, 'AA:BB:CC');
        },
      );

      test(
        'passes the prepared power and cadence device ids to the recorder',
        () async {
          final recorder = _ControllableRecorder();
          final service = _buildService(
            recorder: recorder,
            preparePowerSource: () async => 'PW:11:22',
            prepareCadenceSource: () async => 'CA:33:44',
          );
          addTearDown(service.dispose);

          await service.start(activityType: ActivityType.run);

          expect(recorder.lastStartRequest?.powerDeviceId, 'PW:11:22');
          expect(recorder.lastStartRequest?.cadenceDeviceId, 'CA:33:44');
        },
      );
    });

    group('durable sensor recovery', () {
      final pointTime = DateTime.utc(2026, 5, 30, 10, 0, 30);

      test(
        'start reports a durable-write failure as a storage error',
        () async {
          final recorder = _ControllableRecorder()
            ..startErrors.add(
              PlatformException(
                code:
                    NativeActivityRecorderChannelContract.errorStoreWriteFailed,
              ),
            );
          final service = _buildService(recorder: recorder);
          addTearDown(service.dispose);
          await service.start(activityType: ActivityType.run);
          expect(service.state.status, ActivityRecordingStatus.failed);
          expect(
            service.state.lastError,
            ActivityRecordingError.localSaveFailed,
          );
        },
      );

      test(
        'resume cannot overtake a pause waiting for sensor persistence',
        () async {
          final storedSamples = <RecordedSensorSample>[];
          final pending = Completer<void>();
          final sensorRecorder = _StoredSensorRecorder(storedSamples)
            ..pendingWrite = pending.future;
          final recorder = _ControllableRecorder();
          final readings = StreamController<({DateTime timestamp, int bpm})>();
          addTearDown(readings.close);
          final service = _buildService(
            recorder: recorder,
            sensorRecorder: sensorRecorder,
            heartRateReadings: readings.stream,
          );
          addTearDown(service.dispose);
          await service.start(activityType: ActivityType.run);
          readings.add((timestamp: pointTime, bpm: 142));
          await pumpEventQueue();
          final pausing = service.pause();
          await pumpEventQueue();
          final resuming = service.resume();
          await pumpEventQueue();
          expect(recorder.pauseCount, 0);
          expect(recorder.resumeCount, 0);
          pending.complete();
          await Future.wait([pausing, resuming]);
          expect(recorder.pauseCount, 1);
          expect(recorder.resumeCount, 1);
          expect(service.state.status, ActivityRecordingStatus.recording);
          expect(storedSamples.map((sample) => sample.value), [142]);
        },
      );

      test('a fresh service restores all captured sensor kinds', () async {
        final storedSamples = <RecordedSensorSample>[];
        final readings = StreamController<RecordedSensorSample>();
        addTearDown(readings.close);
        final firstRecorder = _ControllableRecorder();
        final first = ActivityRecordingService(
          recorder: firstRecorder,
          locationService: _location(LocationAccess.always),
          sensorRecorder: _StoredSensorRecorder(storedSamples),
          sensorReadings: readings.stream,
          now: () => pointTime,
        );
        await first.start(activityType: ActivityType.ride);
        final sessionId = first.localSessionId!;
        for (final entry in {
          RecordedSensorKind.heartRate: 142,
          RecordedSensorKind.power: 230,
          RecordedSensorKind.cadence: 88,
        }.entries) {
          readings.add(
            RecordedSensorSample(
              kind: entry.key,
              timestamp: pointTime,
              value: entry.value,
            ),
          );
        }
        await pumpEventQueue();
        firstRecorder.emitPoints([
          _point(latitude: 41.1, longitude: -8.6, timestamp: pointTime),
        ]);
        await pumpEventQueue();
        expect(storedSamples, hasLength(3));
        first.dispose();

        final restoredRecorder = _ControllableRecorder()
          ..recoveredSession = ActiveActivitySession(
            localSessionId: sessionId,
            activityType: ActivityType.ride,
            status: ActiveActivityStatus.recording,
            startedAt: pointTime,
          )
          .._drained.addAll(firstRecorder._drained);
        final restored = _buildService(
          recorder: restoredRecorder,
          sensorRecorder: _StoredSensorRecorder(storedSamples),
          now: () => pointTime,
        );
        addTearDown(restored.dispose);
        expect(await restored.recoverActiveSession(), isTrue);
        expect(_onlyPoint(restored.state).heartRateBpm, 142);
        expect(_onlyPoint(restored.state).powerWatts, 230);
        expect(_onlyPoint(restored.state).cadenceRpm, 88);
        await restored.stop();
        expect(restored.state.status, ActivityRecordingStatus.completed);
        expect(_onlyPoint(restored.state).heartRateBpm, 142);
        expect(_onlyPoint(restored.state).powerWatts, 230);
        expect(_onlyPoint(restored.state).cadenceRpm, 88);
        expect(restored.localSessionId, sessionId);
      });

      for (final command in ['pause', 'stop', 'discard']) {
        test('$command waits for accepted sensor writes', () async {
          final storedSamples = <RecordedSensorSample>[];
          final pending = Completer<void>();
          final sensorRecorder = _StoredSensorRecorder(storedSamples)
            ..pendingWrite = pending.future;
          final recorder = _ControllableRecorder();
          final readings = StreamController<({DateTime timestamp, int bpm})>();
          addTearDown(readings.close);
          final service = _buildService(
            recorder: recorder,
            sensorRecorder: sensorRecorder,
            heartRateReadings: readings.stream,
          );
          addTearDown(service.dispose);
          await service.start(activityType: ActivityType.run);
          recorder.emitPoints([
            _point(latitude: 41.1, longitude: -8.6, timestamp: pointTime),
          ]);
          readings.add((timestamp: pointTime, bpm: 142));
          await pumpEventQueue();
          final transition = switch (command) {
            'pause' => service.pause(),
            'stop' => service.stop(),
            _ => service.discard(),
          };
          await pumpEventQueue();
          expect(
            recorder.pauseCount + recorder.stopCount + recorder.discardCount,
            0,
          );
          readings.add((timestamp: pointTime, bpm: 160));
          await pumpEventQueue();
          pending.complete();
          await transition;
          expect(storedSamples.map((sample) => sample.value), [142]);
          expect(
            recorder.pauseCount + recorder.stopCount + recorder.discardCount,
            1,
          );
        });
      }

      test(
        'sensor write failure is visible and prevents false completion',
        () async {
          final recorder = _ControllableRecorder();
          final pending = Completer<void>();
          final sensorRecorder = _StoredSensorRecorder([])
            ..pendingWrite = pending.future
            ..writeError = StateError('write failed');
          final readings = StreamController<({DateTime timestamp, int bpm})>();
          addTearDown(readings.close);
          final service = _buildService(
            recorder: recorder,
            sensorRecorder: sensorRecorder,
            heartRateReadings: readings.stream,
          );
          addTearDown(service.dispose);
          await service.start(activityType: ActivityType.run);
          readings.add((timestamp: pointTime, bpm: 142));
          await pumpEventQueue();
          final stopping = service.stop();
          await pumpEventQueue();
          pending.complete();
          await stopping;
          expect(service.state.status, ActivityRecordingStatus.failed);
          expect(
            service.state.lastError,
            ActivityRecordingError.localSaveFailed,
          );
          expect(service.state.currentHeartRateBpm, isNull);
          expect(recorder.stopCount, 0);
          expect(recorder.discardCount, 0);
        },
      );

      test('sensor read failure preserves the session for retry', () async {
        final recorder = _ControllableRecorder()
          ..recoveredSession = ActiveActivitySession(
            localSessionId: 'sensor_recovery',
            activityType: ActivityType.ride,
            status: ActiveActivityStatus.paused,
            startedAt: pointTime,
          )
          .._drained.add(
            _point(latitude: 41.1, longitude: -8.6, timestamp: pointTime),
          );
        final sensorRecorder = _StoredSensorRecorder([])
          ..readError = StateError('read failed');
        final service = _buildService(
          recorder: recorder,
          sensorRecorder: sensorRecorder,
        );
        addTearDown(service.dispose);
        expect(await service.recoverActiveSession(), isTrue);
        expect(service.state.status, ActivityRecordingStatus.failed);
        expect(service.state.lastError, ActivityRecordingError.localSaveFailed);
        expect(recorder.discardCount, 0);
        sensorRecorder.readError = null;
        expect(await service.recoverActiveSession(), isTrue);
        expect(service.state.status, ActivityRecordingStatus.paused);
        expect(service.state.track.pointCount, 1);
      });
    });

    group('power and cadence stamping', () {
      final pointTime = DateTime.utc(2026, 5, 30, 10, 0, 30);

      test('stamps the nearest live power and cadence onto points', () async {
        final recorder = _ControllableRecorder();
        final power =
            StreamController<({DateTime timestamp, int watts})>.broadcast();
        final cadence =
            StreamController<({DateTime timestamp, int rpm})>.broadcast();
        addTearDown(power.close);
        addTearDown(cadence.close);
        final service = _buildService(
          recorder: recorder,
          powerReadings: power.stream,
          cadenceReadings: cadence.stream,
        );
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        power.add((timestamp: pointTime, watts: 240));
        cadence.add((timestamp: pointTime, rpm: 88));
        await pumpEventQueue();
        recorder.emitPoints([
          _point(latitude: 41.1, longitude: -8.6, timestamp: pointTime),
        ]);
        await pumpEventQueue();

        expect(_onlyPoint(service.state).powerWatts, 240);
        expect(_onlyPoint(service.state).cadenceRpm, 88);
      });

      test('exposes live power and cadence before any point', () async {
        final recorder = _ControllableRecorder();
        final power =
            StreamController<({DateTime timestamp, int watts})>.broadcast();
        final cadence =
            StreamController<({DateTime timestamp, int rpm})>.broadcast();
        addTearDown(power.close);
        addTearDown(cadence.close);
        final service = _buildService(
          recorder: recorder,
          powerReadings: power.stream,
          cadenceReadings: cadence.stream,
        );
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        expect(service.state.currentPowerWatts, isNull);
        expect(service.state.currentCadenceRpm, isNull);

        power.add((timestamp: pointTime, watts: 240));
        cadence.add((timestamp: pointTime, rpm: 88));
        await pumpEventQueue();

        expect(service.state.track.pointCount, 0);
        expect(service.state.currentPowerWatts, 240);
        expect(service.state.currentCadenceRpm, 88);
      });

      test('leaves power and cadence null outside the window', () async {
        final recorder = _ControllableRecorder();
        final power =
            StreamController<({DateTime timestamp, int watts})>.broadcast();
        final cadence =
            StreamController<({DateTime timestamp, int rpm})>.broadcast();
        addTearDown(power.close);
        addTearDown(cadence.close);
        final service = _buildService(
          recorder: recorder,
          powerReadings: power.stream,
          cadenceReadings: cadence.stream,
        );
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        // 30s before the point is outside the 10s freshness window.
        power.add((
          timestamp: pointTime.subtract(const Duration(seconds: 30)),
          watts: 240,
        ));
        cadence.add((
          timestamp: pointTime.subtract(const Duration(seconds: 30)),
          rpm: 88,
        ));
        await pumpEventQueue();
        recorder.emitPoints([
          _point(latitude: 41.1, longitude: -8.6, timestamp: pointTime),
        ]);
        await pumpEventQueue();

        expect(_onlyPoint(service.state).powerWatts, isNull);
        expect(_onlyPoint(service.state).cadenceRpm, isNull);
      });

      test('leaves power and cadence null without a source', () async {
        final recorder = _ControllableRecorder();
        final service = _buildService(recorder: recorder);
        addTearDown(service.dispose);

        await service.start(activityType: ActivityType.run);
        recorder.emitPoints([
          _point(latitude: 41.1, longitude: -8.6, timestamp: pointTime),
        ]);
        await pumpEventQueue();

        expect(_onlyPoint(service.state).powerWatts, isNull);
        expect(_onlyPoint(service.state).cadenceRpm, isNull);
      });
    });
  });
}

ActivityRecordingService _buildService({
  required ActivityLocationRecorder recorder,
  LocationService? locationService,
  DiagnosticsRecorder? diagnostics,
  DateTime Function()? now,
  Stream<({DateTime timestamp, int bpm})>? heartRateReadings,
  Stream<({DateTime timestamp, int watts})>? powerReadings,
  Stream<({DateTime timestamp, int rpm})>? cadenceReadings,
  ActivitySensorRecorder? sensorRecorder,
  Duration sensorFreshness = const Duration(seconds: 10),
  Future<String?> Function()? prepareHeartRateSource,
  Future<String?> Function()? preparePowerSource,
  Future<String?> Function()? prepareCadenceSource,
}) {
  // Adapt the per-kind test streams/preparers to the unified sensor pipeline so
  // the individual test bodies keep expressing intent in typed terms.
  final sensorStreams = <Stream<RecordedSensorSample>>[
    if (heartRateReadings != null)
      heartRateReadings.map(
        (reading) => RecordedSensorSample(
          kind: RecordedSensorKind.heartRate,
          timestamp: reading.timestamp,
          value: reading.bpm,
        ),
      ),
    if (powerReadings != null)
      powerReadings.map(
        (reading) => RecordedSensorSample(
          kind: RecordedSensorKind.power,
          timestamp: reading.timestamp,
          value: reading.watts,
        ),
      ),
    if (cadenceReadings != null)
      cadenceReadings.map(
        (reading) => RecordedSensorSample(
          kind: RecordedSensorKind.cadence,
          timestamp: reading.timestamp,
          value: reading.rpm,
        ),
      ),
  ];
  return ActivityRecordingService(
    recorder: recorder,
    locationService:
        locationService ??
        LocationService(platformAdapter: RecordingLocationPlatformAdapter()),
    diagnostics: diagnostics,
    now: now,
    sensorRecorder: sensorRecorder,
    sensorReadings: sensorStreams.isEmpty
        ? null
        : StreamGroup.merge(sensorStreams),
    prepareSensorSources: <RecordedSensorKind, Future<String?> Function()>{
      RecordedSensorKind.heartRate: ?prepareHeartRateSource,
      RecordedSensorKind.power: ?preparePowerSource,
      RecordedSensorKind.cadence: ?prepareCadenceSource,
    },
    sensorFreshness: sensorFreshness,
  );
}

LocationService _location(LocationAccess permission) {
  return LocationService(
    platformAdapter: RecordingLocationPlatformAdapter(permission: permission),
  );
}

RecordedActivityPoint _point({
  required double latitude,
  required double longitude,
  int segmentIndex = 0,
  DateTime? timestamp,
}) {
  return RecordedActivityPoint(
    timestamp: timestamp ?? DateTime.utc(2026, 5, 30, 10),
    latitude: latitude,
    longitude: longitude,
    segmentIndex: segmentIndex,
  );
}

/// [count] fixes of a steady 2.5 m/s run, one per second, numbered from
/// [startIndex].
List<RecordedActivityPoint> _walk(int count, {int startIndex = 0}) => [
  for (var i = startIndex; i < startIndex + count; i++)
    _point(
      latitude: 41,
      longitude: -8.6 + i * 0.00003,
      timestamp: DateTime.utc(2026, 5, 30, 10).add(Duration(seconds: i)),
    ),
];

/// The latitudes of [state]'s route, in order (tracks under one route chunk).
List<double> _latitudes(ActivityRecordingState state) => [
  for (final chunk in state.track.route)
    for (final coordinate in chunk) coordinate.latitude,
];

/// The only point of [state]'s track.
ActivityTrackPoint _onlyPoint(ActivityRecordingState state) {
  expect(state.track.pointCount, 1);
  return state.track.lastPoint!;
}

/// A controllable [ActivityLocationRecorder] fake for service-level tests.
///
/// Lets tests drive recorder events (point batches, failures, stream errors)
/// and durable drains independently of any platform location stream.
AudioAnnouncementConfig _announcements() => AudioAnnouncementConfig.build(
  l10n: AppLocalizationsEn(),
  settings: AudioAnnouncementSettings.defaults(),
  interval: const SplitSettings().intervalFor(
    ActivityType.run,
    measurementSystem: MeasurementSystem.metric,
  ),
  activityType: ActivityType.run,
  measurementSystem: MeasurementSystem.metric,
  languageTag: 'en',
);

class _ControllableRecorder implements ActivityLocationRecorder {
  _ControllableRecorder({this._pointsPersistedOnStop = const []});

  final StreamController<ActivityRecorderEvent> _controller =
      StreamController<ActivityRecorderEvent>.broadcast();
  final List<RecordedActivityPoint> _drained = [];
  final List<RecordedActivityPoint> _pointsPersistedOnStop;
  ActivityRecorderStartRequest? lastStartRequest;
  ActiveActivitySession? recoveredSession;
  Future<List<RecordedActivityPoint>> Function(int)? drainOverride;

  /// The session `stop` returns.
  ActiveActivitySession? stoppedSession;

  /// When set, `stop` waits for it before persisting the stop.
  Future<void>? stopGate;

  /// The `limit` of every drain call, in order.
  final List<int> drainLimits = [];
  int recoverCount = 0;

  /// Errors thrown by successive `start` calls. An entry of `null` (or an
  /// exhausted queue) lets that call succeed.
  final List<Object?> startErrors = [];
  int startCount = 0;
  int pauseCount = 0;
  int resumeCount = 0;
  int stopCount = 0;
  int discardCount = 0;

  /// The marks `markLap` replies with, as the native recorder holds them.
  final List<RecordingLapMark> lapMarks = [];

  /// Thrown by `markLap` when set.
  Object? markLapError;
  int markLapCount = 0;

  /// The settings `updateAutoPause` was called with, in order.
  final List<MovementAutoPauseConfig> autoPauseUpdates = [];

  @override
  Stream<ActivityRecorderEvent> get events => _controller.stream;

  @override
  Future<void> start(ActivityRecorderStartRequest request) async {
    startCount += 1;
    lastStartRequest = request;
    if (startErrors.isNotEmpty) {
      final error = startErrors.removeAt(0);
      if (error != null) {
        Error.throwWithStackTrace(error, StackTrace.current);
      }
    }
  }

  @override
  Future<void> pause() async {
    pauseCount += 1;
  }

  @override
  Future<void> resume() async {
    resumeCount += 1;
  }

  @override
  Future<ActiveActivitySession?> stop() async {
    stopCount += 1;
    await stopGate;
    _drained.addAll(_pointsPersistedOnStop);
    return stoppedSession;
  }

  @override
  Future<ActiveActivitySession> markLap() async {
    markLapCount += 1;
    if (markLapError case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    final request = lastStartRequest;
    final session =
        recoveredSession ??
        ActiveActivitySession(
          localSessionId: request!.localSessionId,
          activityType: request.activityType,
          status: ActiveActivityStatus.recording,
          startedAt: request.startedAt,
        );
    return session.copyWith(laps: List.of(lapMarks));
  }

  @override
  Future<void> updateAutoPause(MovementAutoPauseConfig config) async {
    autoPauseUpdates.add(config);
  }

  @override
  Future<void> discard() async {
    discardCount += 1;
    _drained.clear();
  }

  @override
  Future<List<RecordedActivityPoint>> drain({
    int sinceOffset = 0,
    required int limit,
  }) async {
    drainLimits.add(limit);
    final override = drainOverride;
    final points = override != null
        ? await override(sinceOffset)
        : _drained.sublist(sinceOffset.clamp(0, _drained.length));
    return points.length > limit ? points.sublist(0, limit) : points;
  }

  @override
  Future<ActiveActivitySession?> recoverActiveSession() async {
    recoverCount += 1;
    return recoveredSession;
  }

  @override
  Future<void> dispose() async {
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }

  void emitPoints(List<RecordedActivityPoint> points) {
    final pointOffset = _drained.length;
    _drained.addAll(points);
    _controller.add(
      ActivityRecorderEvent.pointBatchAvailable(
        points,
        localSessionId:
            lastStartRequest?.localSessionId ??
            recoveredSession!.localSessionId,
        pointOffset: pointOffset,
      ),
    );
  }

  void emitError(Object error) {
    _controller.addError(error);
  }

  void emitFailure(ActivityRecorderFailureReason reason) {
    _controller.add(ActivityRecorderEvent.failed(reason));
  }

  void emitAutoPaused(ActiveActivitySession session) {
    _controller.add(ActivityRecorderEvent.autoPaused(session));
  }

  void emitAutoResumed(ActiveActivitySession session) {
    _controller.add(ActivityRecorderEvent.autoResumed(session));
  }
}

class _StoredSensorRecorder implements ActivitySensorRecorder {
  _StoredSensorRecorder(this.samples);

  final List<RecordedSensorSample> samples;
  Future<void>? pendingWrite;
  Object? writeError;
  Object? readError;

  @override
  Future<void> appendSensorSample({
    required String localSessionId,
    required RecordedSensorSample sample,
  }) async {
    await pendingWrite;
    if (writeError case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    samples.add(sample);
  }

  @override
  Future<List<RecordedSensorSample>> drainSensorSamples({
    required String localSessionId,
  }) async {
    if (readError case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    return List.of(samples);
  }
}

class _FakeDiagnosticsRecorder implements DiagnosticsRecorder {
  final List<String> events = [];
  final List<Map<String, Object?>> breadcrumbDetails = [];
  final List<String> errorSources = [];

  Map<String, Object?>? detailsFor(String event) {
    for (var index = events.length - 1; index >= 0; index -= 1) {
      if (events[index] == event) {
        return breadcrumbDetails[index];
      }
    }
    return null;
  }

  @override
  void recordBreadcrumbSync(
    String event, {
    Map<String, Object?> details = const {},
  }) {
    events.add(event);
    breadcrumbDetails.add(details);
  }

  @override
  void recordErrorSync(
    Object error,
    StackTrace stackTrace, {
    String source = DiagnosticsSources.uncaught,
  }) {
    errorSources.add(source);
  }
}
