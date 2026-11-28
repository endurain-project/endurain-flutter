import 'dart:async';
import 'dart:convert';

import 'package:endurain/core/models/server_settings.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/auth/controllers/sign_up_controller.dart';
import 'package:endurain/features/auth/screens/sign_up_screen.dart';
import 'package:endurain/features/auth/services/sign_up_service.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/widget_test_app.dart';

void main() {
  final l10n = AppLocalizationsEn();

  setUp(() => PlatformUtils.debugIsApplePlatformOverride = false);
  tearDown(PlatformUtils.debugResetOverrides);

  group('SignUpScreen', () {
    testWidgets('checks the form before sending anything', (tester) async {
      final controller = _controller(
        (_) async => fail('Invalid input must not reach the server.'),
      );
      await tester.pumpWidget(_app(controller));

      await _fill(
        tester,
        l10n,
        username: 'alex smith',
        email: 'alex@example',
        password: 'short',
        confirm: 'other',
      );
      await _tapSubmit(tester, l10n);

      expect(find.text(l10n.signUpInvalidUsername), findsOneWidget);
      expect(find.text(l10n.signUpInvalidEmail), findsOneWidget);
      expect(find.text(l10n.signUpPasswordTooShort(10)), findsOneWidget);
      expect(find.text(l10n.passwordsDoNotMatch), findsOneWidget);
      controller.dispose();
    });

    testWidgets('signs up with a password and says the account is ready', (
      tester,
    ) async {
      Map<String, dynamic>? body;
      final controller = _controller((request) async {
        body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response('{"next_step":"sign_in"}', 200);
      });
      await tester.pumpWidget(_app(controller));

      await _fill(tester, l10n);
      await _tapSubmit(tester, l10n);

      expect(body?['password'], 'secret1234');
      expect(body?['preferred_language'], 'en');
      expect(find.text(l10n.signUpReady), findsOneWidget);
      expect(find.text(l10n.signUpBackToLogin), findsOneWidget);
      expect(find.text(l10n.signUpResendVerification), findsNothing);
      controller.dispose();
    });

    testWidgets('says the account awaits approval', (tester) async {
      final controller = _controller(
        (_) async => http.Response('{"next_step":"await_approval"}', 200),
      );
      await tester.pumpWidget(_app(controller));

      await _fill(tester, l10n);
      await _tapSubmit(tester, l10n);

      expect(find.text(l10n.signUpAwaitApproval), findsOneWidget);
      controller.dispose();
    });

    testWidgets('leaves the password to the email link and offers a resend', (
      tester,
    ) async {
      final paths = <String>[];
      final controller = _controller((request) async {
        paths.add(request.url.path);
        return http.Response('{"next_step":"check_email"}', 200);
      }, requireEmailVerification: true);
      await tester.pumpWidget(_app(controller));

      expect(find.text(l10n.signUpPasswordFromEmail), findsOneWidget);
      expect(find.widgetWithText(TextFormField, l10n.password), findsNothing);

      await _fill(tester, l10n, password: null);
      await _tapSubmit(tester, l10n);

      expect(
        find.text(l10n.signUpCheckEmail('alex@example.com')),
        findsOneWidget,
      );
      await tester.tap(find.text(l10n.signUpResendVerification));
      await tester.pumpAndSettle();

      expect(paths.last, endsWith('/public/sign-up/resend'));
      expect(find.text(l10n.signUpResendSent), findsOneWidget);
      controller.dispose();
    });

    testWidgets('sends one request for a double tap', (tester) async {
      var requests = 0;
      final response = Completer<http.Response>();
      final controller = _controller((_) {
        requests++;
        return response.future;
      });
      await tester.pumpWidget(_app(controller));

      await _fill(tester, l10n);
      final submit = find.widgetWithText(
        FilledButton,
        l10n.signUpCreateAccount,
      );
      await tester.ensureVisible(submit);
      // The second tap lands while the first request is still in flight.
      await tester.tap(submit);
      await tester.tap(submit, warnIfMissed: false);
      response.complete(http.Response('{"next_step":"sign_in"}', 200));
      await tester.pumpAndSettle();

      expect(requests, 1);
      expect(find.text(l10n.signUpReady), findsOneWidget);
      controller.dispose();
    });

    testWidgets('a failed resend does not say the account was not created', (
      tester,
    ) async {
      final controller = _controller((request) async {
        if (request.url.path.endsWith('/resend')) {
          return http.Response('{"detail":"Mail is down"}', 503);
        }
        return http.Response('{"next_step":"check_email"}', 200);
      }, requireEmailVerification: true);
      await tester.pumpWidget(_app(controller));

      await _fill(tester, l10n, password: null);
      await _tapSubmit(tester, l10n);
      await tester.tap(find.text(l10n.signUpResendVerification));
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorSignUpResendFailed), findsOneWidget);
      expect(find.textContaining(l10n.errorSignUpFailed), findsNothing);
      controller.dispose();
    });

    testWidgets('shows why the server refused and keeps the form', (
      tester,
    ) async {
      final controller = _controller(
        (_) async => http.Response('{"detail":"Taken"}', 409),
      );
      await tester.pumpWidget(_app(controller));

      await _fill(tester, l10n);
      await _tapSubmit(tester, l10n);

      expect(find.text(l10n.errorSignUpUsernameTaken), findsOneWidget);
      await tester.tap(find.text(l10n.ok));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextFormField, 'alex'), findsOneWidget);
      controller.dispose();
    });
  });
}

Widget _app(SignUpController controller) =>
    TestMaterialApp(child: SignUpScreen(controller: controller));

SignUpController _controller(
  MockClientHandler handler, {
  bool requireEmailVerification = false,
}) {
  return SignUpController(
    signUpService: SignUpService(
      http: BaseHttpClient(httpClient: MockClient(handler)),
    ),
    serverUrl: 'https://example.test',
    serverSettings: ServerSettings.fromJson({
      'signup_enabled': true,
      'signup_require_email_verification': requireEmailVerification,
      'password_length_regular_users': 10,
    }),
  );
}

Future<void> _fill(
  WidgetTester tester,
  AppLocalizationsEn l10n, {
  String username = 'alex',
  String email = 'alex@example.com',
  String? password = 'secret1234',
  String? confirm,
}) async {
  await tester.enterText(
    find.widgetWithText(TextFormField, l10n.signUpName),
    'Alex',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, l10n.username),
    username,
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, l10n.signUpEmail),
    email,
  );
  if (password != null) {
    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.password),
      password,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.signUpConfirmPassword),
      confirm ?? password,
    );
  }
}

Future<void> _tapSubmit(WidgetTester tester, AppLocalizationsEn l10n) async {
  final submit = find.widgetWithText(FilledButton, l10n.signUpCreateAccount);
  await tester.ensureVisible(submit);
  await tester.tap(submit);
  await tester.pumpAndSettle();
}
