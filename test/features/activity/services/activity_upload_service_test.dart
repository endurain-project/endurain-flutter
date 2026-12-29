import 'dart:async';
import 'dart:io';

import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/constants/api_constants.dart';
import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/features/activity/services/uploaded_activity_metrics_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/fake_upload_job.dart';
import '../../../helpers/sqlite_local_activity_repository.dart';

void main() {
  group('ActivityUploadService', () {
    test('default Endurain config targets the upload contract', () {
      final config = ActivityUploadConfig.fromEndpoints(ApiEndpoints.defaults);

      expect(config.endpoint, ApiEndpoints.defaults.activityUploadEndpoint);
      expect(config.fieldName, ApiConstants.activityUploadFieldName);
      expect(config.isConfigured, isTrue);
    });

    test('fromEndpoints uses the config apiBasePath', () {
      const v2Config = AppConfig(apiBasePath: '/api/v2');
      final config = ActivityUploadConfig.fromEndpoints(
        const ApiEndpoints(v2Config),
      );

      expect(config.endpoint, '/api/v2/activities/upload');
      expect(config.fieldName, ApiConstants.activityUploadFieldName);
      expect(config.isConfigured, isTrue);
    });

    test('uploads GPX with configured endpoint and field', () async {
      String? endpoint;
      String? filePath;
      String? fieldName;
      final service = ActivityUploadService(
        fetchIngestionJob: succeededUploadJob,
        pollPolicy: immediatePollPolicy,
        config: const ActivityUploadConfig(
          endpoint: '/api/v1/activities/import/gpx',
          fieldName: 'file',
        ),
        uploadFile:
            (
              uploadEndpoint,
              uploadPath,
              uploadFieldName, {
              idempotencyKey,
              expectedOrigin,
              expectedProfileId,
            }) async {
              endpoint = uploadEndpoint;
              filePath = uploadPath;
              fieldName = uploadFieldName;
              return uploadResponse(202);
            },
      );

      await service.uploadActivityFile(
        const ActivityUploadRequest(filePath: '/tmp/activity.gpx'),
      );

      expect(endpoint, '/api/v1/activities/import/gpx');
      expect(filePath, '/tmp/activity.gpx');
      expect(fieldName, 'file');
    });

    test('forwards the idempotency key to the uploader', () async {
      String? capturedKey;
      final service = ActivityUploadService(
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
              capturedKey = idempotencyKey;
              return uploadResponse(202);
            },
      );

      await service.uploadActivityFile(
        const ActivityUploadRequest(
          filePath: '/tmp/activity.gpx',
          idempotencyKey: 'activity-123',
        ),
      );

      expect(capturedKey, 'activity-123');
    });

    test('blocks upload when the server contract is missing', () async {
      final service = ActivityUploadService();

      await expectLater(
        service.uploadActivityFile(
          const ActivityUploadRequest(filePath: '/tmp/activity.gpx'),
        ),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.activityUploadNotConfigured,
          ),
        ),
      );
    });

    test(
      'maps validation failures without raw server response details',
      () async {
        final service = _serviceReturningStatus(422);

        await expectLater(
          service.uploadActivityFile(_request()),
          throwsA(
            isA<AppException>()
                .having(
                  (exception) => exception.code,
                  'code',
                  AppErrorCode.activityUploadFailed,
                )
                .having(
                  (exception) => exception.details,
                  'details',
                  'HTTP 422',
                ),
          ),
        );
      },
    );

    test('maps network failures to upload failed', () async {
      final service = ActivityUploadService(
        config: const ActivityUploadConfig(
          endpoint: '/upload',
          fieldName: 'file',
        ),
        uploadFile: (
          _,
          _,
          _, {
          idempotencyKey,
          expectedOrigin,
          expectedProfileId,
        }) async => throw const FormatException('offline'),
      );

      await expectLater(
        service.uploadActivityFile(_request()),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.activityUploadFailed,
          ),
        ),
      );
    });
  });

  group('ActivityUploadService.performUploadAttempt', () {
    late Directory tempDir;
    late LocalActivityRepository repository;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('endurain_upload_svc_');
      repository = createTestLocalActivityRepository(tempDir);
    });

    tearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    test(
      'marks record uploaded and retains GPX by default on success',
      () async {
        final record = await _createRecord(repository, id: 'svc_success');
        final now = DateTime.utc(2026, 6, 8, 10, 0);
        final service = _serviceReturningStatus(202);

        final result = await service.performUploadAttempt(
          record: record,
          repository: repository,
          now: () => now,
        );

        expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
        expect(result.uploadedAt, now);
        expect(result.lastUploadErrorCode, isNull);
        expect(await repository.hasActivityFile(result), isTrue);
      },
    );

    test('hands the TCX file of a TCX record to the uploader', () async {
      final record = await _createRecord(
        repository,
        id: 'svc_tcx',
        format: ActivityFileFormat.tcx,
        contents: '<TrainingCenterDatabase />',
      );
      String? uploadedPath;
      final service = ActivityUploadService(
        fetchIngestionJob: succeededUploadJob,
        pollPolicy: immediatePollPolicy,
        config: const ActivityUploadConfig(
          endpoint: '/upload',
          fieldName: 'file',
        ),
        activeConnectionProfile: () async => const ConnectionProfile(
          id: 'profile-1',
          origin: 'https://example.test',
          kind: ConnectionKind.selfHosted,
        ),
        uploadFile:
            (
              _,
              path,
              _, {
              idempotencyKey,
              expectedOrigin,
              expectedProfileId,
            }) async {
              uploadedPath = path;
              return uploadResponse(202);
            },
      );

      final result = await service.performUploadAttempt(
        record: record,
        repository: repository,
      );

      expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(uploadedPath, endsWith('svc_tcx.tcx'));
      expect(
        File(uploadedPath!).readAsStringSync(),
        '<TrainingCenterDatabase />',
      );
    });

    test(
      'originless record is claimed for the active profile and uploaded',
      () async {
        final record = await _createRecord(
          repository,
          id: 'svc_claim',
          connectionOrigin: null,
          connectionProfileId: null,
        );
        String? uploadedOrigin;
        final service = ActivityUploadService(
          fetchIngestionJob: succeededUploadJob,
          pollPolicy: immediatePollPolicy,
          config: const ActivityUploadConfig(
            endpoint: '/upload',
            fieldName: 'file',
          ),
          activeConnectionProfile: () async => const ConnectionProfile(
            id: 'profile-1',
            origin: 'https://endurain.example',
            kind: ConnectionKind.selfHosted,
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
                uploadedOrigin = expectedOrigin;
                return uploadResponse(202);
              },
        );

        final result = await service.performUploadAttempt(
          record: record,
          repository: repository,
        );

        expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
        expect(result.connectionOrigin, 'https://endurain.example');
        expect(result.connectionProfileId, 'profile-1');
        expect(uploadedOrigin, 'https://endurain.example');
      },
    );

    test('claiming leaves other guest records unassigned', () async {
      final record = await _createRecord(
        repository,
        id: 'svc_claim_selected',
        connectionOrigin: null,
        connectionProfileId: null,
      );
      await _createRecord(
        repository,
        id: 'svc_claim_other',
        connectionOrigin: null,
        connectionProfileId: null,
      );
      final service = ActivityUploadService(
        config: const ActivityUploadConfig(
          endpoint: '/upload',
          fieldName: 'file',
        ),
        activeConnectionProfile: () async => const ConnectionProfile(
          id: 'profile-1',
          origin: 'https://endurain.example',
          kind: ConnectionKind.selfHosted,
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
              // A `401` that survives the session refresh.
              throw const AppException(AppErrorCode.sessionExpired);
            },
      );

      await expectLater(
        service.performUploadAttempt(record: record, repository: repository),
        throwsA(isA<AppException>()),
      );

      final other = await repository.get('svc_claim_other');
      expect(other?.connectionOrigin, isNull);
      expect(other?.connectionProfileId, isNull);
    });

    test('originless guest record never reaches the uploader', () async {
      final record = await _createRecord(
        repository,
        id: 'svc_guest',
        connectionOrigin: null,
      );
      var uploadCalls = 0;
      final service = ActivityUploadService(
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
              uploadCalls++;
              return uploadResponse(202);
            },
      );

      await expectLater(
        service.performUploadAttempt(record: record, repository: repository),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.notAuthenticated,
          ),
        ),
      );
      expect(uploadCalls, 0);
    });

    test('half-assigned record is not claimed and never uploads', () async {
      final record = await _createRecord(
        repository,
        id: 'svc_half_assigned',
        connectionOrigin: null,
      );
      var uploadCalls = 0;
      final service = ActivityUploadService(
        fetchIngestionJob: succeededUploadJob,
        pollPolicy: immediatePollPolicy,
        config: const ActivityUploadConfig(
          endpoint: '/upload',
          fieldName: 'file',
        ),
        activeConnectionProfile: () async => const ConnectionProfile(
          id: 'profile-1',
          origin: 'https://endurain.example',
          kind: ConnectionKind.selfHosted,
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
              uploadCalls++;
              return uploadResponse(202);
            },
      );

      await expectLater(
        service.performUploadAttempt(record: record, repository: repository),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.notAuthenticated,
          ),
        ),
      );
      expect(uploadCalls, 0);
      final stored = await repository.get(record.id);
      expect(stored?.connectionOrigin, isNull);
    });

    test('concurrent attempts for one record share one upload', () async {
      final record = await _createRecord(repository, id: 'svc_single_flight');
      final started = Completer<void>();
      final finish = Completer<void>();
      var uploadCalls = 0;
      final service = ActivityUploadService(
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
              uploadCalls++;
              if (!started.isCompleted) {
                started.complete();
              }
              await finish.future;
              return uploadResponse(202);
            },
      );

      final first = service.performUploadAttempt(
        record: record,
        repository: repository,
      );
      await started.future;
      final second = service.performUploadAttempt(
        record: record,
        repository: repository,
      );
      finish.complete();

      final results = await Future.wait([first, second]);
      expect(uploadCalls, 1);
      expect(
        results.map((record) => record.uploadStatus),
        everyElement(LocalActivityUploadStatus.uploaded),
      );
    });

    test(
      'does not recreate a record deleted while its upload is in flight',
      () async {
        final record = await _createRecord(repository, id: 'svc_deleted');
        final uploadStarted = Completer<void>();
        final releaseUpload = Completer<void>();
        final service = ActivityUploadService(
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
                uploadStarted.complete();
                await releaseUpload.future;
                return uploadResponse(202);
              },
        );

        final attempt = service.performUploadAttempt(
          record: record,
          repository: repository,
        );
        await uploadStarted.future;
        await repository.delete(record.id);
        releaseUpload.complete();

        await expectLater(
          attempt,
          throwsA(
            isA<AppException>().having(
              (error) => error.code,
              'code',
              AppErrorCode.activityLocalActivityNotFound,
            ),
          ),
        );
        expect(await repository.get(record.id), isNull);
      },
    );

    test('stale pending snapshot does not downgrade uploaded state', () async {
      final stale = await _createRecord(repository, id: 'svc_stale');
      final uploaded = stale.copyWith(
        uploadStatus: LocalActivityUploadStatus.uploaded,
        uploadedAt: DateTime.utc(2026, 6, 8),
      );
      await repository.upsert(uploaded);
      await repository.deleteActivityFile(uploaded);
      var uploadCalls = 0;
      final service = ActivityUploadService(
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
              uploadCalls++;
              return uploadResponse(202);
            },
      );

      final result = await service.performUploadAttempt(
        record: stale,
        repository: repository,
      );

      expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(uploadCalls, 0);
      expect(
        (await repository.get(stale.id))?.uploadStatus,
        LocalActivityUploadStatus.uploaded,
      );
    });

    for (final readFails in [false, true]) {
      test('${readFails ? 'keeps its own' : "stores the server's"} metrics '
          'once the record is uploaded', () async {
        final record = await _createRecord(repository, id: 'svc_metrics');
        LocalActivityUploadStatus? statusAtRead;
        final service = ActivityUploadService(
          config: const ActivityUploadConfig(
            endpoint: '/upload',
            fieldName: 'file',
          ),
          pollPolicy: IngestionPollPolicy(delay: (_, _) async {}),
          uploadFile: (
            _,
            _,
            _, {
            idempotencyKey,
            expectedOrigin,
            expectedProfileId,
          }) async => http.Response('{"id": "job-1"}', 202),
          fetchIngestionJob:
              (endpoint, {expectedOrigin, expectedProfileId}) async => (
                job: <String, dynamic>{
                  'status': 'succeeded',
                  'activity_ids': ['server-1'],
                },
                retryAfter: null,
              ),
          uploadedMetrics: UploadedActivityMetricsService(
            fetchActivity:
                (activityId, {expectedOrigin, expectedProfileId}) async {
                  expect(activityId, 'server-1');
                  statusAtRead = (await repository.get(record.id))
                      ?.uploadStatus;
                  if (readFails) {
                    throw const AppException(AppErrorCode.networkUnavailable);
                  }
                  return {'distance': 4990, 'total_elapsed_time': 1795.0};
                },
          ),
        );

        final uploaded = await service.performUploadAttempt(
          record: record,
          repository: repository,
        );

        // Saved first, so the upload is never repeated for its metrics.
        expect(statusAtRead, LocalActivityUploadStatus.uploaded);
        for (final result in [uploaded, (await repository.get(record.id))!]) {
          expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
          expect(result.distanceMeters, readFails ? 5000 : 4990);
        }
      });
    }

    test('keeps record uploaded when post-upload GPX cleanup fails', () async {
      final cleanupThrowingRepository = _DeleteGpxThrowingRepository(tempDir);
      final record = await _createRecord(
        cleanupThrowingRepository,
        id: 'svc_cleanup_failed',
      );
      final service = _serviceReturningStatus(202);

      final result = await service.performUploadAttempt(
        record: record,
        repository: cleanupThrowingRepository,
        retentionRepository: const _FakeRetentionSettings(enabled: false),
      );

      expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(result.lastUploadErrorCode, AppErrorCode.activityGpxCleanupFailed);
      expect(await cleanupThrowingRepository.hasActivityFile(result), isTrue);

      final persisted = await cleanupThrowingRepository.get(record.id);
      expect(persisted!.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(
        persisted.lastUploadErrorCode,
        AppErrorCode.activityGpxCleanupFailed,
      );
      expect(persisted.fileCleanupPending, isTrue);
    });

    test('retries uploaded GPX cleanup without uploading again', () async {
      final record = await _createRecord(repository, id: 'svc_cleanup_retry');
      var uploads = 0;
      final service = ActivityUploadService(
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
              uploads++;
              return uploadResponse(202);
            },
      );
      const retained = _FakeRetentionSettings(enabled: true);
      final first = await service.performUploadAttempt(
        record: record,
        repository: repository,
        retentionRepository: retained,
      );
      await repository.upsert(first.copyWith(fileCleanupPending: true));

      final result = await service.performUploadAttempt(
        record: first,
        repository: repository,
        retentionRepository: const _FakeRetentionSettings(enabled: false),
      );

      expect(uploads, 1);
      expect(result.fileCleanupPending, isFalse);
      expect(await repository.hasActivityFile(result), isFalse);
    });

    test(
      'keeps the GPX of an uploaded record while it is still needed',
      () async {
        final record = await _createRecord(repository, id: 'svc_gpx_needed');
        final needed = {record.id};
        final service = _serviceReturningStatus(
          202,
          isFileStillNeeded: (id) async => needed.contains(id),
        );
        const deleting = _FakeRetentionSettings(enabled: false);

        final uploaded = await service.performUploadAttempt(
          record: record,
          repository: repository,
          retentionRepository: deleting,
        );

        expect(uploaded.uploadStatus, LocalActivityUploadStatus.uploaded);
        expect(uploaded.fileCleanupPending, isTrue);
        expect(uploaded.lastUploadErrorCode, isNull);
        expect(await repository.hasActivityFile(uploaded), isTrue);

        needed.clear();
        final cleaned = await service.performUploadAttempt(
          record: uploaded,
          repository: repository,
          retentionRepository: deleting,
        );

        expect(cleaned.fileCleanupPending, isFalse);
        expect(await repository.hasActivityFile(cleaned), isFalse);
      },
    );

    test('keeps the file when a login page answers the upload', () async {
      final record = await _createRecord(repository, id: 'svc_login_page');
      const deleting = _FakeRetentionSettings(enabled: false);

      await expectLater(
        _serviceReturningStatus(200).performUploadAttempt(
          record: record,
          repository: repository,
          retentionRepository: deleting,
        ),
        throwsA(isA<AppException>()),
      );

      final failed = (await repository.get(record.id))!;
      expect(failed.uploadStatus, LocalActivityUploadStatus.failed);
      expect(failed.autoRetryEligible, isTrue);
      expect(failed.nextUploadAttemptAt, isNotNull);
      expect(await repository.hasActivityFile(failed), isTrue);

      // Past the login page the same record uploads.
      final uploaded = await _serviceReturningStatus(202).performUploadAttempt(
        record: failed,
        repository: repository,
        retentionRepository: deleting,
      );
      expect(uploaded.uploadStatus, LocalActivityUploadStatus.uploaded);
    });

    test('marks record failed and rethrows on upload error', () async {
      final record = await _createRecord(repository, id: 'svc_fail');
      final service = _serviceReturningStatus(500);

      await expectLater(
        service.performUploadAttempt(record: record, repository: repository),
        throwsA(isA<AppException>()),
      );

      final persisted = await repository.get(record.id);
      expect(persisted!.uploadStatus, LocalActivityUploadStatus.failed);
      expect(persisted.lastUploadErrorCode, AppErrorCode.activityUploadFailed);
      expect(persisted.autoRetryEligible, isTrue);
    });

    test(
      'unreadable secure storage is transient, not a permanent failure',
      () async {
        final record = await _createRecord(repository, id: 'svc_storage_read');
        final service = ActivityUploadService(
          config: const ActivityUploadConfig(
            endpoint: '/upload',
            fieldName: 'file',
          ),
          uploadFile:
              (_, _, _, {idempotencyKey, expectedOrigin, expectedProfileId}) {
                throw const AppException(AppErrorCode.secureStorageReadFailed);
              },
        );

        await expectLater(
          service.performUploadAttempt(record: record, repository: repository),
          throwsA(isA<AppException>()),
        );

        final persisted = await repository.get(record.id);
        expect(persisted!.uploadStatus, LocalActivityUploadStatus.failed);
        expect(
          persisted.lastUploadErrorCode,
          AppErrorCode.secureStorageReadFailed,
        );
        expect(persisted.autoRetryEligible, isTrue);
      },
    );

    test(
      'throws activityUploadNotConfigured when service is not configured',
      () async {
        final record = await _createRecord(
          repository,
          id: 'svc_not_configured',
        );
        final service = ActivityUploadService(); // no config

        await expectLater(
          service.performUploadAttempt(record: record, repository: repository),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              AppErrorCode.activityUploadNotConfigured,
            ),
          ),
        );

        final persisted = await repository.get(record.id);
        expect(persisted!.uploadStatus, LocalActivityUploadStatus.failed);
        expect(persisted.autoRetryEligible, isFalse);
      },
    );

    test('5xx is retried and succeeds on second attempt', () async {
      final record = await _createRecord(repository, id: 'svc_retry_5xx');
      final service = _serviceWithResponses([500, 202]);

      final result = await service.performUploadAttempt(
        record: record,
        repository: repository,
      );

      expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
    });

    test('uses the record id as the idempotency key', () async {
      final record = await _createRecord(repository, id: 'svc_idem');
      final keys = <String?>[];
      final service = ActivityUploadService(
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
              keys.add(idempotencyKey);
              return uploadResponse(202);
            },
      );

      await service.performUploadAttempt(
        record: record,
        repository: repository,
      );

      expect(keys, ['svc_idem']);
    });

    test('sends the same app of an import on every retry', () async {
      final record = (await _createRecord(repository, id: 'svc_origin'))
          .copyWith(
            originApp: 'com.example.run',
            originName: 'Løb & Cykling + mere',
          );
      await repository.upsert(record);
      final endpoints = <String>[];
      ActivityUploadService service(int status) => ActivityUploadService(
        fetchIngestionJob: succeededUploadJob,
        pollPolicy: immediatePollPolicy,
        config: const ActivityUploadConfig(
          endpoint: '/upload',
          fieldName: 'file',
        ),
        uploadFile:
            (
              endpoint,
              _,
              _, {
              idempotencyKey,
              expectedOrigin,
              expectedProfileId,
            }) async {
              endpoints.add(endpoint);
              return uploadResponse(status);
            },
      );

      await expectLater(
        service(503)
            .performUploadAttempt(record: record, repository: repository),
        throwsA(isA<AppException>()),
      );
      // The next attempt reads the record back, as after an app restart.
      await service(202).performUploadAttempt(
        record: (await repository.get(record.id))!,
        repository: repository,
      );

      expect(endpoints, hasLength(2));
      expect(endpoints.toSet(), hasLength(1));
      final url = Uri.parse('https://example.test${endpoints.first}');
      expect(url.path, '/upload');
      expect(url.queryParameters, {
        'origin_app': 'com.example.run',
        'origin_name': 'Løb & Cykling + mere',
      });
    });

    test('sends no app for an activity recorded in Endurain', () async {
      final record = await _createRecord(repository, id: 'svc_no_origin');
      final endpoints = <String>[];
      final service = ActivityUploadService(
        fetchIngestionJob: succeededUploadJob,
        pollPolicy: immediatePollPolicy,
        config: const ActivityUploadConfig(
          endpoint: '/upload',
          fieldName: 'file',
        ),
        uploadFile:
            (
              endpoint,
              _,
              _, {
              idempotencyKey,
              expectedOrigin,
              expectedProfileId,
            }) async {
              endpoints.add(endpoint);
              return uploadResponse(202);
            },
      );

      await service.performUploadAttempt(
        record: record,
        repository: repository,
      );

      expect(endpoints, ['/upload']);
    });

    test('5xx is not retried when maxAttempts is 1 (default)', () async {
      final record = await _createRecord(repository, id: 'svc_no_retry');
      final service = _serviceReturningStatus(500); // default: maxAttempts=1

      await expectLater(
        service.performUploadAttempt(record: record, repository: repository),
        throwsA(isA<AppException>()),
      );

      final persisted = await repository.get(record.id);
      expect(persisted!.uploadStatus, LocalActivityUploadStatus.failed);
      expect(persisted.autoRetryEligible, isTrue);
    });

    test('4xx is not retried even when maxAttempts > 1', () async {
      final record = await _createRecord(repository, id: 'svc_no_retry_4xx');
      // maxAttempts=3 but the 422 should not be retried
      final service = _serviceWithResponses([422, 202, 202]);

      await expectLater(
        service.performUploadAttempt(record: record, repository: repository),
        throwsA(
          isA<AppException>()
              .having((e) => e.details, 'details', 'HTTP 422')
              .having((e) => e.statusCode, 'statusCode', 422),
        ),
      );

      final persisted = await repository.get(record.id);
      expect(persisted!.uploadStatus, LocalActivityUploadStatus.failed);
      expect(persisted.autoRetryEligible, isFalse);
    });

    group('Retry-After', () {
      Future<List<Duration>> waitsFor(
        List<(int, Map<String, String>)> responses, {
        String id = 'svc_retry_after',
        Duration retryDelay = const Duration(seconds: 2),
        Duration maxRetryAfter = const Duration(seconds: 60),
      }) async {
        final record = await _createRecord(repository, id: id);
        final waits = <Duration>[];
        var call = 0;
        final service = ActivityUploadService(
          fetchIngestionJob: succeededUploadJob,
          pollPolicy: immediatePollPolicy,
          config: const ActivityUploadConfig(
            endpoint: '/upload',
            fieldName: 'file',
          ),
          retryPolicy: ActivityUploadRetryPolicy(
            maxAttempts: responses.length,
            retryDelay: retryDelay,
            maxRetryAfter: maxRetryAfter,
            delay: (_, wait) async => waits.add(wait),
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
                final (status, headers) = responses[call++];
                return uploadResponse(status, headers: headers);
              },
        );
        final result = await service.performUploadAttempt(
          record: record,
          repository: repository,
        );
        expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
        return waits;
      }

      for (final status in [408, 429, 503]) {
        test('HTTP $status waits the server Retry-After', () async {
          final waits = await waitsFor([
            (status, {ApiConstants.retryAfterHeader: '30'}),
            (202, const {}),
          ], id: 'svc_retry_after_$status');

          expect(waits, [const Duration(seconds: 30)]);
        });
      }

      test('without Retry-After waits the policy delay', () async {
        final waits = await waitsFor([
          (429, const {}),
          (503, const {}),
          (202, const {}),
        ]);

        expect(waits, [const Duration(seconds: 2), const Duration(seconds: 2)]);
      });

      test('a Retry-After shorter than the policy delay is ignored', () async {
        final waits = await waitsFor([
          (429, {ApiConstants.retryAfterHeader: '1'}),
          (202, const {}),
        ], retryDelay: const Duration(seconds: 5));

        expect(waits, [const Duration(seconds: 5)]);
      });

      test('a malformed Retry-After falls back to the policy delay', () async {
        final waits = await waitsFor([
          (429, {ApiConstants.retryAfterHeader: 'soon'}),
          (202, const {}),
        ]);

        expect(waits, [const Duration(seconds: 2)]);
      });

      test('a Retry-After at the limit is still waited', () async {
        final waits = await waitsFor([
          (503, {ApiConstants.retryAfterHeader: '120'}),
          (202, const {}),
        ], maxRetryAfter: const Duration(seconds: 120));

        expect(waits, [const Duration(seconds: 120)]);
      });

      test('a 409 for an upload still in flight is retried at once', () async {
        final record = await _createRecord(repository, id: 'svc_in_flight');
        final waits = <Duration>[];
        final keys = <String?>[];
        final service = ActivityUploadService(
          fetchIngestionJob: succeededUploadJob,
          pollPolicy: immediatePollPolicy,
          config: const ActivityUploadConfig(
            endpoint: '/upload',
            fieldName: 'file',
          ),
          retryPolicy: ActivityUploadRetryPolicy(
            maxAttempts: 3,
            delay: (_, wait) async => waits.add(wait),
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
                keys.add(idempotencyKey);
                if (keys.length == 1) {
                  // The server is still serving an earlier request with this
                  // key, for example one sent before the app was killed.
                  return http.Response(
                    '{"type":"urn:endurain:error:idempotency-key-in-flight"}',
                    409,
                    headers: {ApiConstants.retryAfterHeader: '1'},
                  );
                }
                return uploadResponse(202);
              },
        );

        final result = await service.performUploadAttempt(
          record: record,
          repository: repository,
        );

        expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
        expect(keys, hasLength(2));
        expect(keys.toSet(), hasLength(1));
        // The 1 s the server asks for is under the policy delay.
        expect(waits, [const Duration(seconds: 2)]);
      });

      test('a long Retry-After defers the retry to the next drain', () async {
        final record = await _createRecord(repository, id: 'svc_long_wait');
        final waits = <Duration>[];
        var calls = 0;
        final service = ActivityUploadService(
          config: const ActivityUploadConfig(
            endpoint: '/upload',
            fieldName: 'file',
          ),
          retryPolicy: ActivityUploadRetryPolicy(
            maxAttempts: 3,
            delay: (_, wait) async => waits.add(wait),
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
                calls++;
                return http.Response(
                  '',
                  429,
                  headers: {ApiConstants.retryAfterHeader: '86400'},
                );
              },
        );

        await expectLater(
          service.performUploadAttempt(record: record, repository: repository),
          throwsA(isA<AppException>()),
        );

        expect(calls, 1);
        expect(waits, isEmpty);
        final stored = await repository.get(record.id);
        expect(stored!.uploadStatus, LocalActivityUploadStatus.failed);
        expect(stored.autoRetryEligible, isTrue);
      });

      test('only the latest failure paces the next attempt', () async {
        final waits = await waitsFor([
          (429, {ApiConstants.retryAfterHeader: '30'}),
          (500, const {}),
          (202, const {}),
        ]);

        expect(waits, [
          const Duration(seconds: 30),
          const Duration(seconds: 2),
        ]);
      });

      test('uploadActivityFile carries Retry-After on the exception', () async {
        final service = ActivityUploadService(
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
              }) async => http.Response(
                '',
                429,
                headers: {ApiConstants.retryAfterHeader: '42'},
              ),
        );

        await expectLater(
          service.uploadActivityFile(_request()),
          throwsA(
            isA<AppException>()
                .having((e) => e.details, 'details', 'HTTP 429')
                .having((e) => e.statusCode, 'statusCode', 429)
                .having(
                  (e) => e.retryAfter,
                  'retryAfter',
                  const Duration(seconds: 42),
                ),
          ),
        );
      });

      test('a permanent failure ignores Retry-After', () async {
        final service = ActivityUploadService(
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
              }) async => http.Response(
                '',
                422,
                headers: {ApiConstants.retryAfterHeader: '42'},
              ),
        );

        await expectLater(
          service.uploadActivityFile(_request()),
          throwsA(
            isA<AppException>().having(
              (e) => e.retryAfter,
              'retryAfter',
              isNull,
            ),
          ),
        );
      });
    });

    test('ActivityUploadRetryPolicy.waitFor bounds the server wait', () {
      const policy = ActivityUploadRetryPolicy(
        retryDelay: Duration(seconds: 2),
        maxRetryAfter: Duration(minutes: 5),
      );

      expect(policy.waitFor(null), const Duration(seconds: 2));
      expect(policy.waitFor(Duration.zero), const Duration(seconds: 2));
      expect(
        policy.waitFor(const Duration(seconds: 90)),
        const Duration(seconds: 90),
      );
      expect(
        policy.waitFor(const Duration(minutes: 5)),
        const Duration(minutes: 5),
      );
      expect(policy.waitFor(const Duration(hours: 1)), isNull);
    });

    for (final status in [408, 429]) {
      test('HTTP $status is transient and retried', () async {
        final record = await _createRecord(repository, id: 'svc_retry_$status');
        final service = _serviceWithResponses([status, 202]);

        final result = await service.performUploadAttempt(
          record: record,
          repository: repository,
        );

        expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
      });

      test('HTTP $status keeps the record auto-retry eligible', () async {
        final record = await _createRecord(
          repository,
          id: 'svc_eligible_$status',
        );
        final service = _serviceReturningStatus(status);

        await expectLater(
          service.performUploadAttempt(record: record, repository: repository),
          throwsA(isA<AppException>()),
        );

        final persisted = await repository.get(record.id);
        expect(persisted!.uploadStatus, LocalActivityUploadStatus.failed);
        expect(persisted.autoRetryEligible, isTrue);
      });
    }

    test('an expired session is not retried', () async {
      final record = await _createRecord(repository, id: 'svc_no_retry_401');
      final service = ActivityUploadService(
        config: const ActivityUploadConfig(
          endpoint: '/upload',
          fieldName: 'file',
        ),
        retryPolicy: ActivityUploadRetryPolicy(
          maxAttempts: 3,
          delay: (_, _) async {},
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
              // A `401` that survives the session refresh.
              throw const AppException(AppErrorCode.sessionExpired);
            },
      );

      await expectLater(
        service.performUploadAttempt(record: record, repository: repository),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.sessionExpired,
          ),
        ),
      );

      final persisted = await repository.get(record.id);
      expect(persisted!.uploadStatus, LocalActivityUploadStatus.failed);
      // Signing in again resolves it, so the next drain retries the record.
      expect(persisted.autoRetryEligible, isTrue);
    });

    test('an older server holds the upload until it is updated', () async {
      final record = await _createRecord(repository, id: 'svc_old_server');
      final service = ActivityUploadService(
        config: const ActivityUploadConfig(
          endpoint: '/upload',
          fieldName: 'file',
        ),
        retryPolicy: ActivityUploadRetryPolicy(
          maxAttempts: 3,
          delay: (_, _) async => fail('An older server is not retried.'),
        ),
        ensureServerSupported: () async => throw const AppException(
          AppErrorCode.serverVersionUnsupported,
          details: '0.21.0',
        ),
        uploadFile: (
          _,
          _,
          _, {
          idempotencyKey,
          expectedOrigin,
          expectedProfileId,
        }) async => fail('Nothing is sent to an older server.'),
      );

      await expectLater(
        service.performUploadAttempt(record: record, repository: repository),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.serverVersionUnsupported,
          ),
        ),
      );

      final persisted = await repository.get(record.id);
      expect(persisted!.uploadStatus, LocalActivityUploadStatus.failed);
      expect(
        persisted.lastUploadErrorCode,
        AppErrorCode.serverVersionUnsupported,
      );
      // Updating the server resolves it, so the drain after the update
      // uploads the record at once, with no backoff to wait out.
      expect(persisted.autoRetryEligible, isTrue);
      expect(persisted.nextUploadAttemptAt, isNull);
      expect(persisted.uploadAttemptCount, 0);
    });

    test('blocksEveryUpload recognizes a lost session or older server', () {
      for (final code in [
        AppErrorCode.sessionExpired,
        AppErrorCode.notAuthenticated,
        AppErrorCode.serverVersionUnsupported,
      ]) {
        expect(
          ActivityUploadFailures.blocksEveryUpload(AppException(code)),
          isTrue,
          reason: code.name,
        );
      }
      expect(
        ActivityUploadFailures.blocksEveryUpload(
          const AppException(AppErrorCode.transientAuthUnavailable),
        ),
        isFalse,
      );
      expect(
        ActivityUploadFailures.blocksEveryUpload(StateError('x')),
        isFalse,
      );
    });

    test('unexpected non-IO error fails fast without retrying', () async {
      final throwingRepo = _ReadPathThrowingRepository(tempDir);
      final record = await _createRecord(throwingRepo, id: 'svc_bug');
      var delayCalls = 0;
      final service = ActivityUploadService(
        fetchIngestionJob: succeededUploadJob,
        pollPolicy: immediatePollPolicy,
        config: const ActivityUploadConfig(
          endpoint: '/upload',
          fieldName: 'file',
        ),
        retryPolicy: ActivityUploadRetryPolicy(
          maxAttempts: 3,
          delay: (_, _) async => delayCalls++,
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
              return uploadResponse(202);
            },
      );

      await expectLater(
        service.performUploadAttempt(record: record, repository: throwingRepo),
        throwsA(isA<StateError>()),
      );

      // A programming bug (StateError) is not a transient I/O failure, so it
      // must not consume the retry budget.
      expect(delayCalls, 0);
      final persisted = await throwingRepo.get(record.id);
      expect(persisted!.uploadStatus, LocalActivityUploadStatus.failed);
    });
  });
}

