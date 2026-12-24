import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fake [FlutterSecureStorage] whose [read] always throws.
class _ThrowingStorage extends Fake implements FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    throw Exception('keychain unavailable');
  }
}

/// Fake [FlutterSecureStorage] whose [readAll] always throws.
class _ThrowingReadAllStorage extends Fake implements FlutterSecureStorage {
  @override
  Future<Map<String, String>> readAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    throw Exception('keychain unavailable');
  }
}

/// Fake [FlutterSecureStorage] whose [write] always throws.
class _ThrowingWriteStorage extends Fake implements FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => null;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    throw Exception('keychain write failed');
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    throw Exception('keychain delete failed');
  }
}

/// Fake [FlutterSecureStorage] that fails the first [write] (simulating a stale
/// keychain item with mismatched accessibility) but succeeds on the retry after
/// the key is deleted.
class _StaleItemStorage extends Fake implements FlutterSecureStorage {
  _StaleItemStorage({this.failRewrite = false});

  /// The write after the stale item is deleted fails too.
  final bool failRewrite;

  final Map<String, String?> values = {};
  int writeAttempts = 0;
  int deleteCalls = 0;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    writeAttempts++;
    if (writeAttempts == 1) {
      throw Exception('errSecDuplicateItem');
    }
    if (failRewrite && writeAttempts == 2) {
      throw Exception('keychain write failed');
    }
    values[key] = value;
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    deleteCalls++;
    values.remove(key);
  }
}

/// Fake [FlutterSecureStorage] whose [delete] of [failingKey] throws.
class _FailingDeleteStorage extends Fake implements FlutterSecureStorage {
  _FailingDeleteStorage({required this.failingKey});

