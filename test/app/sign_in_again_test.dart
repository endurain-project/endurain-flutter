import 'dart:async';
import 'dart:io';

import 'package:endurain/app.dart';
import 'package:endurain/app/app_services.dart';
import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/services/platform/user_certificate_service.dart';
import 'package:endurain/features/auth/controllers/auth_session_controller.dart';
import 'package:endurain/features/auth/screens/login_screen.dart';
import 'package:endurain/features/health/screens/daily_health_data_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../helpers/signed_in_api_client.dart';

/// The import of daily health data asking for a new sign-in, through the app's
/// real wiring.
void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const certificates = MethodChannel(UserCertificateService.channelName);
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    // A device without certificates of its own.
    messenger.setMockMethodCallHandler(certificates, (_) async => <String>[]);
  });

  tearDown(() => messenger.setMockMethodCallHandler(certificates, null));

  testWidgets('signing in again ends the session and opens the login', (
    WidgetTester tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final directory = Directory.systemTemp.createTempSync('sign_in_again_');
    addTearDown(() => directory.deleteSync(recursive: true));
    messenger.setMockMethodCallHandler(
      pathProvider,
      (_) async => directory.path,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(pathProvider, null));
    await tester.runAsync(signInToTestServer);
    final services = AppServices();
    final session = AuthSessionController(
      authService: AuthService(storage: services.infra.secureStorage),
    )..markAuthenticated();
    addTearDown(session.dispose);
    final l10n = AppLocalizationsEn();
    await tester.pumpWidget(
      App(services: services, sessionController: session),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text(l10n.settingsTab));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text(l10n.healthDataTitle));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final import = tester.widget<DailyHealthDataScreen>(
      find.byType(DailyHealthDataScreen),
    );

    var isDone = false;
    unawaited(import.onSignInAgain().whenComplete(() => isDone = true));
    // The sign-out reaches for the server, which is work outside the test's
    // clock, while the session is read and cleared within it.
    for (var i = 0; i < 100 && !isDone; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(isDone, isTrue);
    await tester.pump(const Duration(seconds: 1));

    expect(session.isGuest, isTrue);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
