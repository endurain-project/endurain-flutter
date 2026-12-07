import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/features/auth/models/sign_up_result.dart';
import 'package:endurain/features/auth/services/sign_up_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('SignUpService.requestSignUp', () {
    test('sends the account normalized and returns the next step', () async {
      late http.Request sent;
      final service = _service((request) async {
        sent = request;
        return http.Response('{"next_step":"await_approval"}', 200);
      });

      final result = await service.requestSignUp(
        serverUrl: 'https://Example.test/',
        name: ' Alex Smith ',
        username: ' Alex.S ',
        email: ' Alex@Example.COM ',
        password: 'correct horse',
        preferredLanguage: 'pt-PT',
      );

      expect(sent.method, 'POST');
      expect(
        sent.url.toString(),
        'https://example.test${ApiEndpoints.defaults.signUpRequestEndpoint}',
      );
      expect(sent.headers['content-type'], startsWith('application/json'));
      expect(jsonDecode(sent.body), {
        'name': 'Alex Smith',
        'username': 'alex.s',
        'email': 'alex@example.com',
        'password': 'correct horse',
        'preferred_language': 'pt-PT',
      });
      expect(result.nextStep, SignUpNextStep.awaitApproval);
      expect(result.username, 'alex.s');
      expect(result.email, 'alex@example.com');
    });

    test('leaves the password out when the email link chooses it', () async {
      late Map<String, dynamic> body;
      final service = _service((request) async {
        body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response('{"next_step":"check_email"}', 200);
      });

      final result = await service.requestSignUp(
        serverUrl: 'https://example.test',
        name: 'Alex',
        username: 'alex',
        email: 'alex@example.com',
        password: null,
        preferredLanguage: 'en',
      );

      expect(body.containsKey('password'), isFalse);
      expect(result.nextStep, SignUpNextStep.checkEmail);
    });

    test('reads every documented next step', () async {
      for (final step in SignUpNextStep.values) {
        final service = _service(
          (_) async => http.Response('{"next_step":"${step.wireValue}"}', 200),
        );
        final result = await service.requestSignUp(
          serverUrl: 'https://example.test',
          name: 'Alex',
          username: 'alex',
          email: 'alex@example.com',
          password: 'secret123',
          preferredLanguage: 'en',
        );
        expect(result.nextStep, step);
      }
    });

    test('refuses a next step it does not know', () async {
      final service = _service(
        (_) async => http.Response('{"next_step":"call_us"}', 200),
      );

      await expectLater(
        _signUp(service),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.signUpStepUnsupported,
          ),
        ),
      );
    });

    test('reports a refusal with its status and the server reason', () async {
      final service = _service(
        (_) async => http.Response(
          '{"type":"urn:endurain:error:conflict",'
          '"detail":"That username is already taken"}',
          409,
        ),
      );

      await expectLater(
        _signUp(service),
        throwsA(
          isA<AppException>()
              .having((e) => e.code, 'code', AppErrorCode.signUpFailed)
              .having((e) => e.statusCode, 'statusCode', 409)
              .having(
                (e) => e.details,
                'details',
                'That username is already taken',
              ),
        ),
      );
    });

    test('reports an unreachable server as a typed error', () async {
      final service = _service(
        (_) async => throw const SocketException('Connection refused'),
      );

      await expectLater(
        _signUp(service),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.networkUnavailable,
          ),
        ),
      );
    });

    test('refuses plain HTTP to an origin that requires HTTPS', () async {
      final service = SignUpService(
        http: BaseHttpClient(
          httpClient: MockClient((_) async => fail('No request expected')),
        ),
        config: const AppConfig(cloudBaseUrl: 'https://example.test'),
      );

      await expectLater(
        service.requestSignUp(
          serverUrl: 'http://example.test',
          name: 'Alex',
          username: 'alex',
          email: 'alex@example.com',
          password: 'secret123',
          preferredLanguage: 'en',
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.insecureTransportNotAllowed,
          ),
        ),
      );
    });
  });

  group('SignUpService.resendVerification', () {
    test('posts the address the sign-up used', () async {
      late http.Request sent;
      final service = _service((request) async {
        sent = request;
        return http.Response('{"next_step":"check_email"}', 200);
      });

      await service.resendVerification(
        serverUrl: 'https://example.test',
        email: ' Alex@Example.com',
      );

      expect(
        sent.url.toString(),
        'https://example.test${ApiEndpoints.defaults.signUpResendEndpoint}',
      );
      expect(jsonDecode(sent.body), {'email': 'alex@example.com'});
    });

    test('reports a refusal as a resend failure', () async {
      final service = _service(
        (_) async => http.Response('{"detail":"Slow down"}', 429),
      );

      await expectLater(
        service.resendVerification(
          serverUrl: 'https://example.test',
          email: 'alex@example.com',
        ),
        throwsA(
          isA<AppException>()
              .having((e) => e.code, 'code', AppErrorCode.signUpResendFailed)
              .having((e) => e.statusCode, 'statusCode', 429),
        ),
      );
    });
  });
}

SignUpService _service(MockClientHandler handler) =>
    SignUpService(http: BaseHttpClient(httpClient: MockClient(handler)));

Future<SignUpResult> _signUp(SignUpService service) => service.requestSignUp(
  serverUrl: 'https://example.test',
  name: 'Alex',
  username: 'alex',
  email: 'alex@example.com',
  password: 'secret123',
  preferredLanguage: 'en',
);
