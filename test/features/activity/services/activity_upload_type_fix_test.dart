import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_upload_file.dart';
import 'package:endurain/features/activity/services/activity_upload_queue.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/features/activity/services/uploaded_activity_metrics_service.dart';
import 'package:endurain/features/activity/services/uploaded_activity_type_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/sqlite_local_activity_repository.dart';

/// A TCX walk or hike is written as TCX "other", which the server stores as a
/// workout; the upload then sets the type the user recorded.
void main() {
  late Directory directory;
  late LocalActivityRepository repository;
  late _FakeServer server;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('upload_type_fix_');
    repository = createTestLocalActivityRepository(directory);
    server = _FakeServer();
  });

  tearDown(() => directory.delete(recursive: true));

  Future<LocalActivityRecord> pendingRecord(
    ActivityType type, {
    ActivityFileFormat format = ActivityFileFormat.tcx,
    String id = 'activity_1',
    String? profileId = 'profile-1',
    String contents = '<file />',
    List<RecordingLap> laps = const [],
  }) async {
    final record = LocalActivityRecord(
      id: id,
      activityType: type,
      startedAt: DateTime.utc(2026, 6, 2, 10),
      endedAt: DateTime.utc(2026, 6, 2, 10, 30),
      elapsedDurationSeconds: 1800,
      distanceMeters: 0,
      pointCount: 0,
      activityFileName: await repository.writeActivityFile(
        id: id,
        format: format,
        contents: contents,
      ),
      uploadStatus: LocalActivityUploadStatus.pending,
      createdAt: DateTime.utc(2026, 6, 2, 10, 31),
      updatedAt: DateTime.utc(2026, 6, 2, 10, 31),
      connectionOrigin: 'https://example.test',
      connectionProfileId: profileId,
    );
    await repository.upsertWithLaps(record, laps);
    return record;
  }

  Future<LocalActivityRecord> upload(LocalActivityRecord record) => server
      .service()
      .performUploadAttempt(record: record, repository: repository);

  group('after an upload', () {
    group('of a GPX recording with laps', () {
      late Directory temporary;

      setUp(() async {
        temporary = await Directory.systemTemp.createTemp('upload_laps_');
        server.uploadFiles = ActivityUploadFiles(
          temporaryDirectoryProvider: () async => temporary,
        );
      });

      tearDown(() => temporary.delete(recursive: true));

      final start = DateTime.utc(2026, 6, 2, 10);
      final gpx = buildGpxDocument(
        name: 'walk',
        type: 'walk',
        segments: [
          [
            GpxTrackPoint(latitude: 41, longitude: -8.6, time: start),
            GpxTrackPoint(
              latitude: 41.01,
              longitude: -8.6,
              time: start.add(const Duration(minutes: 20)),
            ),
          ],
        ],
      );
      final laps = [
        RecordingLap(
          number: 1,
          startedAt: start,
          durationSeconds: 600,
          distanceMeters: 500,
        ),
        RecordingLap(
          number: 2,
          startedAt: start.add(const Duration(minutes: 10)),
          durationSeconds: 1200,
          distanceMeters: 612,
        ),
      ];

      test('sends a TCX with the laps and sets the type of a walk', () async {
        final record = await pendingRecord(
          ActivityType.walk,
          format: ActivityFileFormat.gpx,
          contents: gpx,
          laps: laps,
        );

        final result = await upload(record);

        expect(server.uploadedPaths, [endsWith('activity_1.tcx')]);
        expect(
          '<Lap '.allMatches(server.uploadedDocuments.single),
          hasLength(2),
        );
        expect(File(server.uploadedPaths.single).existsSync(), isFalse);
        expect(server.edits, [
          [
            'server-1',
            ActivityType.walk,
            '"4"',
            'https://example.test',
            'profile-1',
          ],
        ]);
        expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
        expect(await repository.hasActivityFile(result), isTrue);
      });

      test('sends a TCX with the laps of a run without editing it', () async {
        server.type = 'run';
        final record = await pendingRecord(
          ActivityType.run,
          format: ActivityFileFormat.gpx,
          contents: gpx,
          laps: laps,
        );

        final result = await upload(record);

        expect(server.uploadedPaths, [endsWith('activity_1.tcx')]);
        expect(server.edits, isEmpty);
        expect(result.pendingServerTypeActivityId, isNull);
      });
    });

    for (final type in [ActivityType.walk, ActivityType.hike]) {
      test('sets the type of a TCX ${type.name} the server calls a workout, '
          'with the one read of it', () async {
        final record = await pendingRecord(type);

        final result = await upload(record);

        expect(server.reads, 1);
        expect(server.edits, [
          ['server-1', type, '"4"', 'https://example.test', 'profile-1'],
        ]);
        for (final stored in [result, (await repository.get(record.id))!]) {
          expect(stored.uploadStatus, LocalActivityUploadStatus.uploaded);
          expect(stored.pendingServerTypeActivityId, isNull);
        }
      });
    }

    for (final serverType in ['walk', 'hike', 'run', 'yoga']) {
      test(
        'keeps the type the server has for the activity: $serverType',
        () async {
          server.type = serverType;
          final record = await pendingRecord(ActivityType.walk);

          final result = await upload(record);

          expect(server.edits, isEmpty);
          expect(result.pendingServerTypeActivityId, isNull);
          expect(
            (await repository.get(record.id))!.pendingServerTypeActivityId,
            isNull,
          );
        },
      );
    }

    final unaffected = <String, (ActivityType, ActivityFileFormat)>{
      'a GPX walk': (ActivityType.walk, ActivityFileFormat.gpx),
      'a GPX hike': (ActivityType.hike, ActivityFileFormat.gpx),
      'a TCX run': (ActivityType.run, ActivityFileFormat.tcx),
      'a TCX ride': (ActivityType.ride, ActivityFileFormat.tcx),
      'a TCX other': (ActivityType.other, ActivityFileFormat.tcx),
    };
    for (final MapEntry(:key, :value) in unaffected.entries) {
      test('does not edit $key', () async {
        final record = await pendingRecord(value.$1, format: value.$2);

        final result = await upload(record);

        expect(server.edits, isEmpty);
        expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
        expect(result.pendingServerTypeActivityId, isNull);
      });
    }

    test('keeps the upload when the edit fails for now, and retries it on '
        'the next attempt without uploading again', () async {
      server.editError = const AppException(AppErrorCode.networkUnavailable);
      final record = await pendingRecord(ActivityType.walk);

      final first = await upload(record);

      expect(first.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(first.pendingServerTypeActivityId, 'server-1');
      expect(
        (await repository.get(record.id))!.pendingServerTypeActivityId,
        'server-1',
      );

      server.editError = null;
      final second = await upload(first);

      expect(server.uploads, 1);
      expect(server.edits, hasLength(2));
      expect(second.pendingServerTypeActivityId, isNull);
      expect(
        (await repository.get(record.id))!.pendingServerTypeActivityId,
        isNull,
      );
    });

    test('keeps the type pending when the activity cannot be read', () async {
      server.readError = const AppException(AppErrorCode.networkUnavailable);
      final record = await pendingRecord(ActivityType.walk);

      final result = await upload(record);

      expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(result.pendingServerTypeActivityId, 'server-1');
      expect(server.edits, isEmpty);
    });

    test('stops trying after a refusal that will not pass', () async {
      server.editError = const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 403,
      );
      final record = await pendingRecord(ActivityType.walk);

      final result = await upload(record);

      expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(result.pendingServerTypeActivityId, isNull);
      server.editError = null;
      await upload(result);
      expect(server.edits, hasLength(1));
    });

    test('has no type to set when the server names no activity', () async {
      server.activityIds = [];
      final record = await pendingRecord(ActivityType.walk);

      final result = await upload(record);

      expect(result.pendingServerTypeActivityId, isNull);
      expect(server.edits, isEmpty);
    });
  });

  group('the upload queue', () {
    ActivityUploadQueue queue({ConnectionProfile? profile}) =>
        ActivityUploadQueue(
          repository: repository,
          uploadService: server.service(),
          activeConnectionProfile: profile == null ? null : () async => profile,
          now: () => DateTime.utc(2026, 6, 3),
        );

    Future<LocalActivityRecord> uploadedWithPendingType({
      String id = 'activity_1',
      String? profileId = 'profile-1',
    }) async {
      final record = await pendingRecord(
        ActivityType.hike,
        id: id,
        profileId: profileId,
      );
      return record.copyWith(
        uploadStatus: LocalActivityUploadStatus.uploaded,
        autoRetryEligible: false,
        pendingServerTypeActivityId: 'server-1',
        // A backoff of an earlier upload attempt never holds an uploaded one.
        nextUploadAttemptAt: DateTime.utc(2099),
      );
    }

    test('retries a pending type and clears it, with no new upload', () async {
      final record = await uploadedWithPendingType();
      await repository.upsert(record);

      await queue().drain();

      expect(server.uploads, 0);
      expect(server.edits, [
        [
          'server-1',
          ActivityType.hike,
          '"4"',
          'https://example.test',
          'profile-1',
        ],
      ]);
      expect(
        (await repository.get(record.id))!.pendingServerTypeActivityId,
        isNull,
      );
    });

    test('keeps a type that fails again for the next drain', () async {
      server.editError = const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 503,
      );
      final record = await uploadedWithPendingType();
      await repository.upsert(record);

      await queue().drain();
      expect(
        (await repository.get(record.id))!.pendingServerTypeActivityId,
        'server-1',
      );

      server.editError = null;
      await queue().drain();
      expect(
        (await repository.get(record.id))!.pendingServerTypeActivityId,
        isNull,
      );
    });

    test('drains only the active profile', () async {
      await repository.upsert(await uploadedWithPendingType());
      await repository.upsert(
        await uploadedWithPendingType(id: 'other', profileId: 'profile-2'),
      );

      await queue(
        profile: const ConnectionProfile(
          origin: 'https://example.test',
          id: 'profile-1',
          kind: ConnectionKind.selfHosted,
        ),
      ).drain();

      expect(server.edits, hasLength(1));
      expect(
        (await repository.get('other'))!.pendingServerTypeActivityId,
        'server-1',
      );
    });
  });
}

