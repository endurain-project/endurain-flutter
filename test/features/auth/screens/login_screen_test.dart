import 'dart:convert';

import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/auth/server_discovery_service.dart';
import 'package:endurain/core/auth/server_settings_service.dart';
import 'package:endurain/core/auth/server_version_service.dart';
import 'package:endurain/core/auth/sso_service.dart';
import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/models/server_settings.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/core/services/platform/url_launcher_service.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/core/utils/server_url_resolver.dart';
import 'package:endurain/features/auth/controllers/login_controller.dart';
import 'package:endurain/features/auth/controllers/sign_up_controller.dart';
import 'package:endurain/features/auth/screens/login_screen.dart';
import 'package:endurain/features/auth/services/auth_coordinator.dart';
import 'package:endurain/features/auth/services/sign_up_service.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive_back_button.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_app_links_service.dart';
import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/fake_url_launcher_service.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();

  setUp(() {
    PlatformUtils.debugIsApplePlatformOverride = false;
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  tearDown(PlatformUtils.debugResetOverrides);

  group('LoginScreen', () {
    testWidgets('validates server URL before loading auth options', (
      tester,
    ) async {
      final controller = _controller(
        client: MockClient((request) async {
          fail('Network should not be called for invalid form input.');
        }),
      );

      await tester.pumpWidget(_loginScreen(controller: controller));

      await tester.enterText(find.byType(TextFormField), 'not a url');
      await tester.tap(find.text(l10n.next));
      await tester.pump();

      expect(find.text(l10n.invalidUrl), findsOneWidget);

      controller.dispose();
    });

    testWidgets('loads local login and SSO options from server settings', (
      tester,
    ) async {
      final controller = _controller(client: _authOptionsClient());

      await tester.pumpWidget(_loginScreen(controller: controller));

      await tester.enterText(find.byType(TextFormField), 'example.test');
      await tester.tap(find.text(l10n.next));
      await tester.pumpAndSettle();

      expect(find.text(l10n.username), findsOneWidget);
      expect(find.text(l10n.password), findsOneWidget);
      expect(find.text(l10n.showPassword), findsOneWidget);
      expect(find.text(l10n.ssoSignInWith('Keycloak')), findsOneWidget);
      // The server does not take sign-ups.
      expect(find.text(l10n.signUpLink), findsNothing);

      controller.dispose();
    });

    testWidgets(
      'clears the password, keeping the username, when going back to the '
      'server step',
      (tester) async {
        final controller = _controller(client: _authOptionsClient());
        await tester.pumpWidget(_loginScreen(controller: controller));
        await tester.enterText(find.byType(TextFormField), 'example.test');
        await tester.tap(find.text(l10n.next));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, l10n.username),
          'joao',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, l10n.password),
          'secret',
        );

        await tester.tap(find.byType(AdaptiveBackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.next));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(TextFormField, 'joao'), findsOneWidget);
        expect(find.widgetWithText(TextFormField, 'secret'), findsNothing);

        controller.dispose();
      },
    );

    testWidgets('signs in to the server the entered domain points to', (
      tester,
    ) async {
      final requestedHosts = <String>{};
      final signIns = <String>[];
      final controller = _controller(
        client: MockClient((request) async {
          requestedHosts.add(request.url.host);
          if (request.url.path == ApiEndpoints.defaults.tokenEndpoint) {
            signIns.add('${request.method} ${request.url.host}');
          }
          if (request.url.path ==
              ApiEndpoints.defaults.serverSettingsEndpoint) {
            return http.Response('{"local_login_enabled":true}', 200);
          }
          return http.Response('{"detail":"nope"}', 401);
        }),
        discoveryDocument: '{"url":"https://endurain.example.test"}',
      );
      await tester.pumpWidget(_loginScreen(controller: controller));

      await tester.enterText(find.byType(TextFormField), 'example.test');
      await tester.tap(find.text(l10n.next));
      await tester.pumpAndSettle();

      expect(
        find.text(l10n.loginDiscoveredServer('https://endurain.example.test')),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.username),
        'joao',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.password),
        'secret',
      );
      await tester.tap(find.widgetWithText(FilledButton, l10n.login));
      await tester.pumpAndSettle();

      expect(requestedHosts, {'endurain.example.test'});
      expect(signIns, ['POST endurain.example.test']);

      controller.dispose();
    });

    for (final (way, leave) in <(String, Future<void> Function(WidgetTester))>[
      ('its button', (tester) => tester.tap(find.text(l10n.signUpBackToLogin))),
      ('the back button', (tester) => tester.pageBack()),
    ]) {
      testWidgets(
        'signs up and comes back by $way with the username filled in',
        (tester) async {
          final client = MockClient((request) async {
            final path = request.url.path;
            if (path == ApiEndpoints.defaults.serverSettingsEndpoint) {
              return http.Response(
                '{"local_login_enabled":true,"signup_enabled":true,'
                '"password_length_regular_users":8}',
                200,
              );
            }
            if (path == ApiEndpoints.defaults.signUpRequestEndpoint) {
              return http.Response('{"next_step":"sign_in"}', 200);
            }
            fail('Unexpected request to ${request.url}');
          });
          final controller = _controller(client: client);

          await tester.pumpWidget(
            _loginScreen(controller: controller, signUpClient: client),
          );
          await tester.enterText(find.byType(TextFormField), 'example.test');
          await tester.tap(find.text(l10n.next));
          await tester.pumpAndSettle();

          await tester.ensureVisible(find.text(l10n.signUpLink));
          await tester.tap(find.text(l10n.signUpLink));
          await tester.pumpAndSettle();
          expect(find.text(l10n.signUpCreateAccount), findsWidgets);

          for (final (label, value) in [
            (l10n.signUpName, 'Alex'),
            (l10n.username, 'Alex'),
            (l10n.signUpEmail, 'alex@example.com'),
            (l10n.password, 'secret1234'),
            (l10n.signUpConfirmPassword, 'secret1234'),
          ]) {
            await tester.enterText(
              find.widgetWithText(TextFormField, label),
              value,
            );
          }
          final submit = find.widgetWithText(
            FilledButton,
            l10n.signUpCreateAccount,
          );
          await tester.ensureVisible(submit);
          await tester.tap(submit);
          await tester.pumpAndSettle();

          await leave(tester);
          await tester.pumpAndSettle();

          expect(find.text(l10n.signUpLink), findsOneWidget);
          expect(find.widgetWithText(TextFormField, 'alex'), findsOneWidget);
          controller.dispose();
        },
      );
    }

    testWidgets('fills in the server saved at the last sign-in', (
      tester,
    ) async {
      final controller = _controller(
        client: MockClient((_) async => fail('No request expected.')),
        loadSavedServerUrl: () async => 'http://example.test:8080',
      );

      await tester.pumpWidget(_loginScreen(controller: controller));
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(TextFormField, 'example.test:8080'),
        findsOneWidget,
      );
      expect(controller.serverScheme, 'http');
      expect(find.text('HTTP'), findsWidgets);
      controller.dispose();
    });

    testWidgets('uses the selected HTTP protocol for a self-hosted server', (
      tester,
    ) async {
      Uri? requestedUri;
      final controller = _controller(
        client: MockClient((request) async {
          requestedUri = request.url;
          return http.Response(
            '{"sso_enabled":false,"local_login_enabled":true}',
            200,
          );
        }),
      );

      await tester.pumpWidget(_loginScreen(controller: controller));
      await tester.enterText(find.byType(TextFormField), 'example.test');
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('HTTP').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.next));
      await tester.pumpAndSettle();
      expect(find.text(l10n.warnHttpServerUrlTitle), findsOneWidget);

      await tester.tap(find.text(l10n.warnHttpServerUrlConfirm));
      await tester.pumpAndSettle();

      expect(requestedUri?.scheme, 'http');
      controller.dispose();
    });

    testWidgets('shows MFA step and validates empty MFA code', (tester) async {
      final controller = _controller(
        client: MockClient((request) async {
          if (request.url.path ==
              ApiEndpoints.defaults.serverSettingsEndpoint) {
            return http.Response(
              '{"sso_enabled":false,"local_login_enabled":true}',
              200,
            );
          }
          if (request.url.path == ApiEndpoints.defaults.tokenEndpoint) {
            return http.Response(
              '{"next_step":"mfa","mfa_challenge":"challenge-1"}',
              200,
            );
          }
          fail('Unexpected request to ${request.url}');
        }),
      );

      await tester.pumpWidget(_loginScreen(controller: controller));
      await tester.enterText(find.byType(TextFormField), 'example.test');
      await tester.tap(find.text(l10n.next));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.username),
        'joao',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.password),
        'secret',
      );
      await tester.tap(find.widgetWithText(FilledButton, l10n.login));
      await tester.pumpAndSettle();

      expect(find.text(l10n.mfaTitle), findsOneWidget);
      expect(find.text(l10n.mfaCodeHint), findsOneWidget);
      // The server named no methods, so it offers no backup code.
      expect(find.text(l10n.mfaUseBackupCode), findsNothing);

      await tester.tap(find.text(l10n.verify));
      await tester.pumpAndSettle();

      expect(find.text(l10n.mfaCodeRequired), findsOneWidget);

      controller.dispose();
    });

    testWidgets('sends six digits on its own and shows why they failed', (
      tester,
    ) async {
      final submitted = <String>[];
      final controller = _controller(client: _mfaClient(submitted));
      await _reachMfaStep(tester, controller, l10n);

      // Letters and separators are dropped; the sixth digit sends the code.
      await tester.enterText(find.byType(TextField), '12a3 45-6789');
      await tester.pumpAndSettle();

      expect(submitted, ['123456']);
      expect(find.text(l10n.mfaTitle), findsOneWidget);
      expect(
        find.text(l10n.errorMfaVerificationFailedWithDetails('Invalid code')),
        findsOneWidget,
      );
      expect(_mfaInput(tester).controller!.text, isEmpty);
      // Inline, not in a dialog.
      expect(find.text(l10n.ok), findsNothing);

      // Typing again hides the reason.
      await tester.enterText(find.byType(TextField), '1');
      await tester.pump();
      expect(
        find.text(l10n.errorMfaVerificationFailedWithDetails('Invalid code')),
        findsNothing,
      );

      controller.dispose();
    });

    testWidgets(
      'sends eight backup code characters on their own, with a dash',
      (tester) async {
        final submitted = <String>[];
        final controller = _controller(client: _mfaClient(submitted));
        await _reachMfaStep(tester, controller, l10n);

        await tester.enterText(find.byType(TextField), '12');
        await tester.tap(find.text(l10n.mfaUseBackupCode));
        await tester.pumpAndSettle();

        expect(find.text(l10n.mfaBackupCodeHint), findsOneWidget);
        expect(_mfaInput(tester).controller!.text, isEmpty);

        await tester.enterText(find.byType(TextField), 'a3k9-7bd');
        await tester.pumpAndSettle();
        expect(_mfaInput(tester).controller!.text, 'A3K97BD');
        expect(submitted, isEmpty);

        await tester.enterText(find.byType(TextField), 'a3k9-7bdf-xyz');
        await tester.pumpAndSettle();
        expect(submitted, ['A3K9-7BDF']);

        controller.dispose();
      },
    );

    testWidgets('an incomplete code is not sent', (tester) async {
      final submitted = <String>[];
      final controller = _controller(client: _mfaClient(submitted));
      await _reachMfaStep(tester, controller, l10n);

      await tester.enterText(find.byType(TextField), '123');
      await tester.tap(find.text(l10n.verify));
      await tester.pumpAndSettle();

      expect(find.text(l10n.mfaCodeRequired), findsOneWidget);
      expect(submitted, isEmpty);

      controller.dispose();
    });

    testWidgets(
      'a lost sign-in session returns to the credentials in a dialog',
      (tester) async {
        final submitted = <String>[];
        final controller = _controller(
          client: _mfaClient(submitted, verifyStatus: 401),
        );
        await _reachMfaStep(tester, controller, l10n);
        await tester.tap(find.text(l10n.mfaUseBackupCode));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'A3K97BDF');
        await tester.pumpAndSettle();

        expect(submitted, ['A3K9-7BDF']);
        expect(find.text(l10n.errorMfaSessionMissing), findsOneWidget);
        expect(find.text(l10n.ok), findsOneWidget);
        await tester.tap(find.text(l10n.ok));
        await tester.pumpAndSettle();
        expect(find.text(l10n.mfaTitle), findsNothing);
        expect(
          find.widgetWithText(TextFormField, l10n.username),
          findsOneWidget,
        );

        // The next sign-in starts again on an authenticator code.
        await tester.tap(find.widgetWithText(FilledButton, l10n.login));
        await tester.pumpAndSettle();
        expect(find.text(l10n.mfaCodeHint), findsOneWidget);
        expect(find.text(l10n.mfaBackupCodeHint), findsNothing);

        controller.dispose();
      },
    );

    testWidgets('shows the password-change step and checks the repeat', (
      tester,
    ) async {
      final changes = <Object?>[];
      final controller = _controller(
        client: MockClient((request) async {
          final path = request.url.path;
          if (path == ApiEndpoints.defaults.serverSettingsEndpoint) {
            return http.Response(
              '{"sso_enabled":false,"local_login_enabled":true}',
              200,
            );
          }
          if (path == ApiEndpoints.defaults.tokenEndpoint) {
            return http.Response(
              '{"next_step":"password_change",'
              '"password_change_challenge":"change-1"}',
              200,
            );
          }
          if (path == ApiEndpoints.defaults.passwordChangeEndpoint) {
            changes.add(jsonDecode(request.body));
            return http.Response('{"detail":"Password is too short"}', 422);
          }
          fail('Unexpected request to ${request.url}');
        }),
      );

      await tester.pumpWidget(_loginScreen(controller: controller));
      await tester.enterText(find.byType(TextFormField), 'example.test');
      await tester.tap(find.text(l10n.next));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.username),
        'joao',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.password),
        'set-by-admin',
      );
      await tester.tap(find.widgetWithText(FilledButton, l10n.login));
      await tester.pumpAndSettle();

      expect(find.text(l10n.passwordChangeTitle), findsOneWidget);
      expect(find.text(l10n.passwordChangeMessage), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.newPassword),
        'first try',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.confirmNewPassword),
        'different',
      );
      await tester.tap(find.widgetWithText(FilledButton, l10n.changePassword));
      await tester.pumpAndSettle();

      expect(find.text(l10n.passwordsDoNotMatch), findsOneWidget);
      expect(changes, isEmpty);

      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.confirmNewPassword),
        'first try',
      );
      await tester.tap(find.widgetWithText(FilledButton, l10n.changePassword));
      await tester.pumpAndSettle();

      expect(changes, [
        {'password_change_challenge': 'change-1', 'password': 'first try'},
      ]);
      expect(
        find.text(
          l10n.errorPasswordChangeFailedWithDetails('Password is too short'),
        ),
        findsOneWidget,
      );

      controller.dispose();
    });

    testWidgets('reports SSO browser launch failures', (tester) async {
      final launcher = FakeUrlLauncherService(launched: false);
      final controller = _controller(client: _authOptionsClient());

      await tester.pumpWidget(
        _loginScreen(controller: controller, urlLauncherService: launcher),
      );
      await tester.enterText(find.byType(TextFormField), 'example.test');
      await tester.tap(find.text(l10n.next));
      await tester.pumpAndSettle();

      final ssoButton = find.widgetWithText(
        FilledButton,
        l10n.ssoSignInWith('Keycloak'),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -220));
      await tester.pumpAndSettle();
      await tester.tap(ssoButton);
      await tester.pumpAndSettle();

      expect(launcher.launchedUris.single.toString(), contains('keycloak'));
      expect(find.text(l10n.ssoBrowserLaunchFailed), findsOneWidget);

      controller.dispose();
    });
    testWidgets('rejects http cloud URL without showing HTTP warning', (
      tester,
    ) async {
      final controller = _controller(
        client: MockClient((request) async {
          fail('Network should not be called for http:// to the cloud origin.');
        }),
        config: const AppConfig(cloudBaseUrl: 'https://example.test'),
      );

      await tester.pumpWidget(_loginScreen(controller: controller));

      await tester.enterText(find.byType(TextFormField), 'example.test');
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('HTTP').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.next));
      await tester.pump();

      expect(find.text(l10n.invalidUrl), findsOneWidget);

      controller.dispose();
    });
  });
}