class _ReadPathThrowingRepository extends LocalActivityRepository {
  _ReadPathThrowingRepository(Directory dir)
    : super(
        supportDirectoryProvider: () async => dir,
        store: createTestActivityStore(dir),
      );

  @override
  Future<String> readActivityFilePath(LocalActivityRecord record) {
    throw StateError('unexpected bug');
  }
}

class _DeleteGpxThrowingRepository extends LocalActivityRepository {
  _DeleteGpxThrowingRepository(Directory dir)
    : super(
        supportDirectoryProvider: () async => dir,
        store: createTestActivityStore(dir),
      );

  @override
  Future<void> deleteActivityFile(LocalActivityRecord record) {
    throw const AppException(AppErrorCode.activityLocalDeleteFailed);
  }
}

class _FakeRetentionSettings implements ActivityRetentionSettingsRepository {
  const _FakeRetentionSettings({required this.enabled});

  final bool enabled;

  @override
  Future<bool> isRetainUploadedFilesEnabled() async => enabled;

  @override
  Future<void> setRetainUploadedFilesEnabled(bool enabled) async {}
}

ActivityUploadService _serviceReturningStatus(
  int statusCode, {
  Future<bool> Function(String recordId)? isFileStillNeeded,
}) {
  return ActivityUploadService(
    fetchIngestionJob: succeededUploadJob,
    pollPolicy: immediatePollPolicy,
    config: const ActivityUploadConfig(endpoint: '/upload', fieldName: 'file'),
    isFileStillNeeded: isFileStillNeeded,
    uploadFile:
        (_, _, _, {idempotencyKey, expectedOrigin, expectedProfileId}) async {
          return uploadResponse(statusCode);
        },
  );
}

ActivityUploadService _serviceWithResponses(List<int> statusCodes) {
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

ActivityUploadRequest _request() {
  return const ActivityUploadRequest(filePath: '/tmp/activity.gpx');
}

Future<LocalActivityRecord> _createRecord(
  LocalActivityRepository repository, {
  required String id,
  String? connectionOrigin = 'https://example.test',
  String? connectionProfileId = 'profile-1',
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
    pointCount: 40,
    activityFileName: fileName,
    uploadStatus: LocalActivityUploadStatus.pending,
    createdAt: DateTime.utc(2026, 6, 2, 10, 31),
    updatedAt: DateTime.utc(2026, 6, 2, 10, 31),
    connectionOrigin: connectionOrigin,
    connectionProfileId: connectionProfileId,
  );
  await repository.upsert(record);
  return record;
}
