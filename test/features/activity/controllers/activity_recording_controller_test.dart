import 'dart:async';
import 'dart:io';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/features/activity/controllers/activity_recording_controller.dart';
import 'package:endurain/features/activity/models/active_activity_session.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/activity_upload_state.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/models/recording_screen_view.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/auto_pause_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/repositories/recording_screen_settings_repository.dart';
import 'package:endurain/features/activity/services/activity_gpx_builder.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/activity_recording_service.dart';
import 'package:endurain/features/activity/services/activity_stats_formatter.dart';
import 'package:endurain/features/activity/services/activity_storage_paths.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';
import 'package:endurain/features/activity/services/recording_live_activity_publisher.dart';
import 'package:endurain/features/activity/services/track_samples.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/active_activity_session_x.dart';
import '../../../helpers/active_activity_store.dart';
import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/fake_recording_live_activity_adapter.dart';
import '../../../helpers/fake_upload_job.dart';
import '../../../helpers/file_active_activity_store.dart';
import '../../../helpers/finished_recording_fakes.dart';
import '../../../helpers/geolocator_activity_location_recorder.dart';
import '../../../helpers/in_memory_active_activity_store.dart';
import '../../../helpers/local_activity_listing.dart';
import '../../../helpers/recording_controller_factory.dart';
import '../../../helpers/recording_location_platform_adapter.dart';
import '../../../helpers/sqlite_local_activity_repository.dart';

class _ThrowingPreferencesBackend implements AppPreferencesBackend {
  @override
  Future<void> delete(String key) => Future.error(StateError('unavailable'));

  @override
  Future<String?> read(String key) => Future.error(StateError('unavailable'));

  @override
  Future<void> write(String key, String value) =>
      Future.error(StateError('unavailable'));

  @override
  Future<void> deleteWhere(bool Function(String key) test) =>
      Future.error(StateError('unavailable'));
}

