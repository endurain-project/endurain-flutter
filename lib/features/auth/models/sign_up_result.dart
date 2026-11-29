import 'package:endurain/core/models/app_exception.dart';

/// What a new account needs before it can sign in, as the server's sign-up
/// answer names it (`next_step`).
enum SignUpNextStep {
  /// The account is ready; the user signs in.
  signIn('sign_in'),

  /// A verification email was sent; its link verifies the address and
  /// chooses the password.
  checkEmail('check_email'),

  /// An administrator must approve the account first.
  awaitApproval('await_approval');

  const SignUpNextStep(this.wireValue);

  /// The value the server sends.
  final String wireValue;

  /// The step [value] names. The server's set is open, so a value this app
  /// does not know throws [AppErrorCode.signUpStepUnsupported] rather than
  /// guessing what happens next.
  static SignUpNextStep parse(Object? value) {
    for (final step in values) {
      if (step.wireValue == value) {
        return step;
      }
    }
    throw const AppException(AppErrorCode.signUpStepUnsupported);
  }
}

/// A completed sign-up: what happens next, and the details the login screen
/// shows or fills in afterwards.
class SignUpResult {
  const SignUpResult({
    required this.nextStep,
    required this.username,
    required this.email,
  });

  final SignUpNextStep nextStep;

  /// The username as sent, so the login form can be filled in with it.
  final String username;

  /// The address as sent, which a verification email went to and a resend
  /// goes to again.
  final String email;
}