Widget _loginScreen({
  required LoginController controller,
  UrlLauncherService urlLauncherService = const UrlLauncherService(),
  VoidCallback? onCancel,
  http.Client? signUpClient,
}) {
  return TestMaterialApp(
    child: LoginScreen(
      controller: controller,
      urlLauncherService: urlLauncherService,
      onCancel: onCancel,
      createSignUpController: (String serverUrl, ServerSettings settings) =>
          SignUpController(
            signUpService: SignUpService(
              http: BaseHttpClient(
                httpClient:
                    signUpClient ??
                    MockClient((_) async => fail('No sign-up expected')),
              ),
            ),
            serverUrl: serverUrl,
            serverSettings: settings,
          ),
    ),
  );
}

/// A server that asks for MFA (TOTP or backup code) and records each code
/// sent to it, then rejects it: as a wrong code, or with a `401` as a dead
/// challenge.
MockClient _mfaClient(List<String> submitted, {int verifyStatus = 400}) {
  return MockClient((request) async {
    final path = request.url.path;
    if (path == ApiEndpoints.defaults.serverSettingsEndpoint) {
      return http.Response(
        '{"sso_enabled":false,"local_login_enabled":true}',
        200,
      );
    }
    if (path == ApiEndpoints.defaults.tokenEndpoint) {
      return http.Response(
        '{"next_step":"mfa","mfa_challenge":"${'c' * 43}",'
        '"methods":["totp","backup_code"]}',
        200,
      );
    }
    if (path == ApiEndpoints.defaults.mfaVerifyEndpoint) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      submitted.add(body['mfa_code'] as String);
      return http.Response('{"detail":"Invalid code"}', verifyStatus);
    }
    fail('Unexpected request to ${request.url}');
  });
}

