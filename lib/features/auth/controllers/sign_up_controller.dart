import 'package:endurain/core/models/server_settings.dart';
import 'package:endurain/features/auth/models/sign_up_result.dart';
import 'package:endurain/features/auth/services/sign_up_service.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// State of the sign-up screen for one server: the form's policy, the
/// request in flight, and the finished sign-up.
class SignUpController extends SafeNotifier {
  SignUpController({
    required SignUpService signUpService,
    required String serverUrl,
    required ServerSettings serverSettings,
  }) : _signUpService = signUpService,
       _serverUrl = serverUrl,
       _serverSettings = serverSettings;

  final SignUpService _signUpService;
  final String _serverUrl;
  final ServerSettings _serverSettings;

  bool _isLoading = false;
  bool _obscurePassword = true;
  SignUpResult? _result;

  bool get isLoading => _isLoading;
  bool get obscurePassword => _obscurePassword;

  /// Whether the form asks for a password. A server that verifies the email
  /// address first has the password chosen from the emailed link instead.
  bool get passwordRequired => !_serverSettings.signupRequireEmailVerification;

  /// The shortest password the server accepts for a new (regular) account.
  int get passwordMinLength => _serverSettings.passwordLengthRegularUsers;

  /// The finished sign-up, or `null` while the form is shown.
  SignUpResult? get result => _result;

  void setPasswordVisible(bool visible) {
    _obscurePassword = !visible;
    notify();
  }

  /// Creates the account. On success [result] holds what happens next; a
  /// refusal is rethrown as the service's `AppException` for the screen to
  /// show, and the form stays filled in.
  Future<void> submit({
    required String name,
    required String username,
    required String email,
    required String password,
    required String preferredLanguage,
  }) {
    return _busy(() async {
      final result = await _signUpService.requestSignUp(
        serverUrl: _serverUrl,
        name: name,
        username: username,
        email: email,
        password: passwordRequired ? password : null,
        preferredLanguage: preferredLanguage,
      );
      if (!isDisposed) {
        _result = result;
      }
    });
  }

  /// Sends the finished sign-up's verification email again; call it only
  /// once [result] is set. A refusal is rethrown for the screen to show.
  Future<void> resendVerification() {
    final email = _result!.email;
    return _busy(
      () => _signUpService.resendVerification(
        serverUrl: _serverUrl,
        email: email,
      ),
    );
  }

  Future<void> _busy(Future<void> Function() action) async {
    _isLoading = true;
    notify();
    try {
      await action();
    } finally {
      // The screen may have closed while the request was in flight.
      if (!isDisposed) {
        _isLoading = false;
        notify();
      }
    }
  }
}
