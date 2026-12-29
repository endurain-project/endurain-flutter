import 'dart:io';
import 'dart:ui';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

abstract class ShareAdapter {
  Future<void> share(ShareParams params);
}

class SharePlusAdapter implements ShareAdapter {
  const SharePlusAdapter();

  @override
  Future<void> share(ShareParams params) {
    return SharePlus.instance.share(params);
  }
}

/// Thin wrapper around `share_plus` so the OS share sheet can be mocked in
/// tests. Mirrors `UrlLauncherService`.
class ShareService {
  ShareService({
    ShareAdapter? adapter,
    Future<Directory> Function()? temporaryDirectoryProvider,
  }) : _adapter = adapter ?? const SharePlusAdapter(),
       _temporaryDirectoryProvider =
           temporaryDirectoryProvider ?? getTemporaryDirectory;

  final ShareAdapter _adapter;
  final Future<Directory> Function() _temporaryDirectoryProvider;

  /// Opens the share sheet for the files at [paths], all of the [mimeType].
  Future<void> shareFiles(
    List<String> paths, {
    required String mimeType,
    String? subject,
    Rect? sharePositionOrigin,
  }) async {
    await _adapter.share(
      ShareParams(
        files: paths.map((path) => XFile(path, mimeType: mimeType)).toList(),
        subject: subject,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }

  /// Deletes the copies of the last shared files. On Android, share_plus
  /// keeps them in its folder of the cache directory until the next share; on
  /// iOS it shares the files themselves.
  Future<void> deleteSharedFiles() async {
    final copies = Directory(
      '${(await _temporaryDirectoryProvider()).path}'
      '${Platform.pathSeparator}share_plus',
    );
    if (copies.existsSync()) await copies.delete(recursive: true);
  }
}
