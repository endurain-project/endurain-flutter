import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/auth/server_version_service.dart';
import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/server_version.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/core/utils/server_url_resolver.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  ServerVersionService serviceAnswering(http.Response response) {
    return ServerVersionService(
      urlResolver: ServerUrlResolver(
        storage: SecureStorageService(),
        config: AppConfig.defaults,
      ),
      client: BaseHttpClient(
        httpClient: MockClient((request) async {
          expect(request.url.path, ApiEndpoints.defaults.aboutEndpoint);
          return response;
        }),
      ),
    );
  }

  group('ServerVersionService.getServerVersion', () {
    test('reads the version from the server it is given', () async {
      final service = serviceAnswering(
        http.Response(
          '{"name":"Endurain API","version":"v2027.1.0-beta1",'
          '"license":{"name":"AGPL-3.0"}}',
          200,
        ),
      );

      final version = await service.getServerVersion(
        serverUrl: 'https://example.test',
      );

      expect(version, const ServerVersion(2027, 1, 0));
    });

    test('falls back to the stored server URL', () async {
      final storage = SecureStorageService();
      await storage.setServerUrl('https://stored.test');
      final service = ServerVersionService(
        urlResolver: ServerUrlResolver(
          storage: storage,
          config: AppConfig.defaults,
        ),
        client: BaseHttpClient(
          httpClient: MockClient((request) async {
            expect(request.url.origin, 'https://stored.test');
            return http.Response('{"version":"v0.21.0"}', 200);
          }),
        ),
      );

      expect(await service.getServerVersion(), const ServerVersion(0, 21, 0));
    });

    test('a version it cannot read is an unexpected response', () async {
      final service = serviceAnswering(
        http.Response('{"version":"nightly"}', 200),
      );

      await expectLater(
        service.getServerVersion(serverUrl: 'https://example.test'),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.unexpectedResponseFormat,
          ),
        ),
      );
    });

    test('a refused request is a server settings failure', () async {
      final service = serviceAnswering(
        http.Response('{"detail":"unavailable"}', 503),
      );

      await expectLater(
        service.getServerVersion(serverUrl: 'https://example.test'),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.fetchServerSettingsFailed,
          ),
        ),
      );
    });
  });

  group('ServerVersionService.ensureSupported', () {
    test('passes for a supported server', () async {
      final service = serviceAnswering(
        http.Response('{"version":"v2027.1.0"}', 200),
      );

      await service.ensureSupported(serverUrl: 'https://example.test');
    });

    test('refuses an older server and names its version', () async {
      final service = serviceAnswering(
        http.Response('{"version":"v0.22.3"}', 200),
      );

      await expectLater(
        service.ensureSupported(serverUrl: 'https://example.test'),
        throwsA(
          isA<AppException>()
              .having(
                (error) => error.code,
                'code',
                AppErrorCode.serverVersionUnsupported,
              )
              .having((error) => error.details, 'details', '0.22.3'),
        ),
      );
    });
  });
}
