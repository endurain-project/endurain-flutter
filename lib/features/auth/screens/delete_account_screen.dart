import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/services/platform/url_launcher_service.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/core/utils/validators.dart';
import 'package:endurain/features/auth/controllers/account_deletion_controller.dart';
import 'package:endurain/features/auth/models/account_deletion_requirements.dart';
import 'package:endurain/features/auth/widgets/mfa_step.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

/// Deletes the signed-in account on the server, then signs out and deletes
/// the data this device keeps.
///
/// An account with a password confirms with it (and an MFA code when MFA is
/// on). An account without one is sent to the web app, which confirms with a
/// fresh identity-provider sign-in.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({
    super.key,
    required this.urlLauncherService,
    required this.onAccountDeleted,
    this.controller,
    this.createController,
  }) : assert(
         controller != null || createController != null,
         'Pass a controller or a factory for one.',
       );

  /// Injected controller (tests); otherwise one is built with
  /// [createController] and owned by the screen.
  final AccountDeletionController? controller;
  final AccountDeletionController Function()? createController;
  final UrlLauncherService urlLauncherService;

  /// Called once the account is deleted and the screens above the first
  /// route are closed, to leave the signed-in app.
  final VoidCallback onAccountDeleted;

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen>
    with OwnedControllers {
  late final AccountDeletionController _controller;
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _mfa = MfaCodeEntry();

  @override
  void initState() {
    super.initState();
    _controller = registerController(
      widget.controller,
      () => widget.createController!(),
      onChanged: () {
        if (mounted) {
          setState(() {});
        }
      },
    );
    unawaited(_load());
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _mfa.dispose();
    super.dispose();
  }

  /// Reads what the deletion needs; on failure says why and closes the
  /// screen, which the account screen opens again.
  Future<void> _load() async {
    try {
      await _controller.load();
    } catch (error) {
      if (!mounted) return;
      await DialogUtils.showErrorDialog(context, error);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _delete(AccountDeletionRequirements requirements) async {
    // A second tap can land before the deleting state rebuilds the screen.
    if (_controller.isDeleting || !_formKey.currentState!.validate()) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    String? mfaCode;
    if (requirements.mfaEnabled) {
      mfaCode = _mfa.completeCode;
      if (mfaCode == null) {
        _mfa.error = l10n.mfaCodeRequired;
        return;
      }
    }
    final confirmed = await DialogUtils.showConfirmDialog(
      context,
      title: l10n.deleteAccountConfirmTitle,
      message: l10n.deleteAccountConfirmMessage,
      confirmText: l10n.deleteAccount,
      isDestructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }

    final Object? localDataError;
    try {
      localDataError = await _controller.deleteAccount(
        password: _passwordController.text,
        mfaCode: mfaCode,
      );
    } catch (error) {
      if (mounted) {
        await DialogUtils.showErrorDialog(context, error);
      }
      return;
    }

    if (mounted) {
      await DialogUtils.showMessage(context, l10n.deleteAccountDone);
    }
    if (localDataError != null && mounted) {
      await DialogUtils.showErrorDialog(context, localDataError);
    }
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
    widget.onAccountDeleted();
  }

  Future<void> _openWebApp() async {
    final l10n = AppLocalizations.of(context)!;
    final Uri uri;
    try {
      uri = await _controller.webAccountSettingsUri();
    } catch (error) {
      if (mounted) {
        await DialogUtils.showErrorDialog(context, error);
      }
      return;
    }
    final launched = await widget.urlLauncherService.launchExternalApplication(
      uri,
    );
    if (!launched && mounted) {
      await DialogUtils.showErrorDialog(context, l10n.openLinkFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final requirements = _controller.requirements;

    return AdaptiveScaffold(
      title: l10n.deleteAccount,
      body: _controller.isLoading || _controller.isDeleting
          ? const Center(child: AdaptiveLoadingIndicator())
          : requirements == null
          ? const SizedBox.shrink()
          : ListView(
              padding: readableContentPadding(context),
              children: [
                const SizedBox(height: UIConstants.paddingLarge),
                Text(l10n.deleteAccountWarning),
                const SizedBox(height: UIConstants.paddingLarge),
                if (requirements.hasLocalPassword)
                  _buildForm(l10n, requirements)
                else ...[
                  Text(l10n.deleteAccountInWebApp),
                  const SizedBox(height: UIConstants.paddingLarge),
                  AdaptiveButton(
                    label: l10n.deleteAccountOpenWebApp,
                    onPressed: _openWebApp,
                    expand: true,
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildForm(
    AppLocalizations l10n,
    AccountDeletionRequirements requirements,
  ) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdaptiveTextFormField(
              label: l10n.password,
              controller: _passwordController,
              obscureText: true,
              textInputAction: requirements.mfaEnabled
                  ? TextInputAction.next
                  : TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              autocorrect: false,
              enableSuggestions: false,
              prefixIcon: const AdaptiveIcon(
                materialIcon: Icons.lock,
                cupertinoIcon: CupertinoIcons.lock,
              ),
              validator: (value) =>
                  Validators.validateRequired(value, l10n, l10n.password),
            ),
            if (requirements.mfaEnabled) ...[
              const SizedBox(height: UIConstants.paddingLarge),
              // The server takes an authenticator or a backup code here.
              MfaCodeInput(
                entry: _mfa,
                acceptsBackupCodes: true,
                onSubmitted: () => _delete(requirements),
              ),
            ],
            const SizedBox(height: UIConstants.paddingLarge),
            AdaptiveButton(
              label: l10n.deleteAccount,
              onPressed: () => _delete(requirements),
              expand: true,
            ),
          ],
        ),
      ),
    );
  }
}
