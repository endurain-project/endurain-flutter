import 'dart:async';
import 'dart:convert';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/server_settings.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/features/auth/controllers/sign_up_controller.dart';
import 'package:endurain/features/auth/models/sign_up_result.dart';
import 'package:endurain/features/auth/services/sign_up_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('SignUpController', () {
    test('asks for a password unless the email link chooses it', () {
      final withPassword = _controller(_settings(), (_) async => fail('none'));
      final fromEmail = _controller(
        _settings(requireEmailVerification: true),
        (_) async => fail('none'),
      );

      expect(withPassword.passwordRequired, isTrue);
      expect(withPassword.passwordMinLength, 10);
      expect(fromEmail.passwordRequired, isFalse);

      withPassword.dispose();
      fromEmail.dispose();
    });

    test('creates the account and holds what happens next', () async {
      final bodies = <Map<String, dynamic>>[];
      final controller = _controller(_settings(), (request) async {
        bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response('{"next_step":"sign_in"}', 200);
      });

      await _submit(controller);

      expect(controller.isLoading, isFalse);
      expect(controller.result?.nextStep, SignUpNextStep.signIn);
      expect(controller.result?.username, 'alex');
      expect(bodies.single['password'], 'secret1234');
      controller.dispose();
    });

    test('drops the typed password when the email link chooses it', () async {
      final bodies = <Map<String, dynamic>>[];
      final controller = _controller(
        _settings(requireEmailVerification: true),
        (request) async {
          bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response('{"next_step":"check_email"}', 200);
        },
      );

      await _submit(controller);

      expect(bodies.single.containsKey('password'), isFalse);
      expect(controller.result?.nextStep, SignUpNextStep.checkEmail);
      controller.dispose();
    });

    test('is loading while the request is in flight', () async {
      final response = Completer<http.Response>();
      final controller = _controller(_settings(), (_) => response.future);

      final submitted = _submit(controller);
      expect(controller.isLoading, isTrue);

      response.complete(http.Response('{"next_step":"sign_in"}', 200));
      await submitted;
      expect(controller.isLoading, isFalse);
      controller.dispose();
    });

    test('leaves its state alone when closed mid-request', () async {
      final response = Completer<http.Response>();
      final controller = _controller(_settings(), (_) => response.future);
      var notified = 0;
      controller.addListener(() => notified++);

      final submitted = _submit(controller);
      final before = notified;
      controller.dispose();
      response.complete(http.Response('{"next_step":"sign_in"}', 200));
      await submitted;

      expect(controller.result, isNull);
      expect(controller.isLoading, isTrue);
      expect(notified, before);
    });

    test('rethrows a refusal and keeps the form', () async {
      final controller = _controller(
        _settings(),
        (_) async => http.Response('{"detail":"Taken"}', 409),
      );

      await expectLater(
        _submit(controller),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.signUpFailed,
          ),
        ),
      );
      expect(controller.isLoading, isFalse);
      expect(controller.result, isNull);
      controller.dispose();
    });

    test(
      'resends the verification email to the address signed up with',
      () async {
        final requests = <http.Request>[];
        final controller = _controller(
          _settings(requireEmailVerification: true),
          (request) async {
            requests.add(request);
            return http.Response('{"next_step":"check_email"}', 200);
          },
        );
        await _submit(controller);

        await controller.resendVerification();

        expect(requests.last.url.path, endsWith('/public/sign-up/resend'));
        expect(jsonDecode(requests.last.body), {'email': 'alex@example.com'});
        expect(controller.isLoading, isFalse);
        controller.dispose();
      },
    );

    test('toggles password visibility', () {
      final controller = _controller(_settings(), (_) async => fail('none'));

      expect(controller.obscurePassword, isTrue);
      controller.setPasswordVisible(true);
      expect(controller.obscurePassword, isFalse);
      controller.dispose();
    });
  });
}

ServerSettings _settings({bool requireEmailVerification = false}) {
  return ServerSettings.fromJson({
    'signup_enabled': true,
    'signup_require_email_verification': requireEmailVerification,
    'password_length_regular_users': 10,
  });
}

SignUpController _controller(
  ServerSettings settings,
  MockClientHandler handler,
) {
  return SignUpController(
    signUpService: SignUpService(
      http: BaseHttpClient(httpClient: MockClient(handler)),
    ),
    serverUrl: 'https://example.test',
    serverSettings: settings,
  );
}

Future<void> _submit(SignUpController controller) => controller.submit(
  name: 'Alex',
  username: 'alex',
  email: 'alex@example.com',
  password: 'secret1234',
  preferredLanguage: 'en',
);
