import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/auth_session_store.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/features/settings/repositories/server_settings_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  group('ServerSettingsRepository', () {
    test('loads the stored server and user', () async {
      final storage = SecureStorageService();
      await storage.setServerUrl('https://endurain.example.test');
      final sessionStore = AuthSessionStore(storage: storage);
      await _signIn(sessionStore, username: 'joao');

      final repository = ServerSettingsRepository(
        storage: storage,
        authService: AuthService(storage: storage, sessionStore: sessionStore),
        sessionStore: sessionStore,
        logoutAndDeleteLocalData: () async => true,
      );

      final settings = await repository.loadSettings();

      expect(settings.serverUrl, 'https://endurain.example.test');
      expect(settings.username, 'joao');
    });

    test('shows no username once the session is cleared', () async {
      final storage = SecureStorageService();
      final sessionStore = AuthSessionStore(storage: storage);
      await _signIn(sessionStore, username: 'joao');
      final repository = ServerSettingsRepository(
        storage: storage,
        authService: AuthService(storage: storage, sessionStore: sessionStore),
        sessionStore: sessionStore,
        logoutAndDeleteLocalData: () async => true,
      );

      await repository.logout();

      expect((await repository.loadSettings()).username, isNull);
    });

    test(
      'does not show the previous account after a sign-in without a name',
      () async {
        final storage = SecureStorageService();
        final sessionStore = AuthSessionStore(storage: storage);
        await _signIn(sessionStore, username: 'joao');
        await sessionStore.clear();
        await _signIn(sessionStore);
        final repository = ServerSettingsRepository(
          storage: storage,
          authService: AuthService(
            storage: storage,
            sessionStore: sessionStore,
          ),
          sessionStore: sessionStore,
          logoutAndDeleteLocalData: () async => true,
        );

        expect((await repository.loadSettings()).username, isNull);
      },
    );

    test('delegates logout and delete local data', () async {
      final storage = SecureStorageService();
      var calls = 0;
      final repository = ServerSettingsRepository(
        storage: storage,
        authService: AuthService(storage: storage),
        sessionStore: AuthSessionStore(storage: storage),
        logoutAndDeleteLocalData: () async {
          calls++;
          return false;
        },
      );

      expect(await repository.logoutAndDeleteLocalData(), isFalse);
      expect(calls, 1);
    });
  });
}

Future<void> _signIn(AuthSessionStore store, {String? username}) {
  return store.saveSession(
    origin: 'https://endurain.example.test',
    accessToken: 'access',
    refreshToken: 'refresh',
    sessionId: 'session',
    accountId: '42',
    username: username,
    expiresInSeconds: 3600,
  );
}