void main() {
  group('ActivityRecordingController', () {
    group('recording screen view', () {
      Future<ActivityRecordingController> started(
        RecordingScreenSettingsRepository settings,
      ) async {
        final controller = createTestRecordingController(
          recordingService: _recordingService(
            adapter: RecordingLocationPlatformAdapter(),
          ),
          recordingScreenSettings: settings,
        );
        addTearDown(controller.dispose);
        await controller.start(ActivityType.run);
        await pumpEventQueue();
        return controller;
      }

      test('starts on the stats view by default', () async {
        final controller = await started(
          RecordingScreenSettingsRepository(
            preferences: FakePreferencesStore(),
          ),
        );

        expect(controller.showsStats, isTrue);
      });

      test('starts on the view the setting picks', () async {
        final preferences = FakePreferencesStore();
        final settings = RecordingScreenSettingsRepository(
          preferences: preferences,
        );
        await settings.setView(RecordingScreenView.map);

        final controller = await started(settings);

        expect(controller.showsStats, isFalse);
      });

      test('idle shows the map until toggled to the stats', () {
        final controller = createTestRecordingController(
          recordingService: _recordingService(
            adapter: RecordingLocationPlatformAdapter(),
          ),
        );
        addTearDown(controller.dispose);

        expect(controller.showsStats, isFalse);
        controller.toggleScreenView();
        expect(controller.showsStats, isTrue);
      });

      test('toggling applies to this recording only', () async {
        final preferences = FakePreferencesStore();
        final settings = RecordingScreenSettingsRepository(
          preferences: preferences,
        );
        final controller = await started(settings);
        var notifications = 0;
        controller.addListener(() => notifications++);

        controller.toggleScreenView();

        expect(controller.showsStats, isFalse);
        expect(notifications, 1);
        expect(await settings.getView(), RecordingScreenView.stats);
      });
    });

    test('starts recording with selected type', () async {
      final adapter = RecordingLocationPlatformAdapter();
      final service = _recordingService(adapter: adapter);
      final controller = createTestRecordingController(
        recordingService: service,
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.ride);
      await pumpEventQueue();

      expect(controller.selectedActivityType, ActivityType.ride);
      expect(controller.state.status, ActivityRecordingStatus.recording);
      expect(controller.state.activityType, ActivityType.ride);
    });

    test('shows the started recording on its Live Activity', () async {
      final l10n = AppLocalizationsEn();
      final liveActivity = FakeRecordingLiveActivityAdapter();
      final controller = createTestRecordingController(
        recordingService: _recordingService(),
        localActivityIdProvider: () => 'live_session',
        liveActivity: RecordingLiveActivityPublisher(adapter: liveActivity),
      );
      addTearDown(controller.dispose);

      controller.configureLiveActivity(
        RecordingLiveActivityLabels(
          formatter: ActivityStatsFormatter.of(l10n),
          numberLocale: 'en',
          activityTypes: {ActivityType.other: l10n.activityTypeOther},
          distance: l10n.activityStatDistance,
          pace: l10n.activityStatPace,
          speed: l10n.activityStatSpeed,
          paused: l10n.activityPausedIndicator,
          autoPaused: l10n.activityAutoPausedIndicator,
          stale: l10n.activityLiveActivityStale,
        ),
      );
      await controller.start(ActivityType.ride);
      await pumpEventQueue();

      final content = liveActivity.updates.last;
      expect(content.localSessionId, 'live_session');
      expect(content.title, l10n.activityTypeOther);
      expect(content.speedLabel, l10n.activityStatSpeed);
    });

    test(
      'starts recording when auto-pause preferences are unavailable',
      () async {
        final adapter = RecordingLocationPlatformAdapter();
        final store = InMemoryActiveActivityStore();
        final service = _recordingService(adapter: adapter, store: store)
          ..configureAutoPause(
            const MovementAutoPauseConfig(pauseDelay: Duration(seconds: 60)),
          );
        final controller = createTestRecordingController(
          recordingService: service,
          autoPauseSettingsRepository: AutoPauseSettingsRepository(
            preferences: AppPreferencesStore(
              backend: _ThrowingPreferencesBackend(),
            ),
          ),
        );
        addTearDown(controller.dispose);

        await controller.start(ActivityType.run);
        await pumpEventQueue();

        expect(controller.state.status, ActivityRecordingStatus.recording);
        expect(store.session?.autoPauseEnabled, isTrue);
        expect(
          store.session?.autoPauseDelaySeconds,
          AutoPauseSettingsRepository.defaultDelaySeconds,
        );
      },
    );

    test('applies a changed auto-pause setting to the recording', () async {
      final store = InMemoryActiveActivityStore();
      final settings = AutoPauseSettingsRepository(
        preferences: FakePreferencesStore(),
      );
      await settings.setEnabled(false);
      final controller = createTestRecordingController(
        recordingService: _recordingService(
          adapter: RecordingLocationPlatformAdapter(),
          store: store,
        ),
        autoPauseSettingsRepository: settings,
      );
      addTearDown(controller.dispose);

      // Nothing to change without a recording.
      await controller.applyAutoPauseSettings();
      expect(controller.state.status, ActivityRecordingStatus.idle);

      await controller.start(ActivityType.run);
      expect(store.session?.autoPauseEnabled, isFalse);
      await settings.setEnabled(true);
      await settings.setDelaySeconds(30);
      await controller.applyAutoPauseSettings();

      expect(store.session?.autoPauseEnabled, isTrue);
      expect(store.session?.autoPauseDelaySeconds, 30);
      expect(controller.state.status, ActivityRecordingStatus.recording);
    });

    group('active recording recovery', () {
      test('returns false when no active session exists', () async {
        final store = InMemoryActiveActivityStore();
        final controller = _controllerWithActiveStore(store);
        addTearDown(controller.dispose);

        final recovered = await controller.recoverActiveRecording();

        expect(recovered, isFalse);
        expect(controller.state.status, ActivityRecordingStatus.idle);
        expect(controller.selectedActivityType, ActivityType.run);
      });

      test('recovers a paused session and selected activity type', () async {
        final store = InMemoryActiveActivityStore();
        store.session = _activeSession(ActiveActivityStatus.paused);
        await store.appendPoints([
          _recordedPoint(segmentIndex: 0, latitude: 41.1),
          _recordedPoint(segmentIndex: 1, latitude: 41.2),
        ]);
        final controller = _controllerWithActiveStore(store);
        addTearDown(controller.dispose);

        final recovered = await controller.recoverActiveRecording();

        expect(recovered, isTrue);
        expect(controller.state.status, ActivityRecordingStatus.paused);
        expect(controller.state.activityType, ActivityType.ride);
        expect(controller.selectedActivityType, ActivityType.ride);
        expect(controller.state.track.pointCount, 2);
        expect(controller.state.track.segmentCount, 2);
      });

      test('recovers a recording session as paused', () async {
        final store = InMemoryActiveActivityStore();
        store.session = _activeSession(ActiveActivityStatus.recording);
        await store.appendPoints([
          _recordedPoint(segmentIndex: 0, latitude: 41.1),
        ]);
        final controller = _controllerWithActiveStore(store);
        addTearDown(controller.dispose);

        final recovered = await controller.recoverActiveRecording();

        expect(recovered, isTrue);
        expect(controller.state.status, ActivityRecordingStatus.paused);
        expect(controller.state.activityType, ActivityType.ride);
      });

      test(
        'finalizes a completed durable session with its stable id',
        () async {
          final tempDirectory = await Directory.systemTemp.createTemp(
            'endurain_recover_completed_',
          );
          addTearDown(() => tempDirectory.deleteSync(recursive: true));
          final repository = _repositoryFor(tempDirectory);
          final store = InMemoryActiveActivityStore();
          store.session = _activeSession(ActiveActivityStatus.completed)
              .copyWith(endedAt: DateTime.utc(2026, 6, 3, 9, 30));
          await store.appendPoints([
            _recordedPoint(segmentIndex: 0, latitude: 41.1),
            _recordedPoint(segmentIndex: 0, latitude: 41.2),
          ]);
          final controller = _controllerWithActiveStore(
            store,
            repository: repository,
          );
          addTearDown(controller.dispose);

          expect(await controller.recoverActiveRecording(), isTrue);

          final records = await repository.list();
          expect(records, hasLength(1));
          expect(records.single.id, 'session_1');
          expect(controller.state.status, ActivityRecordingStatus.completed);
          expect(controller.state.localActivityId, 'session_1');
          expect(store.session, isNull);
        },
      );

      test(
        'streams every stored point of a long session into its GPX',
        () async {
          final tempDirectory = await Directory.systemTemp.createTemp(
            'endurain_recover_long_',
          );
          addTearDown(() => tempDirectory.deleteSync(recursive: true));
          final repository = _repositoryFor(tempDirectory);
          final store = InMemoryActiveActivityStore();
          store.session = _activeSession(ActiveActivityStatus.completed)
              .copyWith(endedAt: DateTime.utc(2026, 6, 3, 10));
          // More than two recorder pages, at a plausible riding speed.
          await store.appendPoints([
            for (var i = 0; i < 2300; i++)
              RecordedActivityPoint(
                timestamp: DateTime.utc(
                  2026,
                  6,
                  3,
                  9,
                ).add(Duration(seconds: i)),
                latitude: 41 + i * 0.00005,
                longitude: -8,
                segmentIndex: 0,
              ),
          ]);
          final controller = _controllerWithActiveStore(
            store,
            repository: repository,
          );
          addTearDown(controller.dispose);

          expect(await controller.recoverActiveRecording(), isTrue);

          final record = (await repository.get('session_1'))!;
          expect(record.pointCount, 2300);
          final gpx = await repository.readActivityFileContents(record);
          expect('<trkpt '.allMatches(gpx), hasLength(2300));
          expect(gpx, contains('<trkpt lat="41" lon="-8">'));
          expect(gpx, contains('<trkpt lat="41.11495" lon="-8">'));
          expect(gpx.trimRight(), endsWith('</gpx>'));
          expect(controller.state.status, ActivityRecordingStatus.completed);
        },
      );

      test(
        'keeps an already saved record when re-finalizing a recovered session',
        () async {
          final tempDirectory = await Directory.systemTemp.createTemp(
            'endurain_recover_refinalize_',
          );
          addTearDown(() => tempDirectory.deleteSync(recursive: true));
          final repository = _repositoryFor(tempDirectory);
          final uploadedAt = DateTime.utc(2026, 6, 3, 9, 40);
          final activityFileName = await repository.writeActivityFile(
            id: 'session_1',
            format: ActivityFileFormat.gpx,
            contents: '<gpx>saved</gpx>',
          );
          await repository.upsert(
            LocalActivityRecord(
              id: 'session_1',
              activityType: ActivityType.ride,
              startedAt: DateTime.utc(2026, 6, 3, 9),
              endedAt: DateTime.utc(2026, 6, 3, 9, 30),
              elapsedDurationSeconds: 120,
              distanceMeters: 1000,
              pointCount: 2,
              activityFileName: activityFileName,
              uploadStatus: LocalActivityUploadStatus.uploaded,
              createdAt: DateTime.utc(2026, 6, 3, 9, 31),
              updatedAt: uploadedAt,
              uploadedAt: uploadedAt,
              autoRetryEligible: false,
            ),
          );
          // The app died after saving the record but before acknowledging the
          // native session, which is still marked completed.
          final store = InMemoryActiveActivityStore();
          store.session = _activeSession(ActiveActivityStatus.completed)
              .copyWith(endedAt: DateTime.utc(2026, 6, 3, 9, 30));
          await store.appendPoints([
            _recordedPoint(segmentIndex: 0, latitude: 41.1),
            _recordedPoint(segmentIndex: 0, latitude: 41.2),
          ]);
          final controller = _controllerWithActiveStore(
            store,
            repository: repository,
          );
          addTearDown(controller.dispose);

          expect(await controller.recoverActiveRecording(), isTrue);

          final record = (await repository.get('session_1'))!;
          expect(record.uploadStatus, LocalActivityUploadStatus.uploaded);
          expect(record.uploadedAt, uploadedAt);
          expect(
            await repository.readActivityFileContents(record),
            '<gpx>saved</gpx>',
          );
          expect(controller.state.status, ActivityRecordingStatus.completed);
          expect(controller.state.localActivityId, 'session_1');
          expect(store.session, isNull);
        },
      );

      test('preserves a paused session before its first fix', () async {
        final store = InMemoryActiveActivityStore();
        store.session = _activeSession(ActiveActivityStatus.paused);
        final controller = _controllerWithActiveStore(store);
        addTearDown(controller.dispose);

        final recovered = await controller.recoverActiveRecording();

        expect(recovered, isTrue);
        expect(controller.state.status, ActivityRecordingStatus.paused);
        expect(store.session, isNotNull);
        expect(store.clearCount, 0);
      });

      test(
        'requires an explicit stop before uploading a failed session',
        () async {
          final directory = await Directory.systemTemp.createTemp(
            'endurain_recovery_consent_',
          );
          addTearDown(() => directory.deleteSync(recursive: true));
          final repository = _repositoryFor(directory);
          final store = InMemoryActiveActivityStore()
            ..session = _activeSession(ActiveActivityStatus.failed).copyWith(
              connectionOrigin: _profile.origin,
              connectionProfileId: _profile.id,
            );
          await store.appendPoints([
            _recordedPoint(segmentIndex: 0, latitude: 41.1),
            _recordedPoint(segmentIndex: 0, latitude: 41.2),
          ]);
          var uploadCount = 0;
          final controller = createTestRecordingController(
            recordingService: _recordingService(store: store),
            localActivityRepository: repository,
            isUploadAuthorized: () async => true,
            uploadService: ActivityUploadService(
              fetchIngestionJob: succeededUploadJob,
              pollPolicy: immediatePollPolicy,
              config: const ActivityUploadConfig(
                endpoint: '/upload',
                fieldName: 'file',
              ),
              uploadFile:
                  (
                    _,
                    _,
                    _, {
                    idempotencyKey,
                    expectedOrigin,
                    expectedProfileId,
                  }) async {
                    uploadCount += 1;
                    expect(expectedOrigin, _profile.origin);
                    expect(expectedProfileId, _profile.id);
                    return uploadResponse(202);
                  },
            ),
          );
          addTearDown(controller.dispose);

          expect(await controller.recoverActiveRecording(), isTrue);
          await controller.start(ActivityType.walk);
          await pumpEventQueue();

          expect(controller.state.status, ActivityRecordingStatus.paused);
          expect(controller.state.activityType, ActivityType.ride);
          expect(store.session!.localSessionId, 'session_1');
          expect(controller.finished.uploadStatus, ActivityUploadStatus.idle);
          expect(await repository.list(), isEmpty);
          expect(uploadCount, 0);

          await controller.stop();
          await controller.finished.upload();

          expect(uploadCount, 1);
          expect((await repository.list()).single.id, 'session_1');
          expect(controller.state.status, ActivityRecordingStatus.completed);
        },
      );

      test('returns false for malformed active session metadata', () async {
        final tempDirectory = await Directory.systemTemp.createTemp(
          'endurain_controller_recover_malformed_',
        );
        addTearDown(() => tempDirectory.deleteSync(recursive: true));
        final activeDirectory = Directory(
          '${tempDirectory.path}${Platform.pathSeparator}'
          '$activityStorageRootDir'
          '${Platform.pathSeparator}'
          '${FileActiveActivityStore.activeDirectoryName}',
        )..createSync(recursive: true);
        File(
          '${activeDirectory.path}${Platform.pathSeparator}'
          '${FileActiveActivityStore.sessionFileName}',
        ).writeAsStringSync('{ not valid json');
        final store = FileActiveActivityStore(
          supportDirectoryProvider: () async => tempDirectory,
        );
        final controller = _controllerWithActiveStore(store);
        addTearDown(controller.dispose);

        final recovered = await controller.recoverActiveRecording();

        expect(recovered, isFalse);
        expect(controller.state.status, ActivityRecordingStatus.idle);
      });
    });

    group('finalizing a completed recording', () {
      Future<
        ({
          ActivityRecordingController controller,
          _GatedGpxRepository repository,
          RecordingLocationPlatformAdapter adapter,
          InMemoryActiveActivityStore store,
        })
      >
      stoppedWithBlockedWrite() async {
        final directory = await Directory.systemTemp.createTemp(
          'endurain_controller_finalize_',
        );
        addTearDown(() => directory.deleteSync(recursive: true));
        final repository = _GatedGpxRepository(directory);
        final adapter = RecordingLocationPlatformAdapter();
        final store = InMemoryActiveActivityStore();
        final controller = createTestRecordingController(
          recordingService: _recordingService(adapter: adapter, store: store),
          localActivityRepository: repository,
          isUploadAuthorized: () async => false,
        );
        addTearDown(controller.dispose);
        await controller.start(ActivityType.run);
        adapter.addPosition(recordingPosition());
        await pumpEventQueue();
        return (
          controller: controller,
          repository: repository,
          adapter: adapter,
          store: store,
        );
      }

      test('writes the GPX once when recovery runs during the write', () async {
        final fixture = await stoppedWithBlockedWrite();
        final controller = fixture.controller;
        final repository = fixture.repository;

        final stopping = controller.stop();
        await repository.writeStarted.future;
        expect(repository.writeCount, 1);
        final recovery = controller.recoverActiveRecording();
        await pumpEventQueue();
        repository.gate.complete();
        await stopping;

        expect(await recovery, isFalse);
        expect(repository.writeCount, 1);
        expect(await repository.list(), hasLength(1));
        expect(controller.state.status, ActivityRecordingStatus.completed);
      });

      test('a repeated stop awaits the finalize in flight', () async {
        final fixture = await stoppedWithBlockedWrite();
        final controller = fixture.controller;
        final repository = fixture.repository;

        final first = controller.stop();
        await repository.writeStarted.future;
        final second = controller.stop();
        await pumpEventQueue();
        repository.gate.complete();
        await Future.wait([first, second]);

        expect(repository.writeCount, 1);
        expect(await repository.list(), hasLength(1));
        expect(controller.state.status, ActivityRecordingStatus.completed);
      });

      Future<String> savedGpx(LocalActivityRepository repository) async => File(
        await repository.readActivityFilePath((await repository.list()).single),
      ).readAsString();

      test('dismissing during the save keeps the whole track', () async {
        final fixture = await stoppedWithBlockedWrite();
        final controller = fixture.controller;
        final repository = fixture.repository;

        final stopping = controller.stop();
        await repository.writeStarted.future;
        final dismissing = controller.clearCompleted();
        await pumpEventQueue();
        repository.gate.complete();
        await Future.wait([stopping, dismissing]);

        expect(await savedGpx(repository), contains('<trkpt'));
        expect(controller.state.status, ActivityRecordingStatus.idle);
        expect(controller.finished.record, isNull);
      });

      test('a new start during the save keeps the whole track', () async {
        final fixture = await stoppedWithBlockedWrite();
        final controller = fixture.controller;
        final repository = fixture.repository;

        final stopping = controller.stop();
        await repository.writeStarted.future;
        final starting = controller.start(ActivityType.ride);
        await pumpEventQueue();
        repository.gate.complete();
        await Future.wait([stopping, starting]);

        expect(await savedGpx(repository), contains('<trkpt'));
        expect(controller.state.status, ActivityRecordingStatus.recording);
        expect(controller.state.activityType, ActivityType.ride);
      });

      test('deleting during the save leaves nothing behind', () async {
        final fixture = await stoppedWithBlockedWrite();
        final controller = fixture.controller;
        final repository = fixture.repository;

        final stopping = controller.stop();
        await repository.writeStarted.future;
        final deleting = controller.discard();
        await pumpEventQueue();
        repository.gate.complete();
        await Future.wait([stopping, deleting]);

        expect(await repository.list(), isEmpty);
        expect(fixture.store.points, isEmpty);
        expect(controller.state.status, ActivityRecordingStatus.idle);
      });

      for (final (name, act)
          in <(String, Future<void> Function(ActivityRecordingController))>[
            ('dismissing', (controller) => controller.clearCompleted()),
            (
              'a new start',
              (controller) => controller.start(ActivityType.ride),
            ),
          ]) {
        test('$name during a save that fails keeps the recording', () async {
          final fixture = await stoppedWithBlockedWrite();
          final controller = fixture.controller;
          final repository = fixture.repository;

          final stopping = controller.stop();
          await repository.writeStarted.future;
          final acting = act(controller);
          await pumpEventQueue();
          repository.gate.completeError(
            const AppException(AppErrorCode.activityLocalSaveFailed),
          );
          await Future.wait([stopping, acting]);

          expect(fixture.store.points, isNotEmpty);
          expect(controller.state.canRecover, isTrue);
          expect(
            controller.state.lastError,
            ActivityRecordingError.localSaveFailed,
          );
        });
      }
    });

    test('ignores type changes while active', () async {
      final adapter = RecordingLocationPlatformAdapter();
      final service = _recordingService(adapter: adapter);
      final controller = createTestRecordingController(
        recordingService: service,
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.run);
      await pumpEventQueue();
      controller.selectActivityType(ActivityType.hike);

      expect(controller.selectedActivityType, ActivityType.run);
    });

    test(
      'generates GPX and retained local record when recording completes',
      () async {
        final adapter = RecordingLocationPlatformAdapter();
        final tempDirectory = await Directory.systemTemp.createTemp(
          'endurain_local_complete_',
        );
        addTearDown(() => tempDirectory.deleteSync(recursive: true));
        final repository = _repositoryFor(tempDirectory);
        final service = _recordingService(adapter: adapter);
        final controller = createTestRecordingController(
          recordingService: service,
          localActivityRepository: repository,
          localActivityIdProvider: () => 'local_complete',
        );
        addTearDown(controller.dispose);

        await controller.start(ActivityType.run);
        adapter.addPosition(recordingPosition(latitude: 41.1, longitude: -8.6));
        await pumpEventQueue();
        await controller.stop();
        await controller.finished.upload();

        final records = await repository.list();
        expect(controller.state.status, ActivityRecordingStatus.completed);
        final gpx = await File(
          await repository.readActivityFilePath(records.single),
        ).readAsString();
        expect(gpx, contains('<gpx'));
        expect(gpx, contains('<trkpt lat="41.1" lon="-8.6">'));
        expect(controller.state.localActivityId, 'local_complete');
        expect(records, hasLength(1));
        expect(records.single.id, 'local_complete');
        expect(await repository.hasActivityFile(records.single), isTrue);
      },
    );

    test('reports a stored recording', () async {
      final adapter = RecordingLocationPlatformAdapter();
      final tempDirectory = await Directory.systemTemp.createTemp(
        'endurain_local_stored_',
      );
      addTearDown(() => tempDirectory.deleteSync(recursive: true));
      var stored = 0;
      final controller = createTestRecordingController(
        recordingService: _recordingService(adapter: adapter),
        localActivityRepository: _repositoryFor(tempDirectory),
        onRecordingStored: () async => stored++,
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.run);
      adapter.addPosition(recordingPosition(latitude: 41.1, longitude: -8.6));
      await pumpEventQueue();
      expect(stored, 0);
      await controller.stop();

      expect(stored, 1);
    });

    test('does not generate GPX for discarded recordings', () async {
      final adapter = RecordingLocationPlatformAdapter();
      final service = _recordingService(adapter: adapter);
      final controller = createTestRecordingController(
        recordingService: service,
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.run);
      adapter.addPosition(recordingPosition(latitude: 41.1, longitude: -8.6));
      await pumpEventQueue();
      await controller.discard();

      expect(controller.state.status, ActivityRecordingStatus.idle);
    });

    test('leaves empty recordings without GPX content', () async {
      final adapter = RecordingLocationPlatformAdapter();
      final service = _recordingService(adapter: adapter);
      final controller = createTestRecordingController(
        recordingService: service,
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.run);
      await controller.stop();
      await pumpEventQueue();

      expect(controller.state.status, ActivityRecordingStatus.failed);
    });

    test('surfaces GPX generation failures as recording failures', () async {
      final directory = await Directory.systemTemp.createTemp(
        'endurain_gpx_failure_',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final adapter = RecordingLocationPlatformAdapter();
      final service = _recordingService(adapter: adapter);
      final diagnostics = _CapturingDiagnosticsRecorder();
      final repository = _repositoryFor(directory);
      final controller = createTestRecordingController(
        recordingService: service,
        localActivityRepository: repository,
        gpxBuilder: const _ThrowingGpxBuilder(),
        diagnostics: diagnostics,
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.run);
      adapter.addPosition(recordingPosition());
      await pumpEventQueue();
      await controller.stop();

      expect(controller.state.status, ActivityRecordingStatus.failed);
      expect(
        controller.state.lastError,
        ActivityRecordingError.gpxGenerationFailed,
      );
      expect(controller.finished.uploadStatus, ActivityUploadStatus.idle);
      // Neither a record nor a partial GPX (or its staging file) is left.
      expect(await repository.list(), isEmpty);
      expect(
        directory
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (file) => file.path.contains('${Platform.pathSeparator}gpx'),
            ),
        isEmpty,
      );
      // M2: a sanitized breadcrumb (error type only, no coordinates) is
      // recorded so the failure is observable in a field report.
      final breadcrumb = diagnostics.breadcrumbs.singleWhere(
        (entry) => entry.event == DiagnosticsEvents.activityGpxGenerationFailed,
      );
      expect(breadcrumb.details['type'], 'StateError');
    });

    test(
      'retries failed finalization without replacing the recording',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'endurain_retry_finalize_',
        );
        addTearDown(() => directory.deleteSync(recursive: true));
        final repository = _repositoryFor(directory);
        final store = InMemoryActiveActivityStore();
        final adapter = RecordingLocationPlatformAdapter();
        final builder = _RetryableGpxBuilder();
        final controller = createTestRecordingController(
          recordingService: _recordingService(adapter: adapter, store: store),
          gpxBuilder: builder,
          localActivityRepository: repository,
          localActivityIdProvider: () => 'same_session',
          isUploadAuthorized: () async => false,
        );
        addTearDown(controller.dispose);
        await controller.start(ActivityType.run);
        adapter.addPosition(recordingPosition());
        await pumpEventQueue();
        await controller.stop();

        expect(controller.state.status, ActivityRecordingStatus.failed);
        expect(store.session?.localSessionId, 'same_session');
        expect(await repository.list(), isEmpty);
        builder.fail = false;
        await controller.resume();
        await pumpEventQueue();

        expect(controller.state.status, ActivityRecordingStatus.completed);
        expect(controller.state.localActivityId, 'same_session');
        expect((await repository.list()).single.id, 'same_session');
        expect(store.session, isNull);
      },
    );

    test('surfaces local save failures before upload starts', () async {
      final adapter = RecordingLocationPlatformAdapter();
      final service = _recordingService(adapter: adapter);
      final controller = createTestRecordingController(
        recordingService: service,
        localActivityRepository: _ThrowingLocalActivityRepository(),
        uploadService: _uploadServiceReturning(202),
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.run);
      adapter.addPosition(recordingPosition());
      await pumpEventQueue();
      await controller.stop();

      expect(controller.state.status, ActivityRecordingStatus.failed);
      expect(
        controller.state.lastError,
        ActivityRecordingError.localSaveFailed,
      );
      expect(controller.finished.uploadStatus, ActivityUploadStatus.failed);
      expect(
        controller.finished.uploadError,
        isA<AppException>().having(
          (exception) => exception.code,
          'code',
          AppErrorCode.activityLocalSaveFailed,
        ),
      );
    });

    test(
      'a real stop with a failing repository reaches failed/localSaveFailed',
      () async {
        final adapter = RecordingLocationPlatformAdapter();
        final service = _recordingService(adapter: adapter);
        final controller = createTestRecordingController(
          recordingService: service,
          localActivityRepository: _ThrowingLocalActivityRepository(),
          uploadService: _uploadServiceReturning(202),
        );
        addTearDown(controller.dispose);

        await controller.start(ActivityType.run);
        adapter.addPosition(recordingPosition());
        await pumpEventQueue();
        await controller.stop();

        expect(controller.state.status, ActivityRecordingStatus.failed);
        expect(
          controller.state.lastError,
          ActivityRecordingError.localSaveFailed,
        );
      },
    );

    test(
      'localSaveFailed is terminal: stopping/completed transitions are ignored',
      () async {
        // Drives `_setState` directly through the recording service's state
        // stream — the only path that reaches the guard. Going through
        // `finished.upload()` does NOT work: it early-returns while the
        // status is not `completed`, so the guard is never evaluated and the
        // assertion would hold even with the guard deleted.
        final service = _StatePushingRecordingService();
        final controller = createTestRecordingController(
          recordingService: service,
        );
        addTearDown(controller.dispose);

        service.push(
          ActivityRecordingState(
            status: ActivityRecordingStatus.failed,
            activityType: ActivityType.run,
            lastError: ActivityRecordingError.localSaveFailed,
          ),
        );
        await pumpEventQueue();
        expect(controller.state.status, ActivityRecordingStatus.failed);

        // Act: push the two statuses the guard must reject.
        service.push(
          ActivityRecordingState(
            status: ActivityRecordingStatus.stopping,
            activityType: ActivityType.run,
          ),
        );
        await pumpEventQueue();

        expect(controller.state.status, ActivityRecordingStatus.failed);
        expect(
          controller.state.lastError,
          ActivityRecordingError.localSaveFailed,
        );

        service.push(
          ActivityRecordingState(
            status: ActivityRecordingStatus.completed,
            activityType: ActivityType.run,
          ),
        );
        await pumpEventQueue();

        expect(controller.state.status, ActivityRecordingStatus.failed);
        expect(
          controller.state.lastError,
          ActivityRecordingError.localSaveFailed,
        );
      },
    );

    test(
      'gpxGenerationFailed is terminal: stopping/completed are ignored',
      () async {
        final service = _StatePushingRecordingService();
        final controller = createTestRecordingController(
          recordingService: service,
        );
        addTearDown(controller.dispose);

        service.push(
          ActivityRecordingState(
            status: ActivityRecordingStatus.failed,
            activityType: ActivityType.run,
            lastError: ActivityRecordingError.gpxGenerationFailed,
          ),
        );
        await pumpEventQueue();

        service.push(
          ActivityRecordingState(
            status: ActivityRecordingStatus.completed,
            activityType: ActivityType.run,
          ),
        );
        await pumpEventQueue();

        expect(controller.state.status, ActivityRecordingStatus.failed);
        expect(
          controller.state.lastError,
          ActivityRecordingError.gpxGenerationFailed,
        );
      },
    );

    test(
      'a non-terminal failure still allows a later completed state',
      () async {
        // Guard scope check: only localSaveFailed/gpxGenerationFailed are
        // terminal. Any other failure must not block a subsequent completion.
        final service = _StatePushingRecordingService();
        final controller = createTestRecordingController(
          recordingService: service,
        );
        addTearDown(controller.dispose);

        service.push(
          ActivityRecordingState(
            status: ActivityRecordingStatus.failed,
            activityType: ActivityType.run,
            lastError: ActivityRecordingError.locationStreamFailed,
          ),
        );
        await pumpEventQueue();

        service.push(
          ActivityRecordingState(
            status: ActivityRecordingStatus.completed,
            activityType: ActivityType.run,
            localActivityId: 'activity_1',
          ),
        );
        await pumpEventQueue();

        expect(controller.state.status, ActivityRecordingStatus.completed);
      },
    );

    test(
      'carries the local activity id forward onto a completed state',
      () async {
        // Covers the carry-forward branch: a completed state that arrives
        // without a localActivityId must inherit the one already held.
        final service = _StatePushingRecordingService();
        final controller = createTestRecordingController(
          recordingService: service,
        );
        addTearDown(controller.dispose);

        service.push(
          ActivityRecordingState(
            status: ActivityRecordingStatus.recording,
            activityType: ActivityType.run,
            localActivityId: 'activity_42',
          ),
        );
        await pumpEventQueue();
        expect(controller.state.localActivityId, 'activity_42');

        service.push(
          ActivityRecordingState(
            status: ActivityRecordingStatus.completed,
            activityType: ActivityType.run,
          ),
        );
        await pumpEventQueue();

        expect(controller.state.status, ActivityRecordingStatus.completed);
        expect(controller.state.localActivityId, 'activity_42');
      },
    );

    test('marks retained record uploaded and keeps the file after successful upload', () async {
      final adapter = RecordingLocationPlatformAdapter();
      final tempDirectory = await Directory.systemTemp.createTemp(
        'endurain_upload_success_',
      );
      addTearDown(() => tempDirectory.deleteSync(recursive: true));
      final repository = _repositoryFor(tempDirectory);
      final service = _recordingService(adapter: adapter);
      final controller = createTestRecordingController(
        recordingService: service,
        localActivityRepository: repository,
        localActivityIdProvider: () => 'upload_success',
        uploadService: _uploadServiceReturning(202),
        activeConnectionProfile: () async => _profile,
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.run);
      adapter.addPosition(recordingPosition());
      await pumpEventQueue();
      await controller.stop();
      await controller.finished.upload();

      final record = (await repository.list()).single;
      expect(controller.finished.uploadStatus, ActivityUploadStatus.uploaded);
      expect(record.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(record.uploadedAt, isNotNull);
      expect(record.lastUploadErrorCode, isNull);
      expect(await repository.hasActivityFile(record), isTrue);
    });

    test('guest mode saves locally as pending without attempting upload', () async {
      final adapter = RecordingLocationPlatformAdapter();
      final tempDirectory = await Directory.systemTemp.createTemp(
        'endurain_guest_no_upload_',
      );
      addTearDown(() => tempDirectory.deleteSync(recursive: true));
      final repository = _repositoryFor(tempDirectory);
      final service = _recordingService(adapter: adapter);
      final controller = createTestRecordingController(
        recordingService: service,
        localActivityRepository: repository,
        localActivityIdProvider: () => 'guest_activity',
        // An accepting upload service would mark the record uploaded if it were
        // ever called; the authorization gate must prevent that.
        uploadService: _uploadServiceReturning(202),
        isUploadAuthorized: () async => false,
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.run);
      adapter.addPosition(recordingPosition());
      await pumpEventQueue();
      await controller.stop();
      await pumpEventQueue();

      final record = (await repository.list()).single;
      expect(
        controller.finished.uploadStatus,
        ActivityUploadStatus.awaitingSignIn,
      );
      expect(record.uploadStatus, LocalActivityUploadStatus.pending);
      expect(await repository.hasActivityFile(record), isTrue);
    });

    test(
      'starting again after a guest activity dismisses its summary and records',
      () async {
        final adapter = RecordingLocationPlatformAdapter();
        final tempDirectory = await Directory.systemTemp.createTemp(
          'endurain_guest_start_again_',
        );
        addTearDown(() => tempDirectory.deleteSync(recursive: true));
        final repository = _repositoryFor(tempDirectory);
        var nextId = 0;
        final controller = createTestRecordingController(
          recordingService: _recordingService(adapter: adapter),
          localActivityRepository: repository,
          localActivityIdProvider: () => 'guest_activity_${nextId++}',
          isUploadAuthorized: () async => false,
        );
        addTearDown(controller.dispose);

        await controller.start(ActivityType.run);
        adapter.addPosition(recordingPosition());
        await pumpEventQueue();
        await controller.stop();
        await pumpEventQueue();
        expect(controller.state.status, ActivityRecordingStatus.completed);

        await controller.start(ActivityType.walk);
        await pumpEventQueue();

        expect(controller.state.status, ActivityRecordingStatus.recording);
        expect(controller.state.activityType, ActivityType.walk);
        expect(controller.finished.uploadStatus, ActivityUploadStatus.idle);
        // The first activity stays saved for upload after sign-in.
        final saved = (await repository.list()).single;
        expect(saved.uploadStatus, LocalActivityUploadStatus.pending);
      },
    );

    test(
      'starting over a finished activity keeps the spoken announcements',
      () async {
        final adapter = RecordingLocationPlatformAdapter();
        final tempDirectory = await Directory.systemTemp.createTemp(
          'endurain_announcements_',
        );
        addTearDown(() => tempDirectory.deleteSync(recursive: true));
        final recorder = _RequestKeepingRecorder(
          store: InMemoryActiveActivityStore(),
          positions: adapter.positions,
        );
        final controller = createTestRecordingController(
          recordingService: ActivityRecordingService(
            recorder: recorder,
            locationService: LocationService(platformAdapter: adapter),
          ),
          localActivityRepository: _repositoryFor(tempDirectory),
          isUploadAuthorized: () async => false,
        );
        addTearDown(controller.dispose);
        await controller.start(ActivityType.run);
        adapter.addPosition(recordingPosition());
        await pumpEventQueue();
        await controller.stop();
        expect(controller.state.status, ActivityRecordingStatus.completed);
        final announcements = AudioAnnouncementConfig.build(
          l10n: AppLocalizationsEn(),
          settings: AudioAnnouncementSettings.defaults(),
          interval: const SplitSettings().intervalFor(
            ActivityType.walk,
            measurementSystem: MeasurementSystem.metric,
          ),
          activityType: ActivityType.walk,
          measurementSystem: MeasurementSystem.metric,
          languageTag: 'en',
        );

        controller.configureAudioAnnouncements(announcements);
        await controller.start(ActivityType.walk);

        expect(controller.state.status, ActivityRecordingStatus.recording);
        expect(
          recorder.lastRequest?.audioAnnouncementConfig,
          same(announcements),
        );
      },
    );

    group('a finished recording on screen', () {
      late SavedRecordRepository repository;
      late GatedUploadService uploads;
      late ActivityRecordingController controller;

      setUp(() async {
        repository = SavedRecordRepository();
        uploads = GatedUploadService();
        final adapter = RecordingLocationPlatformAdapter();
        controller = createTestRecordingController(
          recordingService: _recordingService(adapter: adapter),
          localActivityRepository: repository,
          localActivityIdProvider: () => savedRecord.id,
          uploadService: uploads,
        );
        addTearDown(controller.dispose);
        await controller.start(ActivityType.run);
        adapter.addPosition(recordingPosition());
        await pumpEventQueue();
        await controller.stop();
      });

      test('stays while its upload runs, whatever is started', () async {
        await controller.start(ActivityType.walk);

        expect(controller.state.status, ActivityRecordingStatus.completed);
        expect(controller.state.activityType, ActivityType.run);
        expect(controller.finished.record, same(savedRecord));
        expect(
          controller.finished.uploadStatus,
          ActivityUploadStatus.uploading,
        );
      });

      test('stays when it cannot be deleted', () async {
        uploads.result.complete(savedRecord);
        await pumpEventQueue();
        repository.deleteError = const AppException(
          AppErrorCode.activityLocalDeleteFailed,
        );

        await controller.discard();

        expect(controller.state.status, ActivityRecordingStatus.completed);
        expect(controller.finished.record, same(savedRecord));
        expect(
          controller.finished.uploadStatus,
          ActivityUploadStatus.cleanupFailed,
        );
      });
    });

    test('a new recording drops the error of a failed save', () async {
      final controller = createTestRecordingController(
        recordingService: _recordingService(),
        localActivityRepository: _ThrowingLocalActivityRepository(),
      );
      addTearDown(controller.dispose);
      await controller.finished.save(
        state: ActivityRecordingState(
          status: ActivityRecordingStatus.completed,
        ),
        id: 'unsaved',
        pages: const Stream.empty(),
        connectionOrigin: null,
        connectionProfileId: null,
      );
      expect(controller.finished.uploadStatus, ActivityUploadStatus.failed);

      await controller.start(ActivityType.run);

      expect(controller.state.status, ActivityRecordingStatus.recording);
      expect(controller.finished.uploadStatus, ActivityUploadStatus.idle);
      expect(controller.finished.uploadError, isNull);
    });

    test(
      'keeps the connection profile captured when recording starts',
      () async {
        final adapter = RecordingLocationPlatformAdapter();
        final tempDirectory = await Directory.systemTemp.createTemp(
          'endurain_recording_owner_',
        );
        addTearDown(() => tempDirectory.deleteSync(recursive: true));
        final repository = _repositoryFor(tempDirectory);
        var profile = const ConnectionProfile(
          id: 'profile-a',
          origin: 'https://same.example',
          kind: ConnectionKind.selfHosted,
        );
        final controller = createTestRecordingController(
          recordingService: _recordingService(adapter: adapter),
          localActivityRepository: repository,
          localActivityIdProvider: () => 'owned-recording',
          activeConnectionProfile: () async => profile,
          isUploadAuthorized: () async => false,
        );
        addTearDown(controller.dispose);

        await controller.start(ActivityType.run);
        profile = const ConnectionProfile(
          id: 'profile-b',
          origin: 'https://same.example',
          kind: ConnectionKind.selfHosted,
        );
        adapter.addPosition(recordingPosition());
        await pumpEventQueue();
        await controller.stop();

        final record = (await repository.list()).single;
        expect(record.connectionOrigin, 'https://same.example');
        expect(record.connectionProfileId, 'profile-a');
      },
    );

    test('marks auth failures with safe local upload error code', () async {
      final adapter = RecordingLocationPlatformAdapter();
      final tempDirectory = await Directory.systemTemp.createTemp(
        'endurain_upload_auth_failed_',
      );
      addTearDown(() => tempDirectory.deleteSync(recursive: true));
      final repository = _repositoryFor(tempDirectory);
      final service = _recordingService(adapter: adapter);
      final controller = createTestRecordingController(
        recordingService: service,
        localActivityRepository: repository,
        localActivityIdProvider: () => 'upload_auth_failed',
        uploadService: _sessionExpiredUploadService(),
        activeConnectionProfile: () async => _profile,
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.run);
      adapter.addPosition(recordingPosition());
      await pumpEventQueue();
      await controller.stop();
      await controller.finished.upload();

      final record = (await repository.list()).single;
      expect(controller.finished.uploadStatus, ActivityUploadStatus.failed);
      expect(record.uploadStatus, LocalActivityUploadStatus.failed);
      expect(record.lastUploadErrorCode, AppErrorCode.sessionExpired);
      expect(await repository.hasActivityFile(record), isTrue);
    });

    test(
      'clearCompleted resets active state and preserves local record',
      () async {
        final adapter = RecordingLocationPlatformAdapter();
        final tempDirectory = await Directory.systemTemp.createTemp(
          'endurain_clear_completed_',
        );
        addTearDown(() => tempDirectory.deleteSync(recursive: true));
        final repository = _repositoryFor(tempDirectory);
        final service = _recordingService(adapter: adapter);
        final controller = createTestRecordingController(
          recordingService: service,
          localActivityRepository: repository,
          localActivityIdProvider: () => 'clear_completed',
          uploadService: _uploadServiceReturning(202),
        );
        addTearDown(controller.dispose);

        await controller.start(ActivityType.run);
        adapter.addPosition(recordingPosition());
        await pumpEventQueue();
        await controller.stop();
        await controller.finished.upload();
        expect(controller.finished.record?.id, 'clear_completed');
        // The summary shows the record for as long as it is completed.
        controller.addListener(() {
          if (controller.state.status == ActivityRecordingStatus.completed) {
            expect(controller.finished.record, isNotNull);
          }
        });
        await controller.clearCompleted();

        expect(controller.finished.record, isNull);
        final records = await repository.list();
        expect(controller.state.status, ActivityRecordingStatus.idle);
        expect(records, hasLength(1));
        expect(await repository.hasActivityFile(records.single), isTrue);
      },
    );

    test('discard deletes retained local record and file', () async {
      final adapter = RecordingLocationPlatformAdapter();
      final tempDirectory = await Directory.systemTemp.createTemp(
        'endurain_discard_retained_',
      );
      addTearDown(() => tempDirectory.deleteSync(recursive: true));
      final repository = _repositoryFor(tempDirectory);
      final service = _recordingService(adapter: adapter);
      final controller = createTestRecordingController(
        recordingService: service,
        localActivityRepository: repository,
        localActivityIdProvider: () => 'discard_retained',
        uploadService: _uploadServiceReturning(500),
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.run);
      adapter.addPosition(recordingPosition());
      await pumpEventQueue();
      await controller.stop();
      await controller.finished.upload();
      expect(await repository.list(), hasLength(1));

      expect(controller.finished.record?.id, 'discard_retained');
      // The summary shows the record for as long as it is completed.
      controller.addListener(() {
        if (controller.state.status == ActivityRecordingStatus.completed) {
          expect(controller.finished.record, isNotNull);
        }
      });
      await controller.discard();

      expect(controller.finished.record, isNull);
      expect(controller.state.status, ActivityRecordingStatus.idle);
      expect(await repository.list(), isEmpty);
    });

    test(
      'retention setting removes the uploaded file but keeps metadata',
      () async {
        final adapter = RecordingLocationPlatformAdapter();
        final tempDirectory = await Directory.systemTemp.createTemp(
          'endurain_retention_disabled_',
        );
        addTearDown(() => tempDirectory.deleteSync(recursive: true));
        final repository = _repositoryFor(tempDirectory);
        final service = _recordingService(adapter: adapter);
        final controller = createTestRecordingController(
          recordingService: service,
          localActivityRepository: repository,
          localActivityIdProvider: () => 'retention_disabled',
          uploadService: _uploadServiceReturning(202),
          activeConnectionProfile: () async => _profile,
          retentionSettingsRepository: _FakeRetentionSettings(enabled: false),
        );
        addTearDown(controller.dispose);

        await controller.start(ActivityType.run);
        adapter.addPosition(recordingPosition());
        await pumpEventQueue();
        await controller.stop();
        await controller.finished.upload();

        final record = (await repository.list()).single;
        expect(record.uploadStatus, LocalActivityUploadStatus.uploaded);
        expect(await repository.hasActivityFile(record), isFalse);
      },
    );

    test(
      'cleanup failure keeps upload successful and shows cleanup state',
      () async {
        final adapter = RecordingLocationPlatformAdapter();
        final tempDirectory = await Directory.systemTemp.createTemp(
          'endurain_cleanup_failed_',
        );
        addTearDown(() => tempDirectory.deleteSync(recursive: true));
        final repository = _DeleteFileThrowingRepository(tempDirectory);
        final service = _recordingService(adapter: adapter);
        final controller = createTestRecordingController(
          recordingService: service,
          localActivityRepository: repository,
          localActivityIdProvider: () => 'cleanup_failed',
          uploadService: _uploadServiceReturning(202),
          activeConnectionProfile: () async => _profile,
          retentionSettingsRepository: _FakeRetentionSettings(enabled: false),
        );
        addTearDown(controller.dispose);

        await controller.start(ActivityType.run);
        adapter.addPosition(recordingPosition());
        await pumpEventQueue();
        await controller.stop();
        await controller.finished.upload();

        final record = (await repository.list()).single;
        expect(
          controller.finished.uploadStatus,
          ActivityUploadStatus.cleanupFailed,
        );
        expect(
          controller.finished.uploadError?.code,
          AppErrorCode.activityGpxCleanupFailed,
        );
        expect(record.uploadStatus, LocalActivityUploadStatus.uploaded);
        expect(
          record.lastUploadErrorCode,
          AppErrorCode.activityGpxCleanupFailed,
        );
        expect(await repository.hasActivityFile(record), isTrue);
      },
    );

    test('5xx upload is retried and succeeds on second attempt', () async {
      final adapter = RecordingLocationPlatformAdapter();
      final tempDirectory = await Directory.systemTemp.createTemp(
        'endurain_retry_5xx_',
      );
      addTearDown(() => tempDirectory.deleteSync(recursive: true));
      final repository = _repositoryFor(tempDirectory);
      final service = _recordingService(adapter: adapter);
      final controller = createTestRecordingController(
        recordingService: service,
        localActivityRepository: repository,
        localActivityIdProvider: () => 'retry_5xx',
        uploadService: _uploadServiceWithResponses([500, 202]),
        activeConnectionProfile: () async => _profile,
      );
      addTearDown(controller.dispose);

      await controller.start(ActivityType.run);
      adapter.addPosition(recordingPosition());
      await pumpEventQueue();
      await controller.stop();
      await controller.finished.upload();

      final records = await repository.list();
      expect(records.single.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(controller.finished.uploadStatus, ActivityUploadStatus.uploaded);
    });
  });
}