Future<void> _reachMfaStep(
  WidgetTester tester,
  LoginController controller,
  AppLocalizationsEn l10n,
) async {
  await tester.pumpWidget(_loginScreen(controller: controller));
  await tester.enterText(find.byType(TextFormField), 'example.test');
  await tester.tap(find.text(l10n.next));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextFormField, l10n.username),
    'joao',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, l10n.password),
    'secret',
  );
  await tester.tap(find.widgetWithText(FilledButton, l10n.login));
  await tester.pumpAndSettle();
  expect(find.text(l10n.mfaTitle), findsOneWidget);
}

TextField _mfaInput(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField));

LoginController _controller({
  required http.Client client,
  AppConfig config = AppConfig.defaults,
  String? discoveryDocument,
  Future<String?> Function()? loadSavedServerUrl,
}) {
  final storage = SecureStorageService(preferences: FakePreferencesStore());
  return LoginController(
    loadSavedServerUrl: loadSavedServerUrl,
    authCoordinator: AuthCoordinator(
      authService: AuthService(storage: storage, httpClient: client),
      ssoService: SsoService(storage: storage, httpClient: client),
      serverDiscoveryService: ServerDiscoveryService(
        client: BaseHttpClient(
          httpClient: MockClient(
            (_) async => discoveryDocument == null
                ? http.Response('', 404)
                : http.Response(discoveryDocument, 200),
          ),
        ),
        config: config,
      ),
      serverSettingsService: ServerSettingsService(
        urlResolver: ServerUrlResolver(
          storage: storage,
          config: AppConfig.defaults,
        ),
        client: BaseHttpClient(httpClient: client),
      ),
      serverVersionService: ServerVersionService(
        urlResolver: ServerUrlResolver(
          storage: storage,
          config: AppConfig.defaults,
        ),
        client: BaseHttpClient(
          httpClient: MockClient(
            (request) async => http.Response('{"version":"v0.22.0"}', 200),
          ),
        ),
      ),
    ),
    appLinksService: const EmptyAppLinksService(),
    config: config,
  );
}

MockClient _authOptionsClient() {
  return MockClient((request) async {
    if (request.url.path == ApiEndpoints.defaults.serverSettingsEndpoint) {
      return http.Response(
        '{"sso_enabled":true,"local_login_enabled":true}',
        200,
      );
    }
    if (request.url.path == ApiEndpoints.defaults.idpListEndpoint) {
      return http.Response(
        '[{"id":1,"slug":"keycloak","name":"Keycloak","icon":""}]',
        200,
      );
    }
    fail('Unexpected request to ${request.url}');
  });
}
