import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/core/utils/private_storage_paths.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

void main() {
  late Directory supportDirectory;

  setUp(() async {
    supportDirectory = await Directory.systemTemp.createTemp(
      'private_file_preferences_test_',
    );
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  tearDown(() => supportDirectory.delete(recursive: true));

  PrivateFilePreferencesBackend backend() => PrivateFilePreferencesBackend(
    supportDirectoryProvider: () async => supportDirectory,
  );

  File preferencesFile() => File(
    '${supportDirectory.path}${Platform.pathSeparator}'
    '$privateStorageDirectoryName${Platform.pathSeparator}'
    '${PrivateFilePreferencesBackend.fileName}',
  );

  test(
    'keeps values in a file in the private directory across instances',
    () async {
      final first = backend();
      await first.write('theme', 'dark');
      await first.write('app_locale', 'pt-BR');
      await first.delete('theme');

      final reopened = backend();
      expect(await reopened.read('app_locale'), 'pt-BR');
      expect(await reopened.read('theme'), isNull);
      expect(preferencesFile().existsSync(), isTrue);
      expect(preferencesFile().parent.listSync().map((entry) => entry.path), [
        preferencesFile().path,
      ], reason: 'no staging file is left behind');
    },
  );

  test('keeps every write of concurrent callers', () async {
    final store = backend();
    await Future.wait<void>([
      for (var i = 0; i < 20; i++) store.write('key_$i', 'value_$i'),
    ]);

    final reopened = backend();
    for (var i = 0; i < 20; i++) {
      expect(await reopened.read('key_$i'), 'value_$i');
    }
  });

  test('moves the platform preferences into the file and removes them '
      'there, leaving values the app did not store as text', () async {
    final platform = InMemorySharedPreferencesAsync.withData({
      'app_locale': 'pt-BR',
      'endurain.install_marker': 'true',
      'endurain.watch.pending_acknowledgements': <String>['a'],
      'endurain.health_background_sync.scheduled': true,
    });
    SharedPreferencesAsyncPlatform.instance = platform;

    final store = backend();
    expect(await store.read('app_locale'), 'pt-BR');
    expect(await store.read('endurain.install_marker'), 'true');

    final remaining = await SharedPreferencesAsync().getAll();
    expect(remaining, {
      'endurain.watch.pending_acknowledgements': <String>['a'],
      'endurain.health_background_sync.scheduled': true,
    });
    final saved = jsonDecode(await preferencesFile().readAsString()) as Map;
    expect(saved['app_locale'], 'pt-BR');
  });

  test('a value already in the file wins over the platform copy', () async {
    // A move that failed part-way leaves a key on both sides, with the file
    // not yet recording the move as finished.
    await preferencesFile().parent.create(recursive: true);
    await preferencesFile().writeAsString(jsonEncode({'app_locale': 'en'}));
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'app_locale': 'pt-BR'});

    expect(await backend().read('app_locale'), 'en');
    expect(await SharedPreferencesAsync().getAll(), isEmpty);
  });

  test('moves the platform preferences only once', () async {
    await backend().read('anything');
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'app_locale': 'pt-BR'});

    expect(await backend().read('app_locale'), isNull);
  });

  test('retries the move after the platform store failed to clear', () async {
    final platform = _ClearFailingPreferences({'app_locale': 'pt-BR'});
    SharedPreferencesAsyncPlatform.instance = platform;
    final store = backend();

    await expectLater(store.read('app_locale'), throwsA(isA<StateError>()));

    expect(await store.read('app_locale'), 'pt-BR');
    expect(await SharedPreferencesAsync().getAll(), isEmpty);
  });

  test('refuses a preferences file that is not a map of text', () async {
    await preferencesFile().parent.create(recursive: true);
    await preferencesFile().writeAsString(jsonEncode({'app_locale': 1}));

    await expectLater(
      backend().read('app_locale'),
      throwsA(isA<FormatException>()),
    );
  });
}

/// Fails the first clear, as a platform channel error would.
base class _ClearFailingPreferences extends InMemorySharedPreferencesAsync {
  _ClearFailingPreferences(super.data) : super.withData();

  bool _failed = false;

  @override
  Future<bool> clear(
    ClearPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) {
    if (!_failed) {
      _failed = true;
      throw StateError('preferences unavailable');
    }
    return super.clear(parameters, options);
  }
}