const _profile = ConnectionProfile(
  id: 'profile-1',
  origin: 'https://example.test',
  kind: ConnectionKind.selfHosted,
);

/// Repository whose GPX write waits on [gate], counting how many writes begin.
class _GatedGpxRepository extends LocalActivityRepository {
  _GatedGpxRepository(Directory dir)
    : super(
        supportDirectoryProvider: () async => dir,
        store: createTestActivityStore(dir),
      );

  final Completer<void> gate = Completer<void>();

  /// Completes when the first GPX write starts. The controller reads the
  /// record from the database first, which takes real time, so a test
  /// awaits this rather than a number of event-loop turns.
  final Completer<void> writeStarted = Completer<void>();
  int writeCount = 0;

  @override
  Future<String> writeGpxChunks({
    required String id,
    required Stream<String> chunks,
  }) async {
    writeCount += 1;
    if (!writeStarted.isCompleted) {
      writeStarted.complete();
    }
    await gate.future;
    return super.writeGpxChunks(id: id, chunks: chunks);
  }
}

class _ThrowingGpxBuilder extends ActivityGpxBuilder {
  const _ThrowingGpxBuilder();

  @override
  Stream<String> chunks({
    required ActivityRecordingState state,
    required Stream<List<TrackRun>> pages,
    required TrackSamples samples,
  }) => Stream.error(StateError('GPX generation failed'));
}

