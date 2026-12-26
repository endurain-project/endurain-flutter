import 'dart:async';
import 'dart:io';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/features/activity/controllers/local_activity_history_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/fake_share_service.dart';
import '../../../helpers/fake_upload_job.dart';
import '../../../helpers/local_activity_listing.dart';
import '../../../helpers/setting_save_failure.dart';
import '../../../helpers/sqlite_local_activity_repository.dart';

void main() {
  group('LocalActivityHistoryController', () {
    late Directory tempDirectory;
    late LocalActivityRepository repository;

    setUp(() async {
      tempDirectory = await Directory.systemTemp.createTemp(
        'endurain_history_controller_',
      );
      repository = createTestLocalActivityRepository(tempDirectory);
    });

    tearDown(() {
      if (tempDirectory.existsSync()) {
        tempDirectory.deleteSync(recursive: true);
      }
    });

    group('refreshing a paged list', () {
      LocalActivityHistoryController build(LocalActivityRepository repo) {
        final controller = LocalActivityHistoryController(
          activeConnectionProfile: _signedIn,
          accountChanges: ChangeNotifier(),
          repository: repo,
          uploadService: _uploadServiceReturning(202),
          shareService: FakeShareService(),
        );
        addTearDown(controller.dispose);
        return controller;
      }

      test('keeps every loaded page and the records on them', () async {
        await _seedRecords(repository, 45);
        final controller = build(repository);
        await controller.load();
        await controller.loadMore();
        await controller.loadMore();
        expect(controller.records, hasLength(45));
        final pageThree = controller.records[44].id;

        await controller.refresh();

        expect(controller.records, hasLength(45));
        expect(controller.recordById(pageThree), isNotNull);
        expect(controller.error, isNull);
      });

      test('derives hasMore from what the refresh read', () async {
        await _seedRecords(repository, 25);
        final controller = build(repository);
        await controller.load();
        expect(controller.hasMore, isTrue);

        await controller.refresh();
        expect(controller.records, hasLength(20));
        expect(controller.hasMore, isTrue);

        await controller.loadMore();
        await controller.refresh();
        expect(controller.records, hasLength(25));
        expect(controller.hasMore, isFalse);
      });

      test('drops a page that finishes after a refresh began', () async {
        await _seedRecords(repository, 45);
        final gated = _GatedListRepository(tempDirectory);
        final controller = build(gated);
        await controller.load();
        gated.gated = true;

        final more = controller.loadMore();
        await pumpEventQueue();
        final refresh = controller.refresh();
        await pumpEventQueue();
        expect(gated.pending, hasLength(2));
        // The refresh answers first, then the stale page arrives.
        gated.pending[1].complete();
        await refresh;
        gated.pending[0].complete();
        await more;

        gated.gated = false;
        final expected = await gated.listPage(
          offset: 0,
          limit: 100,
          profile: null,
        );
        expect(controller.records.map((r) => r.id), [
          for (final record in expected.take(20)) record.id,
        ]);
        expect(controller.isLoading, isFalse);
      });

      test('stays loading until the current loader ends', () async {
        await _seedRecords(repository, 45);
        final gated = _GatedListRepository(tempDirectory);
        final controller = build(gated);
        await controller.load();
        gated.gated = true;

        final more = controller.loadMore();
        await pumpEventQueue();
        final refresh = controller.refresh();
        await pumpEventQueue();
        // The superseded page ends first; the refresh is still running.
        gated.pending[0].complete();
        await more;
        expect(controller.isLoading, isTrue);

        gated.pending[1].complete();
        await refresh;
        expect(controller.isLoading, isFalse);
      });

      test('does not page while a refresh is running', () async {
        await _seedRecords(repository, 45);
        final gated = _GatedListRepository(tempDirectory);
        final controller = build(gated);
        await controller.load();
        gated.gated = true;

        final refresh = controller.refresh();
        await pumpEventQueue();
        await controller.loadMore();
        expect(gated.pending, hasLength(1));

        gated.pending.single.complete();
        await refresh;
      });

      test('drops a page that finishes after a delete', () async {
        await _seedRecords(repository, 45);
        final gated = _GatedListRepository(tempDirectory);
        final controller = build(gated);
        await controller.load();
        gated.gated = true;

        final more = controller.loadMore();
        await pumpEventQueue();
        await controller.delete(controller.records.first.id);
        gated.pending.single.complete();
        await more;

        expect(controller.records, hasLength(19));
        expect(controller.isLoading, isFalse);
      });
    });

    group('when the upload queue finishes', () {
      late StreamController<void> uploads;
      late LocalActivityHistoryController controller;

      setUp(() {
        uploads = StreamController<void>.broadcast();
        addTearDown(uploads.close);
        controller = LocalActivityHistoryController(
          activeConnectionProfile: _signedIn,
          accountChanges: ChangeNotifier(),
          repository: repository,
          uploadService: _uploadServiceReturning(202),
          shareService: FakeShareService(),
          uploadCompletedSignal: uploads.stream,
        );
      });

      /// Marks [record] uploaded in storage, as the queue does, and announces
      /// it.
      Future<void> finishUpload(LocalActivityRecord record) async {
        await repository.upsert(
          record.copyWith(uploadStatus: LocalActivityUploadStatus.uploaded),
        );
        uploads.add(null);
        await _untilLoaded(controller);
      }

      test('shows the new status and keeps the loaded pages', () async {
        addTearDown(controller.dispose);
        await _seedRecords(repository, 45);
        final record = await _createRecord(repository, id: 'waiting');
        await controller.load();
        await controller.loadMore();
        await controller.loadMore();
        expect(controller.records, hasLength(46));

        await finishUpload(record);

        expect(controller.records, hasLength(46));
        expect(
          controller.recordById('waiting')!.uploadStatus,
          LocalActivityUploadStatus.uploaded,
        );
      });

      test('reloads only the record a details route shows', () async {
        addTearDown(controller.dispose);
        await _seedRecords(repository, 3);
        final record = await _createRecord(repository, id: 'waiting');
        await controller.loadRecord('waiting');

        await finishUpload(record);

        expect(controller.records.map((r) => r.id), ['waiting']);
        expect(
          controller.records.single.uploadStatus,
          LocalActivityUploadStatus.uploaded,
        );
      });

      test('stops listening once disposed', () {
        expect(uploads.hasListener, isTrue);

        controller.dispose();

        expect(uploads.hasListener, isFalse);
      });
    });

    group('another account', () {
      const mine = ConnectionProfile(
        id: 'https://a.test#me',
        origin: 'https://a.test',
        kind: ConnectionKind.selfHosted,
      );

      LocalActivityRecord owned(String id, String? profileId) =>
          _recordWithGpx(id: id, activityFileName: '$id.gpx').copyWith(
            connectionOrigin: profileId == null ? null : mine.origin,
            connectionProfileId: profileId,
          );

      LocalActivityHistoryController build(ConnectionProfile? profile) {
        final controller = LocalActivityHistoryController(
          activeConnectionProfile: () async => profile,
          accountChanges: ChangeNotifier(),
          repository: repository,
          uploadService: _uploadServiceReturning(202),
          shareService: FakeShareService(),
        );
        addTearDown(controller.dispose);
        return controller;
      }

      setUp(() async {
        await repository.upsert(owned('mine', mine.id));
        await repository.upsert(owned('guest', null));
        await repository.upsert(owned('theirs', 'https://a.test#other'));
      });

      test('lists only what the signed-in account owns or no account '
          'owns', () async {
        final controller = build(mine);

        await controller.load();

        expect(controller.records.map((r) => r.id).toSet(), {'mine', 'guest'});
      });

      test('lists only what no account owns while signed out', () async {
        final controller = build(null);

        await controller.load();

        expect(controller.records.map((r) => r.id), ['guest']);
      });

      test('does not open a record another account owns', () async {
        final controller = build(mine);

        await controller.loadRecord('theirs');

        expect(controller.records, isEmpty);
      });

      group('once the account signs out', () {
        late ConnectionProfile? profile;
        late _AccountSignal accountChanges;
        late LocalActivityHistoryController controller;

        setUp(() {
          profile = mine;
          accountChanges = _AccountSignal();
          addTearDown(accountChanges.dispose);
          controller = LocalActivityHistoryController(
            activeConnectionProfile: () async => profile,
            accountChanges: accountChanges,
            repository: repository,
            uploadService: _uploadServiceReturning(202),
            shareService: FakeShareService(),
          );
          addTearDown(controller.dispose);
        });

        test('lists only what no account owns', () async {
          await controller.load();
          expect(controller.records.map((r) => r.id).toSet(), {
            'mine',
            'guest',
          });

          profile = null;
          accountChanges.emit();
          await pumpEventQueue();

          expect(controller.records.map((r) => r.id), ['guest']);
        });

        test('shows none of its rows while the reload reads', () async {
          await controller.loadRecord('mine');

          profile = null;
          accountChanges.emit();

          // Nothing is shown again unless a reload for the new account reads
          // it, so a failed reload leaves these rows hidden too.
          expect(controller.records, isEmpty);
          expect(controller.isLoading, isTrue);
          await pumpEventQueue();
        });

        test('closes the record it owned', () async {
          await controller.loadRecord('mine');
          expect(controller.records.map((r) => r.id), ['mine']);

          profile = null;
          accountChanges.emit();
          await pumpEventQueue();

          expect(controller.records, isEmpty);
        });

        test('drops a page read for the account', () async {
          for (var i = 0; i < 25; i++) {
            await repository.upsert(owned('mine-$i', mine.id));
          }
          await controller.load();
          expect(controller.hasMore, isTrue);
          final pageRead = controller.loadMore();

          profile = null;
          accountChanges.emit();
          await pageRead;
          await pumpEventQueue();

          expect(controller.records.map((r) => r.id), ['guest']);
        });
      });

      test('drops a retried record the account no longer sees', () async {
        final record = await _createRecord(repository, id: 'signed-in');
        var profile = await _signedIn();
        // The upload signs the account out, like a rejected token refresh.
        final controller = LocalActivityHistoryController(
          activeConnectionProfile: () async => profile,
          accountChanges: ChangeNotifier(),
          repository: repository,
          uploadService: ActivityUploadService(
            fetchIngestionJob: succeededUploadJob,
            pollPolicy: immediatePollPolicy,
            config: const ActivityUploadConfig(
              endpoint: '/upload',
              fieldName: 'file',
            ),
            uploadFile:
                (_, _, _, {idempotencyKey, expectedOrigin, expectedProfileId}) {
                  profile = null;
                  return Future.value(uploadResponse(202));
                },
          ),
          shareService: FakeShareService(),
        );
        addTearDown(controller.dispose);
        await controller.load();

        expect(controller.recordById(record.id), isNotNull);

        await controller.retryUpload(record.id);

        expect(controller.recordById(record.id), isNull);
      });
    });

    test('loads empty state', () async {
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: repository,
        uploadService: _uploadServiceReturning(202),
        shareService: FakeShareService(),
      );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.isLoading, isFalse);
      expect(controller.error, isNull);
      expect(controller.records, isEmpty);
    });

    test('loadRoute parses the stored GPX into a route', () async {
      final gpx = buildGpxDocument(
        name: 'run',
        type: 'run',
        segments: [
          [
            GpxTrackPoint(
              latitude: 41.1,
              longitude: -8.6,
              time: DateTime.utc(2026),
            ),
            GpxTrackPoint(
              latitude: 41.2,
              longitude: -8.5,
              time: DateTime.utc(2026, 1, 1, 0, 1),
            ),
          ],
        ],
      );
      final fileName = await repository.writeActivityFile(
        id: 'route_1',
        format: ActivityFileFormat.gpx,
        contents: gpx,
      );
      final record = _recordWithGpx(id: 'route_1', activityFileName: fileName);
      await repository.upsert(record);
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: repository,
        uploadService: _uploadServiceReturning(202),
        shareService: FakeShareService(),
      );
      addTearDown(controller.dispose);

      final route = await controller.loadRoute(record);

      expect(route, isNotNull);
      expect(route!.points, hasLength(2));
    });

    test('loadRoute returns null for a TCX file without reading it', () async {
      // The contents are a routed GPX document: they would parse into a route
      // if the controller read the file.
      final record = await _createRecord(
        repository,
        id: 'tcx_route',
        format: ActivityFileFormat.tcx,
        contents: buildGpxDocument(
          name: 'tcx_route',
          type: 'run',
          segments: [
            [
              GpxTrackPoint(
                latitude: 41,
                longitude: -8.6,
                time: DateTime.utc(2026),
              ),
              GpxTrackPoint(
                latitude: 41.1,
                longitude: -8.5,
                time: DateTime.utc(2026, 1, 1, 0, 1),
              ),
            ],
          ],
        ),
      );
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: repository,
        uploadService: _uploadServiceReturning(202),
        shareService: FakeShareService(),
      );
      addTearDown(controller.dispose);

      expect(await controller.loadRoute(record), isNull);
    });

    test('loadRoute returns null when the GPX has no track points', () async {
      final record = await _createRecord(repository, id: 'empty_route');
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: repository,
        uploadService: _uploadServiceReturning(202),
        shareService: FakeShareService(),
      );
      addTearDown(controller.dispose);

      expect(await controller.loadRoute(record), isNull);
    });

    test('loadRoute parses a large GPX on an isolate', () async {
      final points = [
        for (var i = 0; i < 3000; i++)
          GpxTrackPoint(
            latitude: 41 + i * 1e-5,
            longitude: -8.6 + i * 1e-5,
            time: DateTime.utc(2026).add(Duration(seconds: i)),
          ),
      ];
      final gpx = buildGpxDocument(
        name: 'long',
        type: 'run',
        segments: [points],
      );
      expect(gpx.length, greaterThan(gpxIsolateParseThreshold));
      final fileName = await repository.writeActivityFile(
        id: 'big',
        format: ActivityFileFormat.gpx,
        contents: gpx,
      );
      final record = _recordWithGpx(id: 'big', activityFileName: fileName);
      await repository.upsert(record);
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: repository,
        uploadService: _uploadServiceReturning(202),
        shareService: FakeShareService(),
      );
      addTearDown(controller.dispose);

      final route = await controller.loadRoute(record);

      expect(route!.points, hasLength(3000));
    });

    test(
      'loadRoute returns null and records a breadcrumb on failure',
      () async {
        final diagnostics = _CapturingDiagnostics();
        final controller = LocalActivityHistoryController(
          activeConnectionProfile: _signedIn,
          accountChanges: ChangeNotifier(),
          repository: _UnreadableGpxRepository(tempDirectory),
          uploadService: _uploadServiceReturning(202),
          shareService: FakeShareService(),
          diagnostics: diagnostics,
        );
        addTearDown(controller.dispose);

        final route = await controller.loadRoute(
          _recordWithGpx(id: 'broken', activityFileName: 'broken.gpx'),
        );

        expect(route, isNull);
        expect(diagnostics.events, ['activity.route_load_failed']);
      },
    );

    test('loadLaps reads the laps stored with the record', () async {
      final record = _recordWithGpx(id: 'laps', activityFileName: 'laps.gpx');
      final laps = [
        RecordingLap(
          number: 1,
          startedAt: record.startedAt,
          durationSeconds: 300,
          distanceMeters: 1000,
        ),
        RecordingLap(
          number: 2,
          startedAt: record.startedAt.add(const Duration(minutes: 5)),
          durationSeconds: 120,
          distanceMeters: 400,
        ),
      ];
      await repository.upsertWithLaps(record, laps);
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: repository,
        uploadService: _uploadServiceReturning(202),
        shareService: FakeShareService(),
      );
      addTearDown(controller.dispose);

      final loaded = await controller.loadLaps(record);

      expect(loaded.map((lap) => lap.durationSeconds), [300, 120]);
      expect(loaded.map((lap) => lap.distanceMeters), [1000, 400]);
    });

    test('loadLaps gives none and records a breadcrumb on failure', () async {
      final diagnostics = _CapturingDiagnostics();
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: _UnreadableLapsRepository(tempDirectory),
        uploadService: _uploadServiceReturning(202),
        shareService: FakeShareService(),
        diagnostics: diagnostics,
      );
      addTearDown(controller.dispose);

      final laps = await controller.loadLaps(
        _recordWithGpx(id: 'broken', activityFileName: 'broken.gpx'),
      );

      expect(laps, isEmpty);
      expect(diagnostics.events, ['activity.laps_load_failed']);
    });

    test('loadRoute returns null when the GPX file is missing', () async {
      final record = _recordWithGpx(id: 'ghost', activityFileName: 'ghost.gpx');
      await repository.upsert(record);
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: repository,
        uploadService: _uploadServiceReturning(202),
        shareService: FakeShareService(),
      );
      addTearDown(controller.dispose);

      expect(await controller.loadRoute(record), isNull);
    });

    test(
      'loads an activity by id independently of history pagination',
      () async {
        final target = await _createRecord(repository, id: 'target');
        for (var index = 0; index < 25; index++) {
          await _createRecord(repository, id: 'newer_$index');
        }
        final controller = LocalActivityHistoryController(
          activeConnectionProfile: _signedIn,
          accountChanges: ChangeNotifier(),
          repository: repository,
          uploadService: _uploadServiceReturning(202),
          shareService: FakeShareService(),
        );
        addTearDown(controller.dispose);

        await controller.loadRecord(target.id);

        expect(controller.records.map((record) => record.id), [target.id]);
        expect(controller.hasMore, isFalse);
      },
    );

    test('retries pending upload successfully', () async {
      final record = await _createRecord(repository, id: 'retry_success');
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: repository,
        uploadService: _uploadServiceReturning(202),
        shareService: FakeShareService(),
      );
      addTearDown(controller.dispose);
      await controller.load();

      await controller.retryUpload(record.id);

      final updatedRecord = (await repository.list()).single;
      expect(updatedRecord.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(updatedRecord.uploadedAt, isNotNull);
      expect(updatedRecord.lastUploadErrorCode, isNull);
      expect(await repository.hasActivityFile(updatedRecord), isTrue);
    });

    test('marks retry failure safely', () async {
      final record = await _createRecord(repository, id: 'retry_failed');
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: repository,
        uploadService: _uploadServiceReturning(500),
        shareService: FakeShareService(),
      );
      addTearDown(controller.dispose);
      await controller.load();

      await expectLater(
        controller.retryUpload(record.id),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.activityUploadFailed,
          ),
        ),
      );

      final updatedRecord = (await repository.list()).single;
      expect(updatedRecord.uploadStatus, LocalActivityUploadStatus.failed);
      expect(
        updatedRecord.lastUploadErrorCode,
        AppErrorCode.activityUploadFailed,
      );
      expect(await repository.hasActivityFile(updatedRecord), isTrue);
    });

    test(
      'retry updates an older loaded page without dropping newer rows',
      () async {
        for (var index = 0; index < 21; index++) {
          await _createRecord(repository, id: 'record_$index');
        }
        final controller = LocalActivityHistoryController(
          activeConnectionProfile: _signedIn,
          accountChanges: ChangeNotifier(),
          repository: repository,
          uploadService: _uploadServiceReturning(202),
          shareService: FakeShareService(),
        );
        addTearDown(controller.dispose);
        await controller.load();
        await controller.loadMore();
        final idsBefore = controller.records
            .map((record) => record.id)
            .toList();
        final oldestId = idsBefore.last;

        await controller.retryUpload(oldestId);

        expect(controller.records.map((record) => record.id), idsBefore);
        expect(
          controller.recordById(oldestId)?.uploadStatus,
          LocalActivityUploadStatus.uploaded,
        );
      },
    );

    test('deletes local record and refreshes list', () async {
      final record = await _createRecord(repository, id: 'delete_record');
      final removedProvenanceIds = <String>[];
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: repository,
        uploadService: _uploadServiceReturning(202),
        shareService: FakeShareService(),
        removeImportProvenance: (id) async {
          removedProvenanceIds.add(id);
        },
      );
      addTearDown(controller.dispose);
      await controller.load();

      await controller.delete(record.id);

      expect(controller.records, isEmpty);
      expect(await repository.list(), isEmpty);
      expect(removedProvenanceIds, ['delete_record']);
    });

    group('exportActivityFile', () {
      test('shares the file path with subject', () async {
        final record = await _createRecord(repository, id: 'export_ok');
        final shareService = FakeShareService();
        final controller = LocalActivityHistoryController(
          activeConnectionProfile: _signedIn,
          accountChanges: ChangeNotifier(),
          repository: repository,
          uploadService: _uploadServiceReturning(202),
          shareService: shareService,
        );
        addTearDown(controller.dispose);

        await controller.exportActivityFile(record.id, subject: 'My GPX');

        expect(shareService.calls, hasLength(1));
        expect(shareService.calls.single.subject, 'My GPX');
        expect(shareService.calls.single.paths, hasLength(1));
        expect(shareService.calls.single.paths.single, endsWith('.gpx'));
        expect(shareService.calls.single.mimeType, 'application/gpx+xml');
      });

      test('shares a TCX file with the TCX MIME type', () async {
        final record = await _createRecord(
          repository,
          id: 'export_tcx',
          format: ActivityFileFormat.tcx,
          contents: '<TrainingCenterDatabase />',
        );
        final shareService = FakeShareService();
        final controller = LocalActivityHistoryController(
          activeConnectionProfile: _signedIn,
          accountChanges: ChangeNotifier(),
          repository: repository,
          uploadService: _uploadServiceReturning(202),
          shareService: shareService,
        );
        addTearDown(controller.dispose);

        await controller.exportActivityFile(record.id);

        expect(shareService.calls.single.paths.single, endsWith('.tcx'));
        expect(
          shareService.calls.single.mimeType,
          'application/vnd.garmin.tcx+xml',
        );
      });

      test('throws activityLocalActivityNotFound for unknown id', () async {
        final shareService = FakeShareService();
        final controller = LocalActivityHistoryController(
          activeConnectionProfile: _signedIn,
          accountChanges: ChangeNotifier(),
          repository: repository,
          uploadService: _uploadServiceReturning(202),
          shareService: shareService,
        );
        addTearDown(controller.dispose);

        await expectLater(
          controller.exportActivityFile('non-existent'),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              AppErrorCode.activityLocalActivityNotFound,
            ),
          ),
        );
        expect(shareService.calls, isEmpty);
      });

      test('rethrows activityLocalGpxMissing when the file is absent', () async {
        // Create record without a GPX file on disk (activityFileName points to
        // a nonexistent file).
        final record = LocalActivityRecord(
          id: 'no_gpx',
          activityType: ActivityType.run,
          startedAt: DateTime.utc(2026, 6, 2, 10),
          endedAt: DateTime.utc(2026, 6, 2, 10, 30),
          elapsedDurationSeconds: 1800,
          distanceMeters: 5000,
          averageSpeedMetersPerSecond: 2.7,
          pointCount: 0,
          activityFileName: 'missing.gpx',
          uploadStatus: LocalActivityUploadStatus.pending,
          createdAt: DateTime.utc(2026, 6, 2, 10, 31),
          updatedAt: DateTime.utc(2026, 6, 2, 10, 31),
        );
        await repository.upsert(record);

        final shareService = FakeShareService();
        final controller = LocalActivityHistoryController(
          activeConnectionProfile: _signedIn,
          accountChanges: ChangeNotifier(),
          repository: repository,
          uploadService: _uploadServiceReturning(202),
          shareService: shareService,
        );
        addTearDown(controller.dispose);

        await expectLater(
          controller.exportActivityFile(record.id),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              AppErrorCode.activityLocalGpxMissing,
            ),
          ),
        );
        expect(shareService.calls, isEmpty);
      });
    });
  });

  group('LocalActivityHistoryController file retention', () {
    late Directory tempDirectory;
    late LocalActivityRepository repository;

    setUp(() async {
      tempDirectory = await Directory.systemTemp.createTemp(
        'endurain_history_retention_',
      );
      repository = createTestLocalActivityRepository(tempDirectory);
    });

    tearDown(() {
      if (tempDirectory.existsSync()) {
        tempDirectory.deleteSync(recursive: true);
      }
    });

    LocalActivityHistoryController buildController(
      ActivityRetentionSettingsRepository? retention,
    ) {
      final controller = LocalActivityHistoryController(
        activeConnectionProfile: _signedIn,
        accountChanges: ChangeNotifier(),
        repository: repository,
        uploadService: _uploadServiceReturning(202),
        shareService: FakeShareService(),
        retentionSettingsRepository: retention,
      );
      addTearDown(controller.dispose);
      return controller;
    }

    test('is not configurable without a retention repository', () async {
      final controller = buildController(null);

      await controller.load();

      expect(controller.canConfigureFileRetention, isFalse);
      expect(controller.retainUploadedFiles, isTrue);
    });

    test('load reads the stored preference', () async {
      final retention = _FakeRetentionSettings()..retainUploadedFiles = false;
      final controller = buildController(retention);

      await controller.load();

      expect(controller.canConfigureFileRetention, isTrue);
      expect(controller.retainUploadedFiles, isFalse);
    });

    test('a failing preference read keeps the default and the list', () async {
      await _createRecord(repository, id: 'local-1');
      final controller = buildController(_ThrowingRetentionSettings());

      await controller.load();

      expect(controller.retainUploadedFiles, isTrue);
      expect(controller.records.map((record) => record.id), ['local-1']);
      expect(controller.error, isNull);
    });

    test('setRetainUploadedFiles persists the new value', () async {
      final retention = _FakeRetentionSettings();
      final controller = buildController(retention);
      await controller.load();

      await controller.setRetainUploadedFiles(false);

      expect(controller.retainUploadedFiles, isFalse);
      expect(retention.retainUploadedFiles, isFalse);
    });

    test('setRetainUploadedFiles reverts when the write fails', () async {
      final controller = buildController(_ThrowingRetentionSettings());
      await controller.load();

      await expectLater(
        controller.setRetainUploadedFiles(false),
        throwsSettingSaveFailed,
      );

      // The switch must not keep showing a value that was never stored.
      expect(controller.retainUploadedFiles, isTrue);
    });

    test('a read that finishes after a save does not undo it', () async {
      final retention = _GatedRetentionSettings()..stored = true;
      final controller = buildController(retention);

      final load = controller.load();
      // The read is in flight with the old value when the user toggles.
      final save = controller.setRetainUploadedFiles(false);
      await pumpEventQueue();
      retention.writes.single.complete();
      await save;
      retention.reads.single.complete();
      await load;

      expect(controller.retainUploadedFiles, isFalse);
      expect(retention.stored, isFalse);
    });

    test('a refresh during a pending save reads the saved value', () async {
      final retention = _GatedRetentionSettings()..stored = true;
      final controller = buildController(retention);

      final save = controller.setRetainUploadedFiles(false);
      await pumpEventQueue();
      expect(retention.writes, hasLength(1));
      final load = controller.load();
      await pumpEventQueue();
      // The read waits for the pending write instead of seeing the old value.
      expect(retention.reads, isEmpty);
      retention.writes.single.complete();
      await save;
      await pumpEventQueue();
      retention.reads.single.complete();
      await load;

      expect(controller.retainUploadedFiles, isFalse);

      // The rollback baseline matches storage too: a failed save reverts to
      // the value that was actually written.
      final failing = expectLater(
        controller.setRetainUploadedFiles(true),
        throwsSettingSaveFailed,
      );
      await pumpEventQueue();
      retention.writes.last.completeError(StateError('write failed'));
      await failing;

      expect(retention.stored, isFalse);
      expect(controller.retainUploadedFiles, isFalse);
    });

    test('overlapping saves that both fail match what is stored', () async {
      final retention = _GatedRetentionSettings()..stored = true;
      final controller = buildController(retention);
      final load = controller.load();
      await pumpEventQueue();
      retention.reads.single.complete();
      await load;

      final first = controller.setRetainUploadedFiles(false);
      final second = controller.setRetainUploadedFiles(true);
      // Writes run one at a time, in order.
      await pumpEventQueue();
      expect(retention.writes, hasLength(1));
      retention.writes[0].completeError(StateError('write failed'));
      await pumpEventQueue();
      expect(retention.writes, hasLength(2));
      retention.writes[1].completeError(StateError('write failed'));
      await Future.wait([first, second]);

      expect(retention.stored, isTrue);
      expect(controller.retainUploadedFiles, isTrue);
    });

    test('a failed save after a successful one reverts to it', () async {
      final retention = _GatedRetentionSettings()..stored = true;
      final controller = buildController(retention);

      final first = controller.setRetainUploadedFiles(false);
      final second = expectLater(
        controller.setRetainUploadedFiles(true),
        throwsSettingSaveFailed,
      );
      await pumpEventQueue();
      retention.writes[0].complete();
      await pumpEventQueue();
      retention.writes[1].completeError(StateError('write failed'));
      await Future.wait([first, second]);

      expect(retention.stored, isFalse);
      expect(controller.retainUploadedFiles, isFalse);
    });
  });
}

