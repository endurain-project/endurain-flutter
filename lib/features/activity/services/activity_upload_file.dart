import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/gpx_track_reader.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_lap_tcx_builder.dart';
import 'package:path_provider/path_provider.dart';

/// The file one upload of a record sends: its stored file, or a TCX built for
/// the upload, deleted by [release].
class ActivityUploadFile {
  const ActivityUploadFile._({
    required this.path,
    required this.format,
    File? built,
  }) : _built = built;

  final String path;

  /// The format sent; `null` for a stored file whose name has no known
  /// extension, which the server refuses.
  final ActivityFileFormat? format;
  final File? _built;

  /// Deletes the file when it was built for this upload; a stored file stays.
  Future<void> release() => _deleteBuilt(_built);
}

Future<void> _deleteBuilt(File? file) async {
  try {
    await file?.delete();
  } on FileSystemException {
    // Best effort: the next upload of the record overwrites it, and the system
    // clears its temporary directory.
  }
}

/// Picks the file an upload sends for a record.
///
/// A recording with laps is stored as GPX, which holds no laps, so its upload
/// sends a TCX built from the GPX and the stored laps; the stored GPX stays
/// for the map, the Health save and sharing. The TCX is built the same way on
/// every attempt, so a retry sends the same bytes. Any other record sends its
/// stored file.
class ActivityUploadFiles {
  ActivityUploadFiles({
    Future<Directory> Function()? temporaryDirectoryProvider,
  }) : _temporaryDirectoryProvider =
           temporaryDirectoryProvider ?? getTemporaryDirectory;

  final Future<Directory> Function() _temporaryDirectoryProvider;

  /// The folder of the temporary directory the built files go in.
  static const String directoryName = 'activity_uploads';

  Future<Directory> _directory() async => Directory(
    '${(await _temporaryDirectoryProvider()).path}'
    '${Platform.pathSeparator}$directoryName',
  );

  /// Deletes every built file, those included that an upload cut short by the
  /// app closing left behind.
  Future<void> deleteAll() async {
    final directory = await _directory();
    if (directory.existsSync()) await directory.delete(recursive: true);
  }

  /// Throws [AppErrorCode.activityLocalGpxMissing] when the stored file is
  /// gone, and [AppErrorCode.activityUploadFailed] when the TCX cannot be
  /// built from it.
  Future<ActivityUploadFile> prepare(
    LocalActivityRecord record,
    LocalActivityRepository repository,
  ) async {
    final storedPath = await repository.readActivityFilePath(record);
    final laps = record.fileFormat == ActivityFileFormat.gpx
        ? await repository.getLaps(record.id)
        : const <RecordingLap>[];
    if (laps.isEmpty) {
      return ActivityUploadFile._(path: storedPath, format: record.fileFormat);
    }
    File? file;
    try {
      final directory = await _directory();
      await directory.create(recursive: true);
      // Named as the stored file is, whose name is already safe.
      final gpxName = record.activityFileName;
      final name = gpxName.substring(
        0,
        gpxName.length - ActivityFileFormat.gpx.extension.length,
      );
      file = File(
        '${directory.path}${Platform.pathSeparator}'
        '$name${ActivityFileFormat.tcx.extension}',
      );
      final sink = file.openWrite();
      try {
        await sink.addStream(
          lappedTcxChunks(
            activityType: record.activityType,
            laps: laps,
            points: readGpxTrackPoints(
              File(storedPath)
                  .openRead()
                  .transform(utf8.decoder)
                  .transform(const LineSplitter()),
            ),
          ).transform(utf8.encoder),
        );
      } finally {
        await sink.close();
      }
    } catch (error) {
      await _deleteBuilt(file);
      throw AppException(AppErrorCode.activityUploadFailed, cause: error);
    }
    return ActivityUploadFile._(
      path: file.path,
      format: ActivityFileFormat.tcx,
      built: file,
    );
  }
}