class _RetryableGpxBuilder extends ActivityGpxBuilder {
  bool fail = true;

  @override
  Stream<String> chunks({
    required ActivityRecordingState state,
    required Stream<List<TrackRun>> pages,
    required TrackSamples samples,
  }) {
    if (fail) {
      return Stream.error(StateError('GPX generation failed'));
    }
    return super.chunks(state: state, pages: pages, samples: samples);
  }
}

class _CapturingDiagnosticsRecorder implements DiagnosticsRecorder {
  final List<DiagnosticsBreadcrumb> breadcrumbs = [];

  @override
  void recordBreadcrumbSync(
    String event, {
    Map<String, Object?> details = const {},
  }) {
    breadcrumbs.add(
      DiagnosticsBreadcrumb(at: null, event: event, details: details),
    );
  }

  @override
  void recordErrorSync(
    Object error,
    StackTrace stackTrace, {
    String source = DiagnosticsSources.uncaught,
  }) {}
}

class _ThrowingLocalActivityRepository extends LocalActivityRepository {
  _ThrowingLocalActivityRepository()
    : super(supportDirectoryProvider: () async => Directory.systemTemp);

  @override
  Future<LocalActivityRecord?> get(String id) async => null;

  @override
  Future<String> writeActivityFile({
    required String id,
    required ActivityFileFormat format,
    required String contents,
  }) {
    throw const AppException(AppErrorCode.activityLocalSaveFailed);
  }

