import 'dart:async';

import 'package:endurain/app.dart';
import 'package:endurain/app/app_services.dart';
import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/services/platform/user_certificate_service.dart';
import 'package:endurain/features/auth/controllers/auth_session_controller.dart';
import 'package:endurain/features/auth/screens/login_screen.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const certificates = MethodChannel(UserCertificateService.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    // A device without certificates of its own.
    messenger.setMockMethodCallHandler(certificates, (_) async => <String>[]);
  });

  tearDown(() => messenger.setMockMethodCallHandler(certificates, null));

  testWidgets('App wires the router and shows the splash while loading', (
    WidgetTester tester,
  ) async {
    // App does not initialise an injected controller, so it stays on the
    // splash. This smoke-tests App + router wiring without rendering the map
    // or login destinations, which need heavier services.
    final sessionController = AuthSessionController(
      authService: AuthService(storage: SecureStorageService()),
    );
    addTearDown(sessionController.dispose);

    await tester.pumpWidget(App(sessionController: sessionController));
    await tester.pump();

    expect(find.byType(AdaptiveLoadingIndicator), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('App safely handles foreground lifecycle transitions', (
    WidgetTester tester,
  ) async {
    final services = AppServices(
      config: const AppConfig(healthSyncEnabled: false),
    );
    final sessionController = AuthSessionController(
      authService: AuthService(storage: services.infra.secureStorage),
    );
    addTearDown(sessionController.dispose);

    await tester.pumpWidget(
      App(services: services, sessionController: sessionController),
    );
    await tester.pump();

    WidgetsBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.paused,
    );
    WidgetsBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    await tester.pump();

    expect(find.byType(AdaptiveLoadingIndicator), findsOneWidget);
  });

  testWidgets('App trusts newly installed certificates before it reaches the '
      'server on resume', (WidgetTester tester) async {
    final answer = Completer<Object?>();
    messenger.setMockMethodCallHandler(certificates, (_) => answer.future);
    final services = AppServices(
      config: const AppConfig(healthSyncEnabled: false),
    );
    final sessionController = _CountingSessionController(
      authService: AuthService(storage: services.infra.secureStorage),
    );
    addTearDown(sessionController.dispose);
    await tester.pumpWidget(
      App(services: services, sessionController: sessionController),
    );

    WidgetsBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.paused,
    );
    WidgetsBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    await tester.pump();
    expect(sessionController.revalidations, 0);

    answer.complete(<String>[]);
    await tester.pump();
    expect(sessionController.revalidations, 1);
  });
}

class _CountingSessionController extends AuthSessionController {
  _CountingSessionController({required super.authService});

  int revalidations = 0;

  @override
  Future<void> revalidate() async => revalidations++;
}
