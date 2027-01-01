import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/auth/server_version_service.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/core/utils/server_url_resolver.dart';
import 'package:endurain/features/auth/controllers/auth_session_controller.dart';
import 'package:endurain/features/auth/controllers/server_compatibility_controller.dart';
import 'package:endurain/features/auth/widgets/server_banner.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/widget_test_app.dart';

void main() {
  final l10n = AppLocalizationsEn();
  late List<String> versions;
  late ServerCompatibilityController controller;
  late AuthSessionController session;
  late int signIns;
  late double childTopPadding;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    await SecureStorageService().setServerUrl('https://example.test');
    versions = [];
    controller = ServerCompatibilityController(
      serverVersionService: ServerVersionService(
        urlResolver: ServerUrlResolver(
          storage: SecureStorageService(),
          config: AppConfig.defaults,
        ),
        client: BaseHttpClient(
          httpClient: MockClient(
            (request) async =>
                http.Response('{"version":"${versions.removeAt(0)}"}', 200),
          ),
        ),
      ),
    );
    addTearDown(controller.dispose);
    session = AuthSessionController(
      authService: AuthService(storage: SecureStorageService()),
    )..markAuthenticated();
    addTearDown(session.dispose);
    signIns = 0;
  });

  Future<void> pumpBanner(WidgetTester tester) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: MediaQuery(
          data: const MediaQueryData(padding: EdgeInsets.only(top: 40)),
          child: ServerBanner(
            session: session,
            compatibility: controller,
            onSignIn: () => signIns++,
            child: Builder(
              builder: (context) {
                childTopPadding = MediaQuery.paddingOf(context).top;
                return const Text('home');
              },
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows nothing while the server is supported', (tester) async {
    await pumpBanner(tester);

    expect(find.text('home'), findsOneWidget);
    expect(
      find.text(l10n.serverVersionUnsupportedBanner('0.22.0')),
      findsNothing,
    );
    expect(childTopPadding, 40);
  });

  testWidgets('warns above the app while the server is older', (tester) async {
    versions.add('v0.21.0');
    await pumpBanner(tester);

    await tester.runAsync(controller.check);
    await tester.pump();

    expect(
      find.text(l10n.serverVersionUnsupportedBanner('0.22.0')),
      findsOneWidget,
    );
    expect(find.text('home'), findsOneWidget);
    // The banner sits under the status bar, so the app below it does not
    // leave that space empty a second time.
    expect(childTopPadding, 0);
  });

  testWidgets('goes away once the server is updated', (tester) async {
    versions
      ..add('v0.21.0')
      ..add('v0.22.0');
    await pumpBanner(tester);

    await tester.runAsync(controller.check);
    await tester.pump();
    expect(
      find.text(l10n.serverVersionUnsupportedBanner('0.22.0')),
      findsOneWidget,
    );

    await tester.runAsync(controller.check);
    await tester.pump();

    expect(
      find.text(l10n.serverVersionUnsupportedBanner('0.22.0')),
      findsNothing,
    );
    expect(childTopPadding, 40);
  });

  testWidgets('hints at signing in while no server is signed in', (
    tester,
  ) async {
    session.continueAsGuest();
    await pumpBanner(tester);

    expect(find.text(l10n.serverSignInHintBanner), findsOneWidget);
    expect(find.text('home'), findsOneWidget);
    expect(childTopPadding, 0);

    session.markAuthenticated();
    await tester.pump();

    expect(find.text(l10n.serverSignInHintBanner), findsNothing);
    expect(childTopPadding, 40);
  });

  testWidgets('opens sign-in from the hint', (tester) async {
    session.continueAsGuest();
    await pumpBanner(tester);

    await tester.tap(find.text(l10n.serverSignInHintBanner));

    expect(signIns, 1);
  });

  testWidgets('keeps a dismissed hint hidden after signing in and out', (
    tester,
  ) async {
    session.continueAsGuest();
    await pumpBanner(tester);

    await tester.tap(find.byTooltip(l10n.serverSignInHintDismiss));
    await tester.pump();

    expect(find.text(l10n.serverSignInHintBanner), findsNothing);
    expect(signIns, 0);
    expect(childTopPadding, 40);

    session
      ..markAuthenticated()
      ..continueAsGuest();
    await tester.pump();

    expect(find.text(l10n.serverSignInHintBanner), findsNothing);
  });

  testWidgets('says so when the server ended the session', (tester) async {
    session.continueAsGuest();
    await pumpBanner(tester);
    await tester.tap(find.byTooltip(l10n.serverSignInHintDismiss));
    await tester.pump();

    // A session the server ends is shown even after the plain hint was hidden.
    session.markAuthenticated();
    await tester.runAsync(session.revalidate);
    await tester.pump();

    expect(find.text(l10n.errorSessionExpired), findsOneWidget);
    expect(find.text(l10n.serverSignInHintBanner), findsNothing);

    await tester.tap(find.text(l10n.errorSessionExpired));
    expect(signIns, 1);

    await tester.tap(find.byTooltip(l10n.serverSignInHintDismiss));
    await tester.pump();

    expect(find.text(l10n.errorSessionExpired), findsNothing);
    expect(find.text(l10n.serverSignInHintBanner), findsNothing);
    expect(session.sessionExpired, isFalse);
  });

  testWidgets('keeps the state of the app below as a banner comes and goes', (
    tester,
  ) async {
    versions
      ..add('v0.21.0')
      ..add('v0.22.0');
    var created = 0;
    await tester.pumpWidget(
      TestMaterialApp(
        child: ServerBanner(
          session: session,
          compatibility: controller,
          onSignIn: () {},
          child: _CountsCreation(onCreate: () => created++),
        ),
      ),
    );

    await tester.runAsync(controller.check);
    await tester.pump();
    await tester.runAsync(controller.check);
    await tester.pump();
    session.continueAsGuest();
    await tester.pump();
    await tester.tap(find.byTooltip(l10n.serverSignInHintDismiss));
    await tester.pump();

    // Rebuilding the app below would, for one, send the user back to the
    // first tab.
    expect(created, 1);
  });
}

class _CountsCreation extends StatefulWidget {
  const _CountsCreation({required this.onCreate});

  final VoidCallback onCreate;

  @override
  State<_CountsCreation> createState() => _CountsCreationState();
}

class _CountsCreationState extends State<_CountsCreation> {
  @override
  void initState() {
    super.initState();
    widget.onCreate();
  }

  @override
  Widget build(BuildContext context) => const Text('home');
}
