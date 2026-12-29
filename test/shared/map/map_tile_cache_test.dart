import 'dart:io';

import 'package:endurain/shared/map/map_tile_cache.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const url = 'https://tiles.example.test/12/1950/1540.png';
  late Directory cache;

  setUp(() async {
    cache = await Directory.systemTemp.createTemp('map_tile_cache_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => cache.path,
        );
  });

  tearDown(() => cache.delete(recursive: true));

  List<File> cachedFiles() =>
      cache.listSync(recursive: true).whereType<File>().toList();

  test('deletes the tiles the map drew in this run', () async {
    final provider = BuiltInMapCachingProvider.getOrCreateInstance();
    await provider.putTile(
      url: url,
      metadata: CachedMapTileMetadata(
        staleAt: DateTime.utc(2030),
        lastModified: null,
        etag: null,
      ),
      bytes: Uint8List.fromList([1, 2, 3]),
    );

    await deleteMapTileCache();

    expect(cachedFiles(), isEmpty);
  });

  test('deletes the tiles of an earlier run', () async {
    final tile = File('${cache.path}/fm_cache/tile');
    await tile.create(recursive: true);

    await deleteMapTileCache();

    expect(tile.existsSync(), isFalse);
  });
}