/// Stores [count] records whose `createdAt` rises with their index.
Future<void> _seedRecords(LocalActivityRepository repository, int count) async {
  for (var i = 0; i < count; i++) {
    final at = DateTime.utc(2026, 6, 2, 10).add(Duration(minutes: i));
    await repository.upsert(
      LocalActivityRecord(
        id: 'record_${i.toString().padLeft(2, '0')}',
        activityType: ActivityType.run,
        startedAt: at,
        endedAt: at.add(const Duration(minutes: 30)),
        elapsedDurationSeconds: 1800,
        distanceMeters: 5000,
        pointCount: 40,
        activityFileName: 'record_$i.gpx',
        uploadStatus: LocalActivityUploadStatus.pending,
        createdAt: at,
        updatedAt: at,
      ),
    );
  }
}

/// Completes when the reload an event starts has ended.
Future<void> _untilLoaded(LocalActivityHistoryController controller) {
  final done = Completer<void>();
  var started = false;
  void check() {
    if (controller.isLoading) {
      started = true;
    } else if (started && !done.isCompleted) {
      done.complete();
    }
  }

  controller.addListener(check);
  return done.future.whenComplete(() => controller.removeListener(check));
}

Future<LocalActivityRecord> _createRecord(
  LocalActivityRepository repository, {
  required String id,
  ActivityFileFormat format = ActivityFileFormat.gpx,
  String contents = '<gpx />',
}) async {
  final fileName = await repository.writeActivityFile(
    id: id,
    format: format,
    contents: contents,
  );
  final record = LocalActivityRecord(
    id: id,
    activityType: ActivityType.run,
    startedAt: DateTime.utc(2026, 6, 2, 10),
    endedAt: DateTime.utc(2026, 6, 2, 10, 30),
    elapsedDurationSeconds: 1800,
    distanceMeters: 5000,
    averageSpeedMetersPerSecond: 2.7,
    pointCount: 40,
    activityFileName: fileName,
    uploadStatus: LocalActivityUploadStatus.pending,
    createdAt: DateTime.utc(2026, 6, 2, 10, 31),
    updatedAt: DateTime.utc(2026, 6, 2, 10, 31),
    connectionOrigin: 'https://example.test',
    connectionProfileId: 'profile-1',
  );
  await repository.upsert(record);
  return record;
}

