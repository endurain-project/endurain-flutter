import 'dart:io';
import 'dart:ui';

import 'package:endurain/core/services/platform/share_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  group('ShareService', () {
    test('builds share params for all file paths', () async {
      final adapter = _FakeShareAdapter();
      final service = ShareService(adapter: adapter);
      const rect = Rect.fromLTWH(8, 16, 24, 32);

      await service.shareFiles(
        const ['/tmp/first.gpx', '/tmp/second.gpx'],
        mimeType: 'application/gpx+xml',
        subject: 'Morning run',
        sharePositionOrigin: rect,
      );

      expect(adapter.calls, hasLength(1));
      final params = adapter.calls.single;
      final files = params.files!;
      expect(params.subject, 'Morning run');
      expect(params.sharePositionOrigin, rect);
      expect(files, hasLength(2));
      expect(files[0].path, '/tmp/first.gpx');
      expect(files[1].path, '/tmp/second.gpx');
      expect(files[0].mimeType, 'application/gpx+xml');
      expect(files[1].mimeType, 'application/gpx+xml');
    });

    test('allows sharing without optional subject and origin', () async {
      final adapter = _FakeShareAdapter();
      final service = ShareService(adapter: adapter);

      await service.shareFiles(const [
        '/tmp/activity.gpx',
      ], mimeType: 'application/gpx+xml');

      final params = adapter.calls.single;
      final files = params.files!;
      expect(params.subject, isNull);
      expect(params.sharePositionOrigin, isNull);
      expect(files.single.path, '/tmp/activity.gpx');
    });

    test('propagates share adapter failures', () async {
      final adapter = _FakeShareAdapter(error: StateError('share failed'));
      final service = ShareService(adapter: adapter);

      expect(
        () => service.shareFiles(const [
          '/tmp/activity.gpx',
        ], mimeType: 'application/gpx+xml'),
        throwsA(isA<StateError>()),
      );
    });

    test(
      'deletes the copy share_plus keeps of the last shared files',
      () async {
        final cache = await Directory.systemTemp.createTemp(
          'share_service_test',
        );
        addTearDown(() => cache.delete(recursive: true));
        final copy = File('${cache.path}/share_plus/activity.gpx');
        await copy.create(recursive: true);
        final other = File('${cache.path}/other.txt');
        await other.create();
        final service = ShareService(
          adapter: _FakeShareAdapter(),
          temporaryDirectoryProvider: () async => cache,
        );

        await service.deleteSharedFiles();

        expect(copy.existsSync(), isFalse);
        expect(other.existsSync(), isTrue);
        // Nothing was shared since, or this is an iPhone, which keeps no copy.
        await service.deleteSharedFiles();
      },
    );
  });
}

class _FakeShareAdapter implements ShareAdapter {
  _FakeShareAdapter({this.error});

  final Object? error;
  final List<ShareParams> calls = [];

  @override
  Future<void> share(ShareParams params) async {
    if (error != null) {
      Error.throwWithStackTrace(error!, StackTrace.current);
    }
    calls.add(params);
  }
}