  @override
  Future<String> writeGpxChunks({
    required String id,
    required Stream<String> chunks,
  }) {
    throw const AppException(AppErrorCode.activityLocalSaveFailed);
  }
}

/// Recording service double that lets a test push arbitrary states onto the
/// stream `ActivityRecordingController` subscribes to.
///
/// This is the only way to reach the controller's `_setState` guard: the
/// public API (`stop`, `uploadCompletedGpx`, ...) early-returns before the
/// guard whenever the controller is already in a terminal failed state, so a
/// test driving those methods cannot distinguish a working guard from a
/// deleted one.
class _StatePushingRecordingService extends ActivityRecordingService {
  _StatePushingRecordingService()
    : super(recorder: _InertActivityLocationRecorder());

  final StreamController<ActivityRecordingState> _pushed =
      StreamController<ActivityRecordingState>.broadcast();

  @override
  Stream<ActivityRecordingState> get stateStream => _pushed.stream;

  void push(ActivityRecordingState state) => _pushed.add(state);

  @override
  void dispose() {
    unawaited(_pushed.close());
    super.dispose();
  }
}

/// Keeps the request the last recording was started with.
class _RequestKeepingRecorder extends GeolocatorActivityLocationRecorder {
  _RequestKeepingRecorder({required super.store, required super.positions});

