import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/auth_session_store.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/localization/app_locales.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/settings/repositories/server_settings_repository.dart';
import 'package:endurain/features/settings/screens/server_settings_screen.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();

  setUp(() {
    PlatformUtils.debugIsApplePlatformOverride = false;
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  tearDown(PlatformUtils.debugResetOverrides);

  group('ServerSettingsScreen', () {
    testWidgets('shows the stored account and no tile server field', (
      tester,
    ) async {
      final storage = SecureStorageService(preferences: FakePreferencesStore());
      await storage.setServerUrl('https://endurain.example.test');
      await AuthSessionStore(storage: storage).saveSession(
        origin: 'https://endurain.example.test',
        accessToken: 'access',
        refreshToken: 'refresh',
        sessionId: 'session',
        accountId: '42',
        username: 'joao',
        expiresInSeconds: 3600,
      );

      await tester.pumpWidget(
        _SettingsTestApp(
          child: ServerSettingsScreen(repository: _repository(storage)),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text(l10n.serverSettingsTitle), findsOneWidget);
      expect(find.text(l10n.loggedIn), findsOneWidget);
      expect(find.text('https://endurain.example.test'), findsOneWidget);
      expect(find.text('joao'), findsOneWidget);
      expect(find.text(l10n.logout), findsOneWidget);
      // The tile server URL has its own Map tiles screen now.
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text(l10n.save), findsNothing);
    });

    testWidgets('opens the account deletion when it is wired', (tester) async {
      final storage = SecureStorageService(preferences: FakePreferencesStore());

      await _pumpPushed(
        tester,
        ServerSettingsScreen(
          repository: _repository(storage),
          deleteAccount: (_) => const Text('delete-account-screen'),
        ),
      );

      await tester.tap(find.text(l10n.deleteAccount));
      await tester.pumpAndSettle();

      expect(find.text('delete-account-screen'), findsOneWidget);
    });

    testWidgets('hides the account deletion when it is not wired', (
      tester,
    ) async {
      await tester.pumpWidget(
        _SettingsTestApp(
          child: ServerSettingsScreen(
            repository: _repository(
              SecureStorageService(preferences: FakePreferencesStore()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.deleteAccount), findsNothing);
    });

    testWidgets('falls back to placeholders when nothing is stored', (
      tester,
    ) async {
      await tester.pumpWidget(
        _SettingsTestApp(
          child: ServerSettingsScreen(
            repository: _repository(
              SecureStorageService(preferences: FakePreferencesStore()),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text(l10n.notConfigured), findsOneWidget);
      expect(find.text(l10n.notLoggedIn), findsOneWidget);
    });

    testWidgets('flags a plain HTTP server as not secure', (tester) async {
      final storage = SecureStorageService(preferences: FakePreferencesStore());
      await storage.setServerUrl('http://192.168.1.10:8080');

      await tester.pumpWidget(
        _SettingsTestApp(
          child: ServerSettingsScreen(repository: _repository(storage)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.serverNotSecure), findsOneWidget);
    });

    testWidgets('shows no insecure badge for an HTTPS server', (tester) async {
      final storage = SecureStorageService(preferences: FakePreferencesStore());
      await storage.setServerUrl('https://endurain.example.test');

      await tester.pumpWidget(
        _SettingsTestApp(
          child: ServerSettingsScreen(repository: _repository(storage)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.serverNotSecure), findsNothing);
    });

    testWidgets('stays signed in when the credentials cannot be deleted', (
      tester,
    ) async {
      final storage = SecureStorageService(preferences: FakePreferencesStore());
      var loggedOut = false;
      final repository = ServerSettingsRepository(
        storage: storage,
        authService: _FailingLogoutAuthService(storage),
        sessionStore: AuthSessionStore(storage: storage),
        logoutAndDeleteLocalData: () async => true,
      );

      await _pumpPushed(
        tester,
        ServerSettingsScreen(
          repository: repository,
          onLogout: () => loggedOut = true,
        ),
      );

      await tester.tap(find.text(l10n.logout));
      await tester.pumpAndSettle();
      // Confirm in the dialog.
      await tester.tap(find.text(l10n.logout).last);
      await tester.pumpAndSettle();

      // The session is still on the device, so the app keeps using it.
      expect(find.text(l10n.errorSecureStorageDeleteFailed), findsOneWidget);
      expect(loggedOut, isFalse);
      expect(find.byType(ServerSettingsScreen), findsOneWidget);
    });

    testWidgets('stays signed in when deleting the local data cannot delete '
        'the credentials', (tester) async {
      final storage = SecureStorageService(preferences: FakePreferencesStore());
      var loggedOut = false;
      final repository = ServerSettingsRepository(
        storage: storage,
        authService: AuthService(storage: storage),
        sessionStore: AuthSessionStore(storage: storage),
        logoutAndDeleteLocalData: () async =>
            throw const AppException(AppErrorCode.secureStorageDeleteFailed),
      );

      await _pumpPushed(
        tester,
        ServerSettingsScreen(
          repository: repository,
          onLogout: () => loggedOut = true,
        ),
      );

      await tester.tap(find.text(l10n.logoutAndDeleteLocalData));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.logoutAndDeleteLocalData).last);
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorSecureStorageDeleteFailed), findsOneWidget);
      expect(loggedOut, isFalse);
      expect(find.byType(ServerSettingsScreen), findsOneWidget);
    });

    testWidgets('signs out of the app when only some local data cannot be '
        'deleted', (tester) async {
      final storage = SecureStorageService(preferences: FakePreferencesStore());
      var loggedOut = false;
      final repository = ServerSettingsRepository(
        storage: storage,
        authService: AuthService(storage: storage),
        sessionStore: AuthSessionStore(storage: storage),
        logoutAndDeleteLocalData: () async =>
            throw const AppException(AppErrorCode.localDataDeleteFailed),
      );

      await _pumpPushed(
        tester,
        ServerSettingsScreen(
          repository: repository,
          onLogout: () => loggedOut = true,
        ),
      );

      await tester.tap(find.text(l10n.logoutAndDeleteLocalData));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.logoutAndDeleteLocalData).last);
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorLocalDataDeleteFailed), findsOneWidget);
      expect(loggedOut, isTrue);
    });

    testWidgets('logs out and deletes local data once confirmed', (
      tester,
    ) async {
      final storage = SecureStorageService(preferences: FakePreferencesStore());
      var loggedOut = false;
      var deletions = 0;
      final repository = ServerSettingsRepository(
        storage: storage,
        authService: AuthService(storage: storage),
        sessionStore: AuthSessionStore(storage: storage),
        logoutAndDeleteLocalData: () async {
          deletions++;
          return true;
        },
      );

      await _pumpPushed(
        tester,
        ServerSettingsScreen(
          repository: repository,
          onLogout: () => loggedOut = true,
        ),
      );

      await tester.tap(find.text(l10n.logoutAndDeleteLocalData));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.logoutAndDeleteLocalDataConfirmMessage),
        findsOneWidget,
      );
      await tester.tap(find.text(l10n.logoutAndDeleteLocalData).last);
      await tester.pumpAndSettle();

      expect(deletions, 1);
      expect(loggedOut, isTrue);
      expect(find.byType(ServerSettingsScreen), findsNothing);
    });

    testWidgets('keeps the session while a recording is in progress', (
      tester,
    ) async {
      final storage = SecureStorageService(preferences: FakePreferencesStore());
      var loggedOut = false;
      final repository = ServerSettingsRepository(
        storage: storage,
        authService: AuthService(storage: storage),
        sessionStore: AuthSessionStore(storage: storage),
        logoutAndDeleteLocalData: () async => throw const AppException(
          AppErrorCode.localDataDeleteRecordingInProgress,
        ),
      );

      await _pumpPushed(
        tester,
        ServerSettingsScreen(
          repository: repository,
          onLogout: () => loggedOut = true,
        ),
      );

      await tester.tap(find.text(l10n.logoutAndDeleteLocalData));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.logoutAndDeleteLocalData).last);
      await tester.pumpAndSettle();

      expect(
        find.text(l10n.errorLocalDataDeleteRecordingInProgress),
        findsOneWidget,
      );
      expect(loggedOut, isFalse);
      expect(find.byType(ServerSettingsScreen), findsOneWidget);
    });
  });
}

/// An [AuthService] whose local session clear fails.
class _FailingLogoutAuthService extends AuthService {
  _FailingLogoutAuthService(SecureStorageService storage)
    : super(storage: storage);

  @override
  Future<bool> logout() async {
    throw const AppException(AppErrorCode.secureStorageDeleteFailed);
  }
}

ServerSettingsRepository _repository(SecureStorageService storage) {
  return ServerSettingsRepository(
    storage: storage,
    authService: AuthService(storage: storage),
    sessionStore: AuthSessionStore(storage: storage),
    logoutAndDeleteLocalData: () async => true,
  );
}

/// Pushes [screen] over a page, as the settings tab does, so the scope sits
/// above the navigator and a logout can pop it.
Future<void> _pumpPushed(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(
    TestMaterialApp(
      child: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => screen),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

class _SettingsTestApp extends StatelessWidget {
  const _SettingsTestApp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
  }
}
