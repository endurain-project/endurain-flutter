import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/core/utils/server_url_resolver.dart';
import 'package:endurain/features/auth/models/sign_up_result.dart';

/// Creates accounts through the server's public, unauthenticated sign-up
/// routes, and asks for a sign-up's verification email again.
class SignUpService {
  SignUpService({
    BaseHttpClient? http,
    AppConfig config = AppConfig.defaults,
    ApiEndpoints? endpoints,
  }) : _http = http ?? BaseHttpClient(),
       _config = config,
       _endpoints = endpoints ?? ApiEndpoints(config);

  final BaseHttpClient _http;
  final AppConfig _config;
  final ApiEndpoints _endpoints;

  /// Asks [serverUrl] to create an account and returns what happens next.
  ///
  /// [password] is `null` when the server verifies the email address first:
  /// the password is then chosen from the emailed link, and the server
  /// refuses a request that carries one. [username] and [email] are sent
  /// trimmed and lowercased, as the server stores them. [preferredLanguage]
  /// is the BCP 47 tag the account's emails and interface start in.
  ///
  /// Throws [AppErrorCode.signUpFailed] when the server refuses, and
  /// [AppErrorCode.signUpStepUnsupported] for a next step this app does not
  /// know.
  Future<SignUpResult> requestSignUp({
    required String serverUrl,
    required String name,
    required String username,
    required String email,
    required String? password,
    required String preferredLanguage,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();
    final data = await _post(
      serverUrl,
      _endpoints.signUpRequestEndpoint,
      AppErrorCode.signUpFailed,
      {
        'name': name.trim(),
        'username': normalizedUsername,
        'email': normalizedEmail,
        'password': ?password,
        'preferred_language': preferredLanguage,
      },
    );
    return SignUpResult(
      nextStep: SignUpNextStep.parse(data['next_step']),
      username: normalizedUsername,
      email: normalizedEmail,
    );
  }

  /// Asks [serverUrl] to send the verification email of the sign-up that
  /// used [email] again. The server answers the same whether or not the
  /// address awaits verification, so success says nothing about the account.
  ///
  /// Throws [AppErrorCode.signUpResendFailed] when the server refuses.
  Future<void> resendVerification({
    required String serverUrl,
    required String email,
  }) async {
    await _post(
      serverUrl,
      _endpoints.signUpResendEndpoint,
      AppErrorCode.signUpResendFailed,
      {'email': email.trim().toLowerCase()},
    );
  }

  Future<Map<String, dynamic>> _post(
    String serverUrl,
    String path,
    AppErrorCode failureCode,
    Map<String, dynamic> body,
  ) async {
    final origin = ServerUrlResolver.normalize(serverUrl, config: _config);
    return _http.postJsonObject(
      Uri.parse('$origin$path'),
      jsonBody: body,
      failureCode: failureCode,
    );
  }
}