  ActivityRecorderStartRequest? lastRequest;

  @override
  Future<void> start(ActivityRecorderStartRequest request) {
    lastRequest = request;
    return super.start(request);
  }
}

/// Minimal recorder that never emits and never fails; the state-pushing
/// service drives the controller directly instead.
class _InertActivityLocationRecorder implements ActivityLocationRecorder {
  @override
  Stream<ActivityRecorderEvent> get events =>
      const Stream<ActivityRecorderEvent>.empty();

  @override
  Future<void> start(ActivityRecorderStartRequest request) async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<ActiveActivitySession?> stop() async => null;

  @override
  Future<ActiveActivitySession> markLap() =>
      throw StateError('The inert recorder holds no session.');

  @override
  Future<void> updateAutoPause(MovementAutoPauseConfig config) async {}

  @override
  Future<void> discard() async {}

  @override
  Future<List<RecordedActivityPoint>> drain({
    int sinceOffset = 0,
    required int limit,
  }) async => const [];

  @override
  Future<ActiveActivitySession?> recoverActiveSession() async => null;

  @override
  Future<void> dispose() async {}
}

class _DeleteFileThrowingRepository extends LocalActivityRepository {
  _DeleteFileThrowingRepository(Directory dir)
    : super(
        supportDirectoryProvider: () async => dir,
        store: createTestActivityStore(dir),
      );

