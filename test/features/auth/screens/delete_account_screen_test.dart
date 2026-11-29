import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/auth/controllers/account_deletion_controller.dart';
import 'package:endurain/features/auth/models/account_deletion_requirements.dart';
import 'package:endurain/features/auth/screens/delete_account_screen.dart';
import 'package:endurain/features/auth/widgets/mfa_code_field.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_url_launcher_service.dart';
import '../../../helpers/widget_test_app.dart';
import '../fakes/fake_account_deletion_service.dart';

void main() {
  final l10n = AppLocalizationsEn();

  setUp(() => PlatformUtils.debugIsApplePlatformOverride = false);
  tearDown(PlatformUtils.debugResetOverrides);

  testWidgets('deletes a password account once confirmed', (tester) async {
    final service = FakeAccountDeletionService();
    var localDeletions = 0;
    var deleted = false;

    await _pumpPushed(
      tester,
      service: service,
      signOutAndDeleteLocalData: () async {
        localDeletions++;
        return true;
      },
      onAccountDeleted: () => deleted = true,
    );

    expect(find.text(l10n.deleteAccountWarning), findsOneWidget);
    expect(find.byType(MfaCodeField), findsNothing);

    // The password is required before anything is asked.
    await tester.tap(find.widgetWithText(FilledButton, l10n.deleteAccount));
    await tester.pumpAndSettle();
    expect(find.text(l10n.requiredField), findsOneWidget);
    expect(find.text(l10n.deleteAccountConfirmTitle), findsNothing);

    await tester.enterText(find.byType(TextFormField), 'secret');
    await tester.tap(find.widgetWithText(FilledButton, l10n.deleteAccount));
    await tester.pumpAndSettle();
    expect(find.text(l10n.deleteAccountConfirmMessage), findsOneWidget);
    await tester.tap(find.text(l10n.deleteAccount).last);
    await tester.pumpAndSettle();

    expect(service.deletions, [('secret', null)]);
    expect(localDeletions, 1);
    // A snack bar on Material, which stays up over the page below.
    expect(find.text(l10n.deleteAccountDone), findsOneWidget);
    expect(deleted, isTrue);
    expect(find.byType(DeleteAccountScreen), findsNothing);
  });

  testWidgets('asks for the MFA code of an account with MFA', (tester) async {
    final service = FakeAccountDeletionService(
      requirements: const AccountDeletionRequirements(
        hasLocalPassword: true,
        mfaEnabled: true,
      ),
    );

    await _pumpPushed(tester, service: service);

    await tester.enterText(find.byType(TextFormField), 'secret');
    await tester.tap(find.widgetWithText(FilledButton, l10n.deleteAccount));
    await tester.pumpAndSettle();
    expect(find.text(l10n.mfaCodeRequired), findsOneWidget);
    expect(find.text(l10n.deleteAccountConfirmTitle), findsNothing);

    await tester.enterText(
      find.descendant(
        of: find.byType(MfaCodeField),
        matching: find.byType(TextField),
      ),
      '123456',
    );
    await tester.tap(find.widgetWithText(FilledButton, l10n.deleteAccount));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.deleteAccount).last);
    await tester.pumpAndSettle();

    expect(service.deletions, [('secret', '123456')]);
  });

  testWidgets('keeps the account and says why when the server refuses', (
    tester,
  ) async {
    var deleted = false;

    await _pumpPushed(
      tester,
      service: FakeAccountDeletionService(
        deleteError: const AppException(
          AppErrorCode.accountDeletionStepUpFailed,
        ),
      ),
      onAccountDeleted: () => deleted = true,
    );

    await tester.enterText(find.byType(TextFormField), 'wrong');
    await tester.tap(find.widgetWithText(FilledButton, l10n.deleteAccount));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.deleteAccount).last);
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorAccountDeletionStepUpFailed), findsOneWidget);
    await tester.tap(find.text(l10n.ok));
    await tester.pumpAndSettle();
    expect(deleted, isFalse);
    expect(find.byType(DeleteAccountScreen), findsOneWidget);
  });

  testWidgets('sends an account without a password to the web app', (
    tester,
  ) async {
    final launcher = FakeUrlLauncherService(launched: true);

    await _pumpPushed(
      tester,
      service: FakeAccountDeletionService(
        requirements: const AccountDeletionRequirements(
          hasLocalPassword: false,
          mfaEnabled: false,
        ),
      ),
      launcher: launcher,
    );

    expect(find.byType(TextFormField), findsNothing);
    expect(find.text(l10n.deleteAccountInWebApp), findsOneWidget);
    await tester.tap(find.text(l10n.deleteAccountOpenWebApp));
    await tester.pumpAndSettle();

    expect(launcher.launchedUris, [
      Uri.parse('https://example.test/settings/security'),
    ]);
  });

  testWidgets('says why and closes when the account cannot be read', (
    tester,
  ) async {
    await _pumpPushed(
      tester,
      service: FakeAccountDeletionService(
        loadError: const AppException(AppErrorCode.accountDeletionLoadFailed),
      ),
    );

    expect(find.text(l10n.errorAccountDeletionLoadFailed), findsOneWidget);
    await tester.tap(find.text(l10n.ok));
    await tester.pumpAndSettle();
    expect(find.byType(DeleteAccountScreen), findsNothing);
  });
}

/// Pushes the screen over a page, as the account screen does, so a finished
/// deletion can close it.
Future<void> _pumpPushed(
  WidgetTester tester, {
  required FakeAccountDeletionService service,
  FakeUrlLauncherService? launcher,
  Future<bool> Function()? signOutAndDeleteLocalData,
  VoidCallback? onAccountDeleted,
}) async {
  await tester.pumpWidget(
    TestMaterialApp(
      child: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => DeleteAccountScreen(
                  urlLauncherService:
                      launcher ?? FakeUrlLauncherService(launched: true),
                  onAccountDeleted: onAccountDeleted ?? () {},
                  createController: () => AccountDeletionController(
                    service: service,
                    isRecordingInProgress: () => false,
                    signOutAndDeleteLocalData:
                        signOutAndDeleteLocalData ?? () async => true,
                  ),
                ),
              ),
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
