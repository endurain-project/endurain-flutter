import 'dart:io';

import 'package:endurain/core/diagnostics/diagnostics_events.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/uploaded_activity_type_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/recording_diagnostics.dart';
import '../../../helpers/sqlite_local_activity_repository.dart';

void main() {
  late Directory directory;
  late LocalActivityRepository repository;
  late RecordingDiagnostics diagnostics;
  late List<List<Object?>> reads;
  late List<List<Object?>> edits;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('uploaded_type_');
    repository = LocalActivityRepository(
      supportDirectoryProvider: () async => directory,
      store: createTestActivityStore(directory),
    );
    diagnostics = RecordingDiagnostics();
    reads = [];
    edits = [];
  });

  tearDown(() => directory.delete(recursive: true));

  Future<LocalActivityRecord> store(LocalActivityRecord record) async {
    await repository.upsert(record);
    return record;
  }

  Future<LocalActivityRecord> apply(
    LocalActivityRecord record, {
    Map<String, dynamic>? activity,
    Map<String, dynamic>? fetched,
    AppException? readError,
    AppException? editError,
  }) =>
      UploadedActivityTypeService(
        fetchActivity: (id, {expectedOrigin, expectedProfileId}) async {
          reads.add([id, expectedOrigin, expectedProfileId]);
          if (readError != null) throw readError;
          return fetched ?? _activity('workout');
        },
        setActivityType:
            (
              id,
              type, {
              required ifMatch,
              expectedOrigin,
              expectedProfileId,
            }) async {
              edits.add([id, type, ifMatch, expectedOrigin, expectedProfileId]);
              if (editError != null) throw editError;
            },
        diagnostics: diagnostics,
      ).apply(
        record: record,
        repository: repository,
        now: () => DateTime.utc(2026, 6, 3),
        activity: activity,
      );

  Future<String?> pendingOf(LocalActivityRecord record) async =>
      (await repository.get(record.id))!.pendingServerTypeActivityId;

  test('sets the type of the activity the server calls a workout', () async {
    final record = await store(_record(ActivityType.walk));

    final result = await apply(record, activity: _activity('workout'));

    expect(edits, [
      [
        'server-1',
        ActivityType.walk,
        '"4"',
        'https://example.test',
        'profile-1',
      ],
    ]);
    expect(reads, isEmpty);
    expect(result.pendingServerTypeActivityId, isNull);
    expect(await pendingOf(record), isNull);
    expect(
      (await repository.get(record.id))!.updatedAt,
      DateTime.utc(2026, 6, 3),
    );
  });

  test('sets a hike as a hike', () async {
    final record = await store(_record(ActivityType.hike));

    await apply(record, activity: _activity('workout'));

    expect(edits.single[1], ActivityType.hike);
  });

  test('sets a trail run the server typed as a plain run', () async {
    final record = await store(_record(ActivityType.trailRun));

    final result = await apply(record, activity: _activity('run'));

    expect(edits.single[1], ActivityType.trailRun);
    expect(result.pendingServerTypeActivityId, isNull);
  });

  test('sets a gravel ride the server typed as a plain ride', () async {
    final record = await store(_record(ActivityType.gravelRide));

    await apply(record, activity: _activity('ride'));

    expect(edits.single[1], ActivityType.gravelRide);
  });

  test('leaves a trail run the server did not type as a run alone', () async {
    final record = await store(_record(ActivityType.trailRun));

    await apply(record, activity: _activity('workout'));

    expect(edits, isEmpty);
    expect(await pendingOf(record), isNull);
  });

  test('reads the activity itself when it is not handed one', () async {
    final record = await store(_record(ActivityType.walk));

    await apply(record);

    expect(reads, [
      ['server-1', 'https://example.test', 'profile-1'],
    ]);
    expect(edits, hasLength(1));
    expect(await pendingOf(record), isNull);
  });

  for (final type in ['walk', 'hike', 'run', 'ride', 'yoga']) {
    test('leaves an activity the server types as $type alone', () async {
      final record = await store(_record(ActivityType.walk));

      final result = await apply(record, activity: _activity(type));

      expect(edits, isEmpty);
      expect(result.pendingServerTypeActivityId, isNull);
      expect(await pendingOf(record), isNull);
    });
  }

  test('does nothing for a record with no type to set', () async {
    final record = await store(
      _record(ActivityType.walk).copyWith(pendingServerTypeActivityId: null),
    );

    final result = await apply(record);

    expect(result, same(record));
    expect(reads, isEmpty);
    expect(edits, isEmpty);
  });

  group('a failure that may pass', () {
    final failures = <String, AppException>{
      'no connection': const AppException(AppErrorCode.networkUnavailable),
      'a server error': const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 503,
      ),
      'a request timeout': const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 408,
      ),
      'rate limiting': const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 429,
      ),
      'a lost session': const AppException(AppErrorCode.sessionExpired),
      'an activity changed meanwhile': const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 412,
      ),
    };
    for (final MapEntry(:key, :value) in failures.entries) {
      test('keeps the type pending after $key on the edit', () async {
        final record = await store(_record(ActivityType.walk));

        final result = await apply(
          record,
          activity: _activity('workout'),
          editError: value,
        );

        expect(result, same(record));
        expect(await pendingOf(record), 'server-1');
        expect(
          diagnostics.single(DiagnosticsEvents.activityServerTypeFailed),
          containsPair('id', record.id),
        );
        expect(
          diagnostics.events,
          isNot(contains(DiagnosticsEvents.activityServerTypeAbandoned)),
        );
      });
    }

    test('keeps the type pending when the activity cannot be read', () async {
      final record = await store(_record(ActivityType.walk));

      final result = await apply(
        record,
        readError: const AppException(AppErrorCode.networkUnavailable),
      );

      expect(result, same(record));
      expect(edits, isEmpty);
      expect(await pendingOf(record), 'server-1');
    });
  });

  group('a refusal that will not pass', () {
    final refusals = <String, AppException>{
      'forbidden': const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 403,
      ),
      'deleted': const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 404,
      ),
      'invalid': const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 422,
      ),
      'unreadable': const AppException(AppErrorCode.unexpectedResponseFormat),
    };
    for (final MapEntry(:key, :value) in refusals.entries) {
      test('gives up on an edit that is $key', () async {
        final record = await store(_record(ActivityType.walk));

        final result = await apply(
          record,
          activity: _activity('workout'),
          editError: value,
        );

        expect(result.pendingServerTypeActivityId, isNull);
        expect(await pendingOf(record), isNull);
        expect(
          diagnostics.single(DiagnosticsEvents.activityServerTypeAbandoned),
          containsPair('id', record.id),
        );
      });
    }

    test('gives up on an activity that cannot be found', () async {
      final record = await store(_record(ActivityType.walk));

      await apply(
        record,
        readError: const AppException(
          AppErrorCode.activityUploadFailed,
          statusCode: 404,
        ),
      );

      expect(await pendingOf(record), isNull);
    });

    test('gives up on an activity without a version', () async {
      final record = await store(_record(ActivityType.walk));

      await apply(record, activity: _activity('workout')..remove('version'));

      expect(edits, isEmpty);
      expect(await pendingOf(record), isNull);
      expect(
        diagnostics.events,
        contains(DiagnosticsEvents.activityServerTypeAbandoned),
      );
    });
  });

  test('does not bring back a record deleted meanwhile', () async {
    final record = await store(_record(ActivityType.walk));
    await repository.delete(record.id);

    await apply(record, activity: _activity('workout'));

    expect(await repository.get(record.id), isNull);
  });
}

Map<String, dynamic> _activity(String type) => {
  'id': 'server-1',
  'activity_type': type,
  'version': 4,
};

LocalActivityRecord _record(ActivityType activityType) => LocalActivityRecord(
  id: 'activity_1',
  activityType: activityType,
  startedAt: DateTime.utc(2026, 6, 2, 10),
  endedAt: DateTime.utc(2026, 6, 2, 10, 20),
  elapsedDurationSeconds: 1200,
  distanceMeters: 0,
  pointCount: 0,
  activityFileName: 'activity_1.tcx',
  uploadStatus: LocalActivityUploadStatus.uploaded,
  createdAt: DateTime.utc(2026, 6, 2, 10, 20),
  updatedAt: DateTime.utc(2026, 6, 2, 10, 21),
  connectionOrigin: 'https://example.test',
  connectionProfileId: 'profile-1',
  pendingServerTypeActivityId: 'server-1',
);
