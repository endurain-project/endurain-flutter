import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/server_discovery_service.dart';
import 'package:endurain/core/auth/server_settings_service.dart';
import 'package:endurain/core/auth/server_version_service.dart';
import 'package:endurain/core/auth/sso_service.dart';
import 'package:endurain/core/models/identity_provider.dart';
import 'package:endurain/core/models/server_settings.dart';

/// Coordinates the auth-related services used by the login flow.
///
/// This is a thin facade over [AuthService], [SsoService],
/// [ServerDiscoveryService], [ServerSettingsService] and
/// [ServerVersionService]. It is intentionally not a data repository: it owns
/// no storage and performs no caching. The name reflects its role of composing
/// several services behind a single login-facing API.
class AuthCoordinator {
  const AuthCoordinator({
    required this._authService,
    required SsoService ssoService,
    required this._serverDiscoveryService,
    required this._serverSettingsService,
    required this._serverVersionService,
  }) : _ssoService = ssoService;

  final AuthService _authService;
  final SsoService _ssoService;
  final ServerDiscoveryService _serverDiscoveryService;
  final ServerSettingsService _serverSettingsService;
  final ServerVersionService _serverVersionService;

  /// The base URL of the server [serverUrl] stands for, which its domain may
  /// publish (see [ServerDiscoveryService]).
  Future<String> discoverServerUrl(String serverUrl) {
    return _serverDiscoveryService.discover(serverUrl);
  }

  /// Throws `serverVersionUnsupported` when [serverUrl] runs a release older
  /// than this app supports.
  Future<void> ensureServerSupported(String serverUrl) {
    return _serverVersionService.ensureSupported(serverUrl: serverUrl);
  }

  Future<ServerSettings> getServerSettings(String serverUrl) {
    return _serverSettingsService.getServerSettings(serverUrl: serverUrl);
  }

  Future<List<IdentityProvider>> getEnabledProviders(String serverUrl) {
    return _ssoService.getEnabledProviders(serverUrl: serverUrl);
  }

  Future<String> initiateSsoLogin(
    IdentityProvider provider, {
    required String serverUrl,
  }) {
    return _ssoService.initiateOAuth(provider.slug, serverUrl: serverUrl);
  }

  Future<AuthResult> exchangeSsoSessionForTokens(String sessionId) {
    return _ssoService.exchangeSessionForTokens(sessionId);
  }

  Future<AuthResult> login({
    required String username,
    required String password,
    required String serverUrl,
  }) {
    return _authService.login(username, password, serverUrl: serverUrl);
  }

  /// Answers the pending MFA step of a password or an SSO sign-in.
  Future<AuthResult> verifyMfa(String mfaCode) {
    return _authService.verifyMfa(mfaCode);
  }

  /// Answers the pending password-change step.
  Future<AuthResult> changePassword(String newPassword) {
    return _authService.changePassword(newPassword);
  }

  /// Abandons a sign-in waiting for an MFA code or a new password.
  void cancelSignIn() {
    _authService.cancelSignIn();
  }

  /// Whether an SSO sign-in was started and is still waiting for its callback.
  bool get hasPendingSsoFlow => _ssoService.hasPendingFlow;

  void clearSsoPkce() {
    _ssoService.clearPkce();
  }
}