/// The server as the upload sees it: accepts a file, reads the activity it
/// became and edits its type.
class _FakeServer {
  String type = 'workout';
  List<String> activityIds = ['server-1'];
  AppException? readError;
  AppException? editError;
  int uploads = 0;
  int reads = 0;
  ActivityUploadFiles? uploadFiles;
  final List<String> uploadedPaths = [];
  final List<String> uploadedDocuments = [];
  final List<List<Object?>> edits = [];

  ActivityUploadService service() => ActivityUploadService(
    config: const ActivityUploadConfig(endpoint: '/upload', fieldName: 'file'),
    pollPolicy: IngestionPollPolicy(delay: (_, _) async {}),
    uploadFiles: uploadFiles,
    uploadFile:
        (
          _,
          path,
          _, {
          idempotencyKey,
          expectedOrigin,
          expectedProfileId,
        }) async {
          uploads++;
          uploadedPaths.add(path);
          uploadedDocuments.add(await File(path).readAsString());
          return http.StreamedResponse(
            Stream.value(utf8.encode('{"id": "job-1"}')),
            202,
          );
        },
    fetchIngestionJob: (endpoint, {expectedOrigin, expectedProfileId}) async =>
        (
          job: <String, dynamic>{
            'status': 'succeeded',
            'activity_ids': activityIds,
          },
          retryAfter: null,
        ),
    uploadedMetrics: UploadedActivityMetricsService(fetchActivity: _fetch),
    uploadedType: UploadedActivityTypeService(
      fetchActivity: _fetch,
      setActivityType:
          (
            id,
            type, {
            required ifMatch,
            expectedOrigin,
            expectedProfileId,
          }) async {
            edits.add([id, type, ifMatch, expectedOrigin, expectedProfileId]);
            if (editError != null) throw editError!;
          },
    ),
  );

  Future<Map<String, dynamic>> _fetch(
    String id, {
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    reads++;
    if (readError != null) throw readError!;
    return {
      'id': id,
      'distance': 0,
      'total_elapsed_time': 1800.0,
      'activity_type': type,
      'version': 4,
    };
  }
}
