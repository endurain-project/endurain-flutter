// The async existence checks are deliberate: this runs on the UI isolate and
// the synchronous variants would block it on slow storage.
// ignore_for_file: avoid_slow_async_io

import 'dart:io';

import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/services/activity_storage_paths.dart';
import 'package:path_provider/path_provider.dart';

/// Stores activity files (GPX or TCX) in private app storage.
class LocalActivityFileStorage {
  LocalActivityFileStorage({
    Future<Directory> Function()? supportDirectoryProvider,
  }) : _supportDirectoryProvider =
           supportDirectoryProvider ?? getApplicationSupportDirectory;

  /// The folder keeps the name it had when it held only GPX files, so
  /// existing files stay where they are.
  static const String directoryName = 'gpx';

  static const String _stagingExtension = '.tmp';

  /// A bare file name ending in one of the [ActivityFileFormat] extensions.
  static final RegExp _safeFileNamePattern = RegExp(
    '^[A-Za-z0-9_-]+(${ActivityFileFormat.values.map((format) => RegExp.escape(format.extension)).join('|')})\$',
  );

  final Future<Directory> Function() _supportDirectoryProvider;

  /// The one-time sweep of staging files a killed write left behind, shared
  /// so a concurrent first write cannot delete another write's staging file.
  Future<void>? _staleSweep;

  /// Writes [contents] as a [format] file for [id] and returns the stored
  /// file name.
  ///
  /// The content is flushed to `<name>.tmp` and renamed over the final name,
  /// so a crash mid-write never leaves a truncated file under the real name.
  Future<String> write({
    required String id,
    required ActivityFileFormat format,
    required String contents,
  }) => writeChunks(id: id, format: format, chunks: Stream.value(contents));

  /// Writes the [format] document [chunks] yields for [id], one chunk at a
  /// time, and returns the stored file name. Written atomically like [write].
  ///
  /// File errors become [AppErrorCode.activityLocalSaveFailed]; an error
  /// from [chunks] itself is rethrown unchanged, so the caller can tell a
  /// document that could not be built from one that could not be stored.
  Future<String> writeChunks({
    required String id,
    required ActivityFileFormat format,
    required Stream<String> chunks,
  }) async {
    final fileName = _fileNameForId(id, format);
    final path = await _storageCall(() async {
      final directory = await _directory(create: true);
      await (_staleSweep ??= _deleteStaleStagingFiles(directory));
      return '${directory.path}${Platform.pathSeparator}$fileName';
    });
    final staging = File('$path$_stagingExtension');
    final file = await _storageCall(() => staging.open(mode: FileMode.write));
    var written = false;
    try {
      await for (final chunk in chunks) {
        await _storageCall(() => file.writeString(chunk));
      }
      await _storageCall(file.flush);
      written = true;
    } finally {
      await _storageCall(file.close);
      if (!written) {
        await _deleteQuietly(staging);
      }
    }
    await _storageCall(() => staging.rename(path));
    return fileName;
  }

  Future<T> _storageCall<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (error) {
      if (error is AppException) {
        rethrow;
      }
      throw AppException(AppErrorCode.activityLocalSaveFailed, cause: error);
    }
  }

  Future<void> _deleteQuietly(File file) async {
    try {
      await file.delete();
    } catch (_) {
      // Best effort: the sweep before the next write removes it.
    }
  }

  Future<String> readFilePath(String fileName) async {
    final safeFileName = _safeFileName(fileName);
    final directory = await _directory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}$safeFileName',
    );
    if (!await file.exists()) {
      throw const AppException(AppErrorCode.activityLocalGpxMissing);
    }
    return file.path;
  }

  Future<String> read(String fileName) async {
    final safeFileName = _safeFileName(fileName);
    final directory = await _directory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}$safeFileName',
    );
    if (!await file.exists()) {
      throw const AppException(AppErrorCode.activityLocalGpxMissing);
    }
    return file.readAsString();
  }

  Future<bool> exists(String fileName) async {
    final safeFileName = _safeFileName(fileName);
    final directory = await _directory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}$safeFileName',
    );
    return file.exists();
  }

  Future<void> delete(String fileName) async {
    try {
      final safeFileName = _safeFileName(fileName);
      final directory = await _directory();
      final file = File(
        '${directory.path}${Platform.pathSeparator}$safeFileName',
      );
      if (await file.exists()) {
        await file.delete();
      }
    } catch (error) {
      if (error is AppException) {
        rethrow;
      }
      throw AppException(AppErrorCode.activityLocalDeleteFailed, cause: error);
    }
  }

  /// Deletes every stored activity file, and any staging file a killed write
  /// left.
  ///
  /// The directory itself goes, so nothing of a track survives; the next
  /// write creates it again. The recorder's active-session log beside it is
  /// left alone.
  Future<void> deleteAll() async {
    try {
      final directory = await _directory();
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    } catch (error) {
      throw AppException(AppErrorCode.activityLocalDeleteFailed, cause: error);
    }
  }

  Future<Directory> _directory({bool create = false}) async {
    final supportDirectory = await _supportDirectoryProvider();
    final root = activityStorageRoot(supportDirectory);
    final directory = Directory(
      '${root.path}${Platform.pathSeparator}$directoryName',
    );
    if (create && !await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<void> _deleteStaleStagingFiles(Directory directory) async {
    try {
      await for (final entity in directory.list()) {
        if (entity is File && entity.path.endsWith(_stagingExtension)) {
          await entity.delete();
        }
      }
    } catch (_) {
      // Best effort: a leftover staging file is harmless and is overwritten
      // by the next write of the same id.
    }
  }

  String _fileNameForId(String id, ActivityFileFormat format) {
    final safeId = id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    if (safeId.isEmpty) {
      throw const AppException(AppErrorCode.activityLocalRecordInvalid);
    }
    return '$safeId${format.extension}';
  }

  String _safeFileName(String fileName) {
    if (_safeFileNamePattern.hasMatch(fileName)) {
      return fileName;
    }
    throw const AppException(AppErrorCode.activityLocalGpxMissing);
  }
}