  @override
  Future<void> deleteActivityFile(LocalActivityRecord record) {
    throw const AppException(AppErrorCode.activityLocalDeleteFailed);
  }
}

class _FakeRetentionSettings extends ActivityRetentionSettingsRepository {
  _FakeRetentionSettings({required this.enabled})
    : super(preferences: FakePreferencesStore());

  final bool enabled;

  @override
  Future<bool> isRetainUploadedFilesEnabled() async => enabled;

  @override
  Future<void> setRetainUploadedFilesEnabled(bool enabled) async {}
}

ActivityRecordingService _recordingService({
  RecordingLocationPlatformAdapter? adapter,
  ActiveActivityStore? store,
}) {
  final platform = adapter ?? RecordingLocationPlatformAdapter();
  final locationService = LocationService(platformAdapter: platform);
  final activeStore = store ?? InMemoryActiveActivityStore();
  return ActivityRecordingService(
    recorder: GeolocatorActivityLocationRecorder(
      store: activeStore,
      positions: platform.positions,
    ),
    locationService: locationService,
  );
}

LocalActivityRepository _repositoryFor(Directory directory) {
  return createTestLocalActivityRepository(directory);
}

ActivityRecordingController _controllerWithActiveStore(
  ActiveActivityStore store, {
  LocalActivityRepository? repository,
}) {
  return createTestRecordingController(
    recordingService: _recordingService(store: store),
    localActivityRepository: repository,
  );
}