LocalActivityRecord _recordWithGpx({
  required String id,
  required String activityFileName,
}) {
  return LocalActivityRecord(
    id: id,
    activityType: ActivityType.run,
    startedAt: DateTime.utc(2026, 6, 2, 10),
    endedAt: DateTime.utc(2026, 6, 2, 10, 30),
    elapsedDurationSeconds: 1800,
    distanceMeters: 5000,
    pointCount: 2,
    activityFileName: activityFileName,
    uploadStatus: LocalActivityUploadStatus.pending,
    createdAt: DateTime.utc(2026, 6, 2, 10, 31),
    updatedAt: DateTime.utc(2026, 6, 2, 10, 31),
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

class _FakeRetentionSettings extends ActivityRetentionSettingsRepository {
  _FakeRetentionSettings() : super(preferences: FakePreferencesStore());

  bool retainUploadedFiles = true;

  @override
  Future<bool> isRetainUploadedFilesEnabled() async => retainUploadedFiles;

  @override
  Future<void> setRetainUploadedFilesEnabled(bool enabled) async {
    retainUploadedFiles = enabled;
  }
}

class _ThrowingRetentionSettings extends ActivityRetentionSettingsRepository {
  _ThrowingRetentionSettings() : super(preferences: FakePreferencesStore());

  @override
  Future<bool> isRetainUploadedFilesEnabled() async {
    throw const AppException(AppErrorCode.secureStorageReadFailed);
  }

  @override
  Future<void> setRetainUploadedFilesEnabled(bool enabled) async {
    throw const AppException(AppErrorCode.secureStorageWriteFailed);
  }
}

/// Retention settings whose reads and writes finish only when a test
/// completes them, to reproduce overlapping loads and saves.
class _GatedRetentionSettings extends ActivityRetentionSettingsRepository {
  _GatedRetentionSettings() : super(preferences: FakePreferencesStore());

  bool stored = true;
  final List<Completer<void>> reads = [];
  final List<Completer<void>> writes = [];

  @override
  Future<bool> isRetainUploadedFilesEnabled() async {
    final value = stored;
    final gate = Completer<void>();
    reads.add(gate);
    await gate.future;
    return value;
  }

  @override
  Future<void> setRetainUploadedFilesEnabled(bool enabled) async {
    final gate = Completer<void>();
    writes.add(gate);
    await gate.future;
    stored = enabled;
  }
}

class _CapturingDiagnostics implements DiagnosticsRecorder {
  final List<String> events = [];

  @override
  void recordBreadcrumbSync(
    String event, {
    Map<String, Object?> details = const {},
  }) => events.add(event);

  @override
  void recordErrorSync(
    Object error,
    StackTrace stackTrace, {
    String source = DiagnosticsSources.uncaught,
  }) {}
}

class _UnreadableGpxRepository extends LocalActivityRepository {
  _UnreadableGpxRepository(Directory directory)
    : super(
        supportDirectoryProvider: () async => directory,
        store: createTestActivityStore(directory),
      );

  @override
  Future<bool> hasActivityFile(LocalActivityRecord record) async => true;

  @override
  Future<String> readActivityFileContents(LocalActivityRecord record) async =>
      throw const FileSystemException('unreadable');
}

class _UnreadableLapsRepository extends LocalActivityRepository {
  _UnreadableLapsRepository(Directory directory)
    : super(
        supportDirectoryProvider: () async => directory,
        store: createTestActivityStore(directory),
      );

  @override
  Future<List<RecordingLap>> getLaps(String id) async =>
      throw StateError('database is closed');
}

/// Repository over the seeded store whose page reads wait on [pending] once
/// [gated] is set, so a test decides the order they finish in.
class _GatedListRepository extends LocalActivityRepository {
  _GatedListRepository(Directory directory)
    : super(
        supportDirectoryProvider: () async => directory,
        store: createTestActivityStore(directory),
      );

  bool gated = false;
  final List<Completer<void>> pending = [];

  @override
  Future<List<LocalActivityRecord>> listPage({
    required int offset,
    required int limit,
    required ConnectionProfile? profile,
  }) async {
    if (gated) {
      final gate = Completer<void>();
      pending.add(gate);
      final page = await super.listPage(
        offset: offset,
        limit: limit,
        profile: profile,
      );
      await gate.future;
      return page;
    }
    return super.listPage(offset: offset, limit: limit, profile: profile);
  }
}

/// The account [_createRecord] binds its records to.
Future<ConnectionProfile?> _signedIn() async => const ConnectionProfile(
  id: 'profile-1',
  origin: 'https://example.test',
  kind: ConnectionKind.selfHosted,
);

/// Stands in for the app's connection-change signal.
class _AccountSignal extends ChangeNotifier {
  void emit() => notifyListeners();
}
