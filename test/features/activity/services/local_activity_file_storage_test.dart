import 'dart:io';

import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/services/local_activity_file_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalActivityFileStorage', () {
    late Directory tempDirectory;
    late LocalActivityFileStorage storage;

    setUp(() async {
      tempDirectory = await Directory.systemTemp.createTemp(
        'endurain_file_storage_',
      );
      storage = LocalActivityFileStorage(
        supportDirectoryProvider: () async => tempDirectory,
      );
    });

    tearDown(() {
      if (tempDirectory.existsSync()) {
        tempDirectory.deleteSync(recursive: true);
      }
    });

    Future<String> contentsOf(String fileName) async =>
        File(await storage.readFilePath(fileName)).readAsString();

    test('writes GPX files with stable private file names', () async {
      final fileName = await storage.write(
        id: 'activity_1',
        format: ActivityFileFormat.gpx,
        contents: '<gpx />',
      );
      final filePath = await storage.readFilePath(fileName);

      expect(fileName, 'activity_1.gpx');
      expect(File(filePath).readAsStringSync(), '<gpx />');
      expect(filePath, contains('activity_records'));
      expect(filePath, contains('gpx'));
    });

    test('sanitizes local ids before using them as file names', () async {
      final fileName = await storage.write(
        id: '../activity 1',
        format: ActivityFileFormat.gpx,
        contents: '<gpx />',
      );

      expect(fileName, '___activity_1.gpx');
      expect(await storage.exists(fileName), isTrue);
    });

    test('deletes GPX files by retained file name', () async {
      final fileName = await storage.write(
        id: 'activity_1',
        format: ActivityFileFormat.gpx,
        contents: '<gpx />',
      );

      await storage.delete(fileName);

      expect(await storage.exists(fileName), isFalse);
    });

    test(
      'leaves no staging file after a write and replaces in place',
      () async {
        await storage.write(
          id: 'activity_1',
          format: ActivityFileFormat.gpx,
          contents: '<gpx>old</gpx>',
        );
        final fileName = await storage.write(
          id: 'activity_1',
          format: ActivityFileFormat.gpx,
          contents: '<gpx>new</gpx>',
        );

        final dir = File(await storage.readFilePath(fileName)).parent;
        expect(
          dir.listSync().map((e) => e.path.split(Platform.pathSeparator).last),
          ['activity_1.gpx'],
        );
        expect(await contentsOf(fileName), '<gpx>new</gpx>');
      },
    );

    test('sweeps staging files left by an interrupted write', () async {
      final fileName = await storage.write(
        id: 'activity_1',
        format: ActivityFileFormat.gpx,
        contents: '<gpx />',
      );
      final dir = File(await storage.readFilePath(fileName)).parent;
      File('${dir.path}/activity_2.gpx.tmp').writeAsStringSync('<gpx trunc');
      // A fresh instance models the app restarting after the crash.
      final restarted = LocalActivityFileStorage(
        supportDirectoryProvider: () async => tempDirectory,
      );

      await restarted.write(
        id: 'activity_3',
        format: ActivityFileFormat.gpx,
        contents: '<gpx />',
      );

      expect(File('${dir.path}/activity_2.gpx.tmp').existsSync(), isFalse);
      expect(await restarted.exists('activity_1.gpx'), isTrue);
      expect(await restarted.exists('activity_3.gpx'), isTrue);
    });

    test('reads back written GPX contents', () async {
      final fileName = await storage.write(
        id: 'activity_1',
        format: ActivityFileFormat.gpx,
        contents: '<gpx>route</gpx>',
      );

      expect(await contentsOf(fileName), '<gpx>route</gpx>');
    });

    test('reading a missing file throws activityLocalGpxMissing', () async {
      expect(
        () => storage.readFilePath('missing.gpx'),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.activityLocalGpxMissing,
          ),
        ),
      );
    });

    test('writes, reads, finds and deletes TCX files', () async {
      final fileName = await storage.write(
        id: 'activity_1',
        format: ActivityFileFormat.tcx,
        contents: '<TrainingCenterDatabase />',
      );

      expect(fileName, 'activity_1.tcx');
      expect(await storage.exists(fileName), isTrue);
      expect(await contentsOf(fileName), '<TrainingCenterDatabase />');
      expect(File(await storage.readFilePath(fileName)).existsSync(), isTrue);

      await storage.delete(fileName);

      expect(await storage.exists(fileName), isFalse);
    });

    test('keeps a GPX and a TCX file of the same id apart', () async {
      final gpx = await storage.write(
        id: 'activity_1',
        format: ActivityFileFormat.gpx,
        contents: '<gpx />',
      );
      final tcx = await storage.write(
        id: 'activity_1',
        format: ActivityFileFormat.tcx,
        contents: '<tcx />',
      );

      expect(await contentsOf(gpx), '<gpx />');
      expect(await contentsOf(tcx), '<tcx />');
    });

    test('rejects file names with any other extension', () async {
      for (final name in [
        'activity_1.txt',
        'activity_1.tcx.tmp',
        'tcx',
        '.tcx',
      ]) {
        expect(
          () => storage.readFilePath(name),
          throwsA(
            isA<AppException>().having(
              (exception) => exception.code,
              'code',
              AppErrorCode.activityLocalGpxMissing,
            ),
          ),
          reason: name,
        );
      }
    });

    test('rejects unsafe file names without exposing paths', () async {
      expect(
        () => storage.readFilePath('../private.gpx'),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.activityLocalGpxMissing,
          ),
        ),
      );
    });

    test(
      'deleteAll removes every GPX file and leaves the active log',
      () async {
        final first = await storage.write(
          id: 'activity_1',
          format: ActivityFileFormat.gpx,
          contents: '<gpx />',
        );
        final second = await storage.write(
          id: 'activity_2',
          format: ActivityFileFormat.gpx,
          contents: '<gpx />',
        );
        final active = Directory(
          '${tempDirectory.path}/activity_records/active',
        )..createSync(recursive: true);

        await storage.deleteAll();

        expect(await storage.exists(first), isFalse);
        expect(await storage.exists(second), isFalse);
        expect(active.existsSync(), isTrue);
      },
    );

    test('deleteAll succeeds when nothing was ever written', () async {
      await storage.deleteAll();

      expect(await storage.exists('activity_1.gpx'), isFalse);
    });

    test('a write after deleteAll recreates the directory', () async {
      await storage.write(
        id: 'activity_1',
        format: ActivityFileFormat.gpx,
        contents: '<gpx />',
      );
      await storage.deleteAll();

      final fileName = await storage.write(
        id: 'activity_2',
        format: ActivityFileFormat.gpx,
        contents: '<gpx />',
      );

      expect(await contentsOf(fileName), '<gpx />');
    });
  });
}
