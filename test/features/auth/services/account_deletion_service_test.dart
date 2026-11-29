import 'dart:convert';

import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/auth_session_store.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/features/auth/services/account_deletion_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  group('AccountDeletionService.loadRequirements', () {
    test('reads whether the account has a password and MFA', () async {
      final requests = <http.Request>[];
      final service = await _service((request) async {
        requests.add(request);
        return _json({'has_local_password': true, 'mfa_enabled': true}, 200);
      });

      final requirements = await service.loadRequirements();

      expect(requirements.hasLocalPassword, isTrue);
      expect(requirements.mfaEnabled, isTrue);
      expect(requests.single.method, 'GET');
      expect(
        requests.single.url.toString(),
        'https://example.test/api/v1/profile',
      );
    });

    test('rejects a profile without the flags', () async {
      final service = await _service(
        (_) async => _json({'username': 'joao'}, 200),
      );

      await expectLater(
        service.loadRequirements(),
        _throwsCode(AppErrorCode.unexpectedResponseFormat),
      );
    });

    test('reports a failed read as a load failure', () async {
      final service = await _service((_) async => http.Response('', 500));

      await expectLater(
        service.loadRequirements(),
        _throwsCode(AppErrorCode.accountDeletionLoadFailed),
      );
    });

    test('reports an unreachable server as a load failure', () async {
      final service = await _service(
        (_) async => throw http.ClientException('offline'),
      );

      await expectLater(
        service.loadRequirements(),
        _throwsCode(AppErrorCode.accountDeletionLoadFailed),
      );
    });
  });

  group('AccountDeletionService.deleteAccount', () {
    test(
      'confirms with the password and MFA code and accepts the 202',
      () async {
        final requests = <http.Request>[];
        final service = await _service((request) async {
          requests.add(request);
          return _json({'id': 'job-1', 'kind': 'user_deletion'}, 202);
        });

        await service.deleteAccount(password: 'secret', mfaCode: '123456');

        expect(requests.single.method, 'POST');
        expect(
          requests.single.url.toString(),
          'https://example.test/api/v1/profile/delete-account',
        );
        expect(requests.single.headers['Authorization'], 'Bearer access-1');
        expect(jsonDecode(requests.single.body), {
          'step_up': {'current_password': 'secret', 'mfa_code': '123456'},
        });
      },
    );

    test('sends no MFA code for an account without MFA', () async {
      final requests = <http.Request>[];
      final service = await _service((request) async {
        requests.add(request);
        return _json({'id': 'job-1'}, 202);
      });

      await service.deleteAccount(password: 'secret');

      expect(jsonDecode(requests.single.body), {
        'step_up': {'current_password': 'secret'},
      });
    });

    final refusals = <String, (int, String, AppErrorCode)>{
      'a refused password or code': (
        403,
        'urn:endurain:error:step-up-failed',
        AppErrorCode.accountDeletionStepUpFailed,
      ),
      'the only administrator': (
        409,
        'urn:endurain:error:last-administrator',
        AppErrorCode.accountDeletionLastAdministrator,
      ),
      'a deletion already pending': (
        409,
        'urn:endurain:error:conflict',
        AppErrorCode.accountDeletionAlreadyPending,
      ),
      'any other refusal': (
        500,
        'about:blank',
        AppErrorCode.accountDeletionFailed,
      ),
    };
    for (final MapEntry(key: name, value: (status, type, code))
        in refusals.entries) {
      test('maps $name to its error', () async {
        final service = await _service(
          (_) async => _json({
            'type': type,
            'title': 'Refused',
            'status': status,
            'detail': 'Refused',
          }, status),
        );

        await expectLater(
          service.deleteAccount(password: 'secret'),
          _throwsCode(code),
        );
      });
    }

    test('reports an unreachable server without its raw text', () async {
      final service = await _service(
        (_) async => throw http.ClientException('Connection refused'),
      );

      await expectLater(
        service.deleteAccount(password: 'secret'),
        _throwsCode(AppErrorCode.accountDeletionFailed),
      );
    });
  });

  group('AccountDeletionService.webAccountSettingsUri', () {
    test('points at the web app security settings of the server', () async {
      final service = await _service((_) async => http.Response('', 500));

      expect(
        await service.webAccountSettingsUri(),
        Uri.parse('https://example.test/settings/security'),
      );
    });

    test('needs a signed-in server', () async {
      final storage = SecureStorageService();
      final service = AccountDeletionService(
        apiClient: ApiClient(
          storage: storage,
          authService: AuthService(storage: storage),
        ),
        endpoints: ApiEndpoints.defaults,
        config: AppConfig.defaults,
        readServerOrigin: () async => null,
      );

      await expectLater(
        service.webAccountSettingsUri(),
        _throwsCode(AppErrorCode.notAuthenticated),
      );
    });
  });
}

Matcher _throwsCode(AppErrorCode code) =>
    throwsA(isA<AppException>().having((e) => e.code, 'code', code));

http.Response _json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

/// A service on a signed-in session at `https://example.test` whose requests
/// [handler] answers.
Future<AccountDeletionService> _service(MockClientHandler handler) async {
  final storage = SecureStorageService();
  final sessionStore = AuthSessionStore(storage: storage);
  await sessionStore.saveSession(
    origin: 'https://example.test',
    accessToken: 'access-1',
    refreshToken: 'refresh-1',
    sessionId: 'session-1',
    accountId: '42',
    expiresInSeconds: 3600,
  );
  return AccountDeletionService(
    apiClient: ApiClient(
      storage: storage,
      authService: AuthService(storage: storage),
      baseClient: BaseHttpClient(httpClient: MockClient(handler)),
    ),
    endpoints: ApiEndpoints.defaults,
    config: AppConfig.defaults,
    readServerOrigin: sessionStore.getAuthenticatedOrigin,
  );
}
