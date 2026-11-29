import 'package:endurain/core/auth/auth_service.dart';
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
      await storage.setUsername('joao');

      final repository = ServerSettingsRepository(
        storage: storage,
        authService: AuthService(storage: storage),
        logoutAndDeleteLocalData: () async => true,
      );

      final settings = await repository.loadSettings();

      expect(settings.serverUrl, 'https://endurain.example.test');
      expect(settings.username, 'joao');
    });

    test('delegates logout and delete local data', () async {
      final storage = SecureStorageService();
      var calls = 0;
      final repository = ServerSettingsRepository(
        storage: storage,
        authService: AuthService(storage: storage),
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