  final String failingKey;
  final Map<String, String> values = {};

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (key == failingKey) throw Exception('keychain delete failed');
    values.remove(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  group('SecureStorageService', () {
    test('clears only auth tokens', () async {
      final storage = SecureStorageService();
      await storage.setServerUrl('https://example.test');
      await storage.write(key: 'access_token', value: 'access-1');
      await storage.write(key: 'refresh_token', value: 'refresh-1');
      await storage.write(key: 'session_id', value: 'session-1');
      await storage.write(
        key: 'access_token_expires_at',
        value: DateTime.now().toUtc().toIso8601String(),
      );

      await storage.clearAuthTokens();

      expect(await storage.getServerUrl(), 'https://example.test');
      expect(await storage.getAccessToken(), isNull);
      expect(await storage.getRefreshToken(), isNull);
      expect(await storage.read(key: 'session_id'), isNull);
      expect(await storage.read(key: 'access_token_expires_at'), isNull);
    });

    test('clearLegacyAuthTokens removes the legacy username key', () async {
      final storage = SecureStorageService();
      await storage.write(key: 'username', value: 'joao');
      await storage.setServerUrl('https://example.test');

      await storage.clearLegacyAuthTokens();

      expect(await storage.read(key: 'username'), isNull);
      expect(await storage.getServerUrl(), 'https://example.test');
    });

    test('read returns null for a missing key', () async {
      final storage = SecureStorageService();

      expect(await storage.read(key: 'nonexistent_key'), isNull);
    });

    test('read throws secureStorageReadFailed on platform exception', () async {
      final storage = SecureStorageService(storage: _ThrowingStorage());

      expect(
        () => storage.read(key: 'any_key'),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.secureStorageReadFailed,
          ),
        ),
      );
    });

    test(
      'getAccessToken throws secureStorageReadFailed on platform exception',
      () async {
        final storage = SecureStorageService(storage: _ThrowingStorage());

        expect(
          storage.getAccessToken,
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              AppErrorCode.secureStorageReadFailed,
            ),
          ),
        );
      },
    );

    test(
      'getServerUrl throws secureStorageReadFailed on platform exception',
      () async {
        final storage = SecureStorageService(storage: _ThrowingStorage());

        expect(
          storage.getServerUrl,
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              AppErrorCode.secureStorageReadFailed,
            ),
          ),
        );
      },
    );

    test('write throws secureStorageWriteFailed on platform exception', () {
      final storage = SecureStorageService(storage: _ThrowingWriteStorage());

      expect(
        () => storage.write(key: 'k', value: 'v'),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.secureStorageWriteFailed,
          ),
        ),
      );
    });

    test('write self-heals by deleting a stale item and retrying', () async {
      final fake = _StaleItemStorage();
      final storage = SecureStorageService(storage: fake);

      await storage.write(key: 'k', value: 'v');

      expect(fake.deleteCalls, 1);
      expect(fake.writeAttempts, 2);
      expect(fake.values['k'], 'v');
    });

    test('a failed self-heal rewrite puts the stale value back', () async {
      final fake = _StaleItemStorage(failRewrite: true)..values['k'] = 'old';
      final storage = SecureStorageService(storage: fake);

      await expectLater(
        storage.write(key: 'k', value: 'new'),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.secureStorageWriteFailed,
          ),
        ),
      );

      expect(fake.deleteCalls, 1);
      expect(fake.values['k'], 'old');
    });

    test('clearAuthTokens attempts every key when one delete fails', () async {
      final fake = _FailingDeleteStorage(failingKey: 'auth_session_v2')
        ..values.addAll({
          'auth_session_v2': 'session',
          'access_token': 'access',
          'refresh_token': 'refresh',
          'session_id': 'id',
          'access_token_expires_at': 'later',
          'device_id': 'device',
        });
      final storage = SecureStorageService(storage: fake);

      await expectLater(
        storage.clearAuthTokens(),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.secureStorageDeleteFailed,
          ),
        ),
      );

      expect(
        fake.values.keys,
        unorderedEquals(['auth_session_v2', 'device_id']),
      );
    });

    group('server URL mirror', () {
      test('falls back to the mirror when secure storage throws', () async {
        final backend = _MemoryBackend();
        final preferences = AppPreferencesStore(backend: backend);
        await preferences.write(
          key: 'server_url',
          value: 'https://mirror.test',
        );
        final storage = SecureStorageService(
          storage: _ThrowingStorage(),
          preferences: preferences,
        );

        expect(await storage.getServerUrl(), 'https://mirror.test');
      });

      test(
        'records a breadcrumb when the fallback hides a read failure',
        () async {
          final preferences = AppPreferencesStore(backend: _MemoryBackend());
          await preferences.write(
            key: 'server_url',
            value: 'https://mirror.test',
          );
          final diagnostics = _RecordingDiagnostics();
          final storage = SecureStorageService(
            storage: _ThrowingStorage(),
            preferences: preferences,
            diagnostics: diagnostics,
          );

          await storage.getServerUrl();

          expect(diagnostics.events, [
            DiagnosticsEvents.secureStorageServerUrlFallback,
          ]);
          expect(diagnostics.details.single, {
            'errorType': Exception('x').runtimeType.toString(),
          });
        },
      );

      test('falls back to the mirror when the secure value is gone', () async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{});
        final preferences = AppPreferencesStore(backend: _MemoryBackend());
        await preferences.write(
          key: 'server_url',
          value: 'https://mirror.test',
        );
        final storage = SecureStorageService(preferences: preferences);

        expect(await storage.getServerUrl(), 'https://mirror.test');
      });

      test('prefers the secure value over the mirror', () async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{
          'server_url': 'https://secure.test',
        });
        final preferences = AppPreferencesStore(backend: _MemoryBackend());
        await preferences.write(
          key: 'server_url',
          value: 'https://mirror.test',
        );
        final storage = SecureStorageService(preferences: preferences);

        expect(await storage.getServerUrl(), 'https://secure.test');
      });

      test('rethrows the read failure when the mirror is empty', () {
        final storage = SecureStorageService(
          storage: _ThrowingStorage(),
          preferences: AppPreferencesStore(backend: _MemoryBackend()),
        );

        expect(
          storage.getServerUrl,
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              AppErrorCode.secureStorageReadFailed,
            ),
          ),
        );
      });

      test('setServerUrl writes both stores', () async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{});
        final backend = _MemoryBackend();
        final storage = SecureStorageService(
          preferences: AppPreferencesStore(backend: backend),
        );

        await storage.setServerUrl('https://example.test');

        expect(await storage.read(key: 'server_url'), 'https://example.test');
        expect(await backend.read('server_url'), 'https://example.test');
      });

      test('setServerUrl succeeds when the mirror write fails', () async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{});
        final storage = SecureStorageService(
          preferences: AppPreferencesStore(backend: _FailingBackend()),
        );

        await storage.setServerUrl('https://example.test');

        expect(await storage.read(key: 'server_url'), 'https://example.test');
      });

      test('clearAuthTokens keeps the mirrored server URL', () async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{});
        final backend = _MemoryBackend();
        final storage = SecureStorageService(
          preferences: AppPreferencesStore(backend: backend),
        );
        await storage.setServerUrl('https://example.test');

        await storage.clearAuthTokens();

        expect(await storage.getServerUrl(), 'https://example.test');
      });
    });

    test('deleteAllScoped reports storage it cannot read', () async {
      final storage = SecureStorageService(
        storage: _ThrowingReadAllStorage(),
        preferences: AppPreferencesStore(backend: _MemoryBackend()),
      );

      await expectLater(
        storage.deleteAllScoped(prefix: 'health_connected'),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.secureStorageReadFailed,
          ),
        ),
      );
    });

    test('resetAll removes every secure value', () async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{
        'a': '1',
        'b': '2',
      });
      final storage = SecureStorageService(
        preferences: AppPreferencesStore(backend: _MemoryBackend()),
      );

      await storage.resetAll();

      expect(await storage.read(key: 'a'), isNull);
      expect(await storage.read(key: 'b'), isNull);
    });

    test('delete throws secureStorageDeleteFailed on platform exception', () {
      final storage = SecureStorageService(storage: _ThrowingWriteStorage());

      expect(
        () => storage.delete(key: 'k'),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.secureStorageDeleteFailed,
          ),
        ),
      );
    });
  });
}

class _MemoryBackend implements AppPreferencesBackend {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<void> deleteWhere(bool Function(String key) test) async =>
      _values.removeWhere((key, _) => test(key));
}

class _FailingBackend implements AppPreferencesBackend {
  @override
  Future<String?> read(String key) async => throw StateError('unavailable');

  @override
  Future<void> write(String key, String value) async =>
      throw StateError('unavailable');

  @override
  Future<void> delete(String key) async => throw StateError('unavailable');

  @override
  Future<void> deleteWhere(bool Function(String key) test) async =>
      throw StateError('unavailable');
}

class _RecordingDiagnostics implements DiagnosticsRecorder {
  final events = <String>[];
  final details = <Map<String, Object?>>[];

  @override
  void recordBreadcrumbSync(
    String event, {
    Map<String, Object?> details = const {},
  }) {
    events.add(event);
    this.details.add(details);
  }

  @override
  void recordErrorSync(
    Object error,
    StackTrace stackTrace, {
    String source = DiagnosticsSources.uncaught,
  }) {}
}
