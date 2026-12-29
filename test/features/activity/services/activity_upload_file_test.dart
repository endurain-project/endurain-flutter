import 'dart:io';

import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_upload_file.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/sqlite_local_activity_repository.dart';

void main() {
  final start = DateTime.utc(2026, 3, 1, 10);
  late Directory supportDirectory;
  late Directory temporaryDirectory;
  late LocalActivityRepository repository;
  late ActivityUploadFiles files;

  setUp(() async {
    supportDirectory = await Directory.systemTemp.createTemp('upload_file_');
    temporaryDirectory = await Directory.systemTemp.createTemp('upload_tmp_');
    repository = createTestLocalActivityRepository(supportDirectory);
    files = ActivityUploadFiles(
      temporaryDirectoryProvider: () async => temporaryDirectory,
    );
  });

  tearDown(() async {
    await supportDirectory.delete(recursive: true);
    await temporaryDirectory.delete(recursive: true);
  });

  final gpx = buildGpxDocument(
    name: 'run',
    type: 'run',
    segments: [
      [
        GpxTrackPoint(latitude: 41, longitude: -8.6, time: start),
        GpxTrackPoint(
          latitude: 41.001,
          longitude: -8.6,
          time: start.add(const Duration(seconds: 30)),
        ),
      ],
    ],
  );

  Future<LocalActivityRecord> stored({
    ActivityFileFormat format = ActivityFileFormat.gpx,
    String contents = '',
    List<RecordingLap> laps = const [],
  }) async {
    final record = LocalActivityRecord(
      id: 'activity_1',
      activityType: ActivityType.run,
      startedAt: start,
      endedAt: start.add(const Duration(minutes: 1)),
      elapsedDurationSeconds: 60,
      distanceMeters: 111,
      pointCount: 2,
      activityFileName: await repository.writeActivityFile(
        id: 'activity_1',
        format: format,
        contents: contents.isEmpty ? gpx : contents,
      ),
      uploadStatus: LocalActivityUploadStatus.pending,
      createdAt: start,
      updatedAt: start,
    );
    await repository.upsertWithLaps(record, laps);
    return record;
  }

  final laps = [
    RecordingLap(
      number: 1,
      startedAt: start,
      durationSeconds: 20,
      distanceMeters: 70,
    ),
    RecordingLap(
      number: 2,
      startedAt: start.add(const Duration(seconds: 20)),
      durationSeconds: 40,
      distanceMeters: 41,
    ),
  ];

  test('sends the stored GPX of a recording without laps', () async {
    final record = await stored();

    final file = await files.prepare(record, repository);

    expect(file.path, await repository.readActivityFilePath(record));
    expect(file.format, ActivityFileFormat.gpx);
    await file.release();
    expect(await repository.hasActivityFile(record), isTrue);
  });

  test('sends a stored TCX as it is', () async {
    final record = await stored(
      format: ActivityFileFormat.tcx,
      contents: '<TrainingCenterDatabase />',
    );

    final file = await files.prepare(record, repository);

    expect(file.path, await repository.readActivityFilePath(record));
    expect(file.format, ActivityFileFormat.tcx);
  });

  test('builds a TCX with the laps of a recording with laps, the same on '
      'every attempt, and deletes it on release', () async {
    final record = await stored(laps: laps);

    final first = await files.prepare(record, repository);
    final bytes = await File(first.path).readAsBytes();
    await first.release();
    final second = await files.prepare(record, repository);

    expect(first.format, ActivityFileFormat.tcx);
    expect(first.path, endsWith('activity_1.tcx'));
    expect(first.path, startsWith(temporaryDirectory.path));
    final document = await File(second.path).readAsString();
    expect(await File(second.path).readAsBytes(), bytes);
    expect('<Lap '.allMatches(document), hasLength(2));
    expect(document, contains('<DistanceMeters>70</DistanceMeters>'));
    expect(document, contains('<LatitudeDegrees>41.001</LatitudeDegrees>'));

    await second.release();
    expect(File(second.path).existsSync(), isFalse);
    expect(await repository.hasActivityFile(record), isTrue);
  });

  test(
    'fails the upload and leaves no file when the GPX cannot be read',
    () async {
      final record = await stored(
        contents: '<gpx>\n<trkseg>\n<trkpt lat="41">\n</trkpt>\n</gpx>\n',
        laps: laps,
      );

      await expectLater(
        files.prepare(record, repository),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.activityUploadFailed,
          ),
        ),
      );
      final built = Directory(
        '${temporaryDirectory.path}/${ActivityUploadFiles.directoryName}',
      );
      expect(built.listSync(), isEmpty);
    },
  );

  test('deletes the files an interrupted upload left behind', () async {
    // Never released, as when the app closes during the upload.
    final left = await files.prepare(await stored(laps: laps), repository);
    expect(File(left.path).existsSync(), isTrue);

    await files.deleteAll();

    expect(temporaryDirectory.listSync(), isEmpty);
    await files.deleteAll();
  });
}