ActiveActivitySession _activeSession(ActiveActivityStatus status) {
  return ActiveActivitySession(
    localSessionId: 'session_1',
    activityType: ActivityType.ride,
    status: status,
    startedAt: DateTime.utc(2026, 6, 3, 9),
    elapsedDurationSeconds: 120,
  );
}

RecordedActivityPoint _recordedPoint({
  required int segmentIndex,
  required double latitude,
}) {
  return RecordedActivityPoint(
    timestamp: DateTime.utc(2026, 6, 3, 9),
    latitude: latitude,
    longitude: -8,
    segmentIndex: segmentIndex,
  );
}

/// An upload service whose session expired: the API client throws once a
/// `401` survives the session refresh.
ActivityUploadService _sessionExpiredUploadService() {
  return ActivityUploadService(
    config: const ActivityUploadConfig(endpoint: '/upload', fieldName: 'file'),
    uploadFile: (
      _,
      _,
      _, {
      idempotencyKey,
      expectedOrigin,
      expectedProfileId,
    }) async => throw const AppException(AppErrorCode.sessionExpired),
  );
}

ActivityUploadService _uploadServiceReturning(int statusCode) {
  return ActivityUploadService(
    fetchIngestionJob: succeededUploadJob,
    pollPolicy: immediatePollPolicy,
    config: const ActivityUploadConfig(endpoint: '/upload', fieldName: 'file'),
    uploadFile:
        (_, _, _, {idempotencyKey, expectedOrigin, expectedProfileId}) async {
          return uploadResponse(statusCode);
        },
  );
}

ActivityUploadService _uploadServiceWithResponses(List<int> statusCodes) {
  var callCount = 0;
  return ActivityUploadService(
    fetchIngestionJob: succeededUploadJob,
    pollPolicy: immediatePollPolicy,
    config: const ActivityUploadConfig(endpoint: '/upload', fieldName: 'file'),
    retryPolicy: ActivityUploadRetryPolicy(
      maxAttempts: statusCodes.length,
      delay: (_, _) async {},
    ),
    uploadFile:
        (_, _, _, {idempotencyKey, expectedOrigin, expectedProfileId}) async {
          final code = statusCodes[callCount++];
          return uploadResponse(code);
        },
  );
}
