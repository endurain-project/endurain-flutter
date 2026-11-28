import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/core/utils/validators.dart';
import 'package:endurain/features/auth/controllers/sign_up_controller.dart';
import 'package:endurain/features/auth/models/sign_up_result.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

/// Creates an account on the server the login screen connected to, then
/// says what the account needs before it can sign in.
///
/// Every way back to the login screen from a finished sign-up (its button,
/// the app-bar back button, the system back action) pops with the
/// [SignUpResult], so the login form can be filled in.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.controller, this.createController})
    : assert(
        controller != null || createController != null,
        'Pass a controller or a factory for one.',
      );

  /// Injected controller (tests); otherwise one is built with
  /// [createController] and owned by the screen.
  final SignUpController? controller;
  final SignUpController Function()? createController;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> with OwnedControllers {
  late final SignUpController _controller;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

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
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // A second tap can land before the loading state rebuilds the screen.
    if (_controller.isLoading || !_formKey.currentState!.validate()) {
      return;
    }
    try {
      await _controller.submit(
        name: _nameController.text,
        username: _usernameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        // The account's emails and interface start in the app's language.
        preferredLanguage: Localizations.localeOf(context).toLanguageTag(),
      );
    } catch (error) {
      if (mounted) {
        await DialogUtils.showErrorDialog(context, error);
      }
    }
  }

  Future<void> _resendVerification() async {
    if (_controller.isLoading) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    try {
      await _controller.resendVerification();
      if (mounted) {
        await DialogUtils.showMessage(context, l10n.signUpResendSent);
      }
    } catch (error) {
      if (mounted) {
        await DialogUtils.showErrorDialog(context, error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final result = _controller.result;

    return PopScope<SignUpResult>(
      // Once the account exists, a plain pop is turned into one that carries
      // the result.
      canPop: result == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && result != null) {
          Navigator.pop(context, result);
        }
      },
      child: AdaptiveScaffold(
        title: l10n.signUpCreateAccount,
        body: _controller.isLoading
            ? const Center(child: AdaptiveLoadingIndicator())
            : ListView(
                padding: readableContentPadding(context),
                children: [
                  const SizedBox(height: UIConstants.paddingLarge),
                  if (result == null)
                    _buildForm(l10n)
                  else
                    ..._buildResult(l10n, result),
                ],
              ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations l10n) {
    final passwordRequired = _controller.passwordRequired;
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdaptiveTextFormField(
              label: l10n.signUpName,
              controller: _nameController,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              prefixIcon: const AdaptiveIcon(
                materialIcon: Icons.badge,
                cupertinoIcon: CupertinoIcons.person_crop_rectangle,
              ),
              validator: (value) =>
                  Validators.validateRequired(value, l10n, l10n.signUpName),
            ),
            const SizedBox(height: UIConstants.paddingStandard),
            AdaptiveTextFormField(
              label: l10n.username,
              controller: _usernameController,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newUsername],
              autocorrect: false,
              enableSuggestions: false,
              prefixIcon: const AdaptiveIcon(
                materialIcon: Icons.person,
                cupertinoIcon: CupertinoIcons.person,
              ),
              validator: (value) => Validators.validateUsername(value, l10n),
            ),
            const SizedBox(height: UIConstants.paddingStandard),
            AdaptiveTextFormField(
              label: l10n.signUpEmail,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: passwordRequired
                  ? TextInputAction.next
                  : TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              enableSuggestions: false,
              prefixIcon: const AdaptiveIcon(
                materialIcon: Icons.email,
                cupertinoIcon: CupertinoIcons.mail,
              ),
              validator: (value) => Validators.validateEmail(value, l10n),
              onFieldSubmitted: passwordRequired ? null : (_) => _submit(),
            ),
            const SizedBox(height: UIConstants.paddingStandard),
            if (passwordRequired)
              ..._buildPasswordFields(l10n)
            else
              Text(l10n.signUpPasswordFromEmail),
            const SizedBox(height: UIConstants.paddingLarge),
            AdaptiveButton(
              label: l10n.signUpCreateAccount,
              onPressed: _submit,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPasswordFields(AppLocalizations l10n) {
    return [
      AdaptiveTextFormField(
        label: l10n.password,
        controller: _passwordController,
        obscureText: _controller.obscurePassword,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.newPassword],
        autocorrect: false,
        enableSuggestions: false,
        prefixIcon: const AdaptiveIcon(
          materialIcon: Icons.lock,
          cupertinoIcon: CupertinoIcons.lock,
        ),
        validator: (value) => Validators.validateNewPassword(
          value,
          l10n,
          minLength: _controller.passwordMinLength,
        ),
      ),
      const SizedBox(height: UIConstants.paddingStandard),
      AdaptiveTextFormField(
        label: l10n.signUpConfirmPassword,
        controller: _confirmPasswordController,
        obscureText: _controller.obscurePassword,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.newPassword],
        autocorrect: false,
        enableSuggestions: false,
        prefixIcon: const AdaptiveIcon(
          materialIcon: Icons.lock,
          cupertinoIcon: CupertinoIcons.lock,
        ),
        validator: (value) =>
            value == _passwordController.text ? null : l10n.passwordsDoNotMatch,
        onFieldSubmitted: (_) => _submit(),
      ),
      AdaptiveSwitchListTile(
        title: l10n.showPassword,
        value: !_controller.obscurePassword,
        onChanged: _controller.setPasswordVisible,
      ),
    ];
  }

  List<Widget> _buildResult(AppLocalizations l10n, SignUpResult result) {
    return [
      Text(switch (result.nextStep) {
        SignUpNextStep.checkEmail => l10n.signUpCheckEmail(result.email),
        SignUpNextStep.awaitApproval => l10n.signUpAwaitApproval,
        SignUpNextStep.signIn => l10n.signUpReady,
      }),
      const SizedBox(height: UIConstants.paddingLarge),
      AdaptiveButton(
        label: l10n.signUpBackToLogin,
        onPressed: () => Navigator.pop(context, result),
        expand: true,
      ),
      if (result.nextStep == SignUpNextStep.checkEmail) ...[
        const SizedBox(height: UIConstants.paddingStandard),
        AdaptiveButton(
          label: l10n.signUpResendVerification,
          onPressed: _resendVerification,
          variant: AdaptiveButtonVariant.secondary,
          expand: true,
        ),
      ],
    ];
  }
}
