import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:endurain/core/utils/server_url_resolver.dart';
import 'package:endurain/features/auth/models/account_deletion_requirements.dart';

/// Deletes the signed-in account, and everything the server keeps for it.
///
/// The server first asks the user to prove who they are again (a step-up):
/// the current password, plus an MFA code when MFA is on. An account without a
/// local password proves it with a fresh identity-provider sign-in instead,
/// whose result the server hands back only to its web app, so such an account
/// is deleted there ([webAccountSettingsUri]).
class AccountDeletionService {
  AccountDeletionService({
    required ApiClient apiClient,
    required ApiEndpoints endpoints,
    required AppConfig config,
    required Future<String?> Function() readServerOrigin,
  }) : _apiClient = apiClient,
       _endpoints = endpoints,
       _config = config,
       _readServerOrigin = readServerOrigin;

  final ApiClient _apiClient;
  final ApiEndpoints _endpoints;
  final AppConfig _config;
  final Future<String?> Function() _readServerOrigin;

  /// RFC 9457 problem types the deletion route answers with.
  static const _stepUpFailedType = 'urn:endurain:error:step-up-failed';
  static const _lastAdministratorType = 'urn:endurain:error:last-administrator';

  /// The web app's page that deletes the account.
  static const _webAccountSettingsPath = '/settings/security';

  /// Reads whether the account has a password and whether MFA is on, which
  /// decide how the deletion is confirmed.
  Future<AccountDeletionRequirements> loadRequirements() async {
    final Map<String, dynamic> profile;
    try {
      profile = await _apiClient.getJsonObject(
        _endpoints.profileEndpoint,
        failureCode: AppErrorCode.accountDeletionLoadFailed,
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw AppException(AppErrorCode.accountDeletionLoadFailed, cause: error);
    }
    final hasLocalPassword = profile['has_local_password'];
    final mfaEnabled = profile['mfa_enabled'];
    if (hasLocalPassword is! bool || mfaEnabled is! bool) {
      throw const AppException(AppErrorCode.unexpectedResponseFormat);
    }
    return AccountDeletionRequirements(
      hasLocalPassword: hasLocalPassword,
      mfaEnabled: mfaEnabled,
    );
  }

  /// Asks the server to delete the account, confirmed with [password] and,
  /// when MFA is on, [mfaCode]. The server signs the account out at once and
  /// erases its data in the background; that cannot be undone.
  ///
  /// A refusal throws [AppErrorCode.accountDeletionStepUpFailed],
  /// [AppErrorCode.accountDeletionLastAdministrator] or
  /// [AppErrorCode.accountDeletionAlreadyPending]; anything else that keeps
  /// the request from completing throws [AppErrorCode.accountDeletionFailed],
  /// or the session's or connection's own error (for example
  /// [AppErrorCode.sessionExpired] or [AppErrorCode.networkUnavailable]).
  Future<void> deleteAccount({
    required String password,
    String? mfaCode,
  }) async {
    try {
      await _apiClient.postJsonObject(
        _endpoints.deleteAccountEndpoint,
        body: {
          'step_up': {'current_password': password, 'mfa_code': ?mfaCode},
        },
        failureCode: AppErrorCode.accountDeletionFailed,
      );
    } on AppException catch (error) {
      if (error.code != AppErrorCode.accountDeletionFailed) {
        rethrow;
      }
      throw AppException(
        _refusalCode(error),
        details: error.details,
        statusCode: error.statusCode,
        problemType: error.problemType,
        cause: error,
      );
    } catch (error) {
      throw AppException(AppErrorCode.accountDeletionFailed, cause: error);
    }
  }

  /// The web app's page where an account without a password is deleted, on
  /// the server the user is signed in to.
  Future<Uri> webAccountSettingsUri() async {
    final origin = await _readServerOrigin();
    if (origin == null) {
      throw const AppException(AppErrorCode.notAuthenticated);
    }
    final serverUrl = ServerUrlResolver.normalize(origin, config: _config);
    return Uri.parse('$serverUrl$_webAccountSettingsPath');
  }

  static AppErrorCode _refusalCode(AppException error) {
    return switch (error.problemType) {
      _stepUpFailedType => AppErrorCode.accountDeletionStepUpFailed,
      _lastAdministratorType => AppErrorCode.accountDeletionLastAdministrator,
      ApiResponse.conflictType => AppErrorCode.accountDeletionAlreadyPending,
      _ => AppErrorCode.accountDeletionFailed,
    };
  }
}
