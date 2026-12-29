import 'package:endurain/app/app_infrastructure.dart';
import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/auth_session_store.dart';
import 'package:endurain/core/auth/server_discovery_service.dart';
import 'package:endurain/core/auth/server_settings_service.dart';
import 'package:endurain/core/auth/server_version_service.dart';
import 'package:endurain/core/auth/sign_in_flow.dart';
import 'package:endurain/core/auth/sso_service.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/core/utils/server_url_resolver.dart';
import 'package:endurain/features/auth/controllers/server_compatibility_controller.dart';
import 'package:endurain/features/auth/services/account_deletion_service.dart';
import 'package:flutter/foundation.dart';

/// Wires the authentication feature: session storage, password/MFA login, SSO,
/// public server-settings discovery, the server version check, the
/// authenticated API client, and account deletion.
///
/// Depends only on [AppInfrastructure]; nothing in this module reaches into
/// another feature, so it can be reasoned about and tested in isolation.
/// [_resumeHeldUploads] is the one way out, supplied by the root.
class AuthModule {
  AuthModule(this._infra, {required this._resumeHeldUploads});

  final AppInfrastructure _infra;

  /// Starts the uploads held while the server was too old.
  final VoidCallback _resumeHeldUploads;

  /// The durable, serialized auth session (tokens, origin, profile).
  /// One HTTP client for every auth, SSO and settings call, so each failed
  /// request is recorded to diagnostics.
  late final BaseHttpClient http = BaseHttpClient(
    diagnostics: _infra.diagnostics,
  );

  late final AuthSessionStore session = AuthSessionStore(
    storage: _infra.secureStorage,
    config: _infra.config,
  );

  /// The step-by-step sign-in (`next_step`) shared by password and SSO
  /// sign-ins: an SSO sign-in of an account with MFA continues at
  /// [AuthService.verifyMfa], so both services must hold the same pending
  /// state.
  late final SignInFlow signInFlow = SignInFlow(
    sessionStore: session,
    http: http,
    storage: _infra.secureStorage,
    endpoints: _infra.endpoints,
  );

  /// Password/MFA login, token refresh, and logout.
  late final AuthService service = AuthService(
    storage: _infra.secureStorage,
    sessionStore: session,
    config: _infra.config,
    endpoints: _infra.endpoints,
    signInFlow: signInFlow,
    baseClient: http,
    diagnostics: _infra.diagnostics,
  );

  /// SSO/OAuth (PKCE) login against the server's identity providers.
  late final SsoService sso = SsoService(
    storage: _infra.secureStorage,
    sessionStore: session,
    config: _infra.config,
    endpoints: _infra.endpoints,
    signInFlow: signInFlow,
    baseClient: http,
  );

  /// Finds the server a typed domain points at.
  late final ServerDiscoveryService serverDiscovery = ServerDiscoveryService(
    client: http,
    config: _infra.config,
    endpoints: _infra.endpoints,
    diagnostics: _infra.diagnostics,
  );

  late final ServerUrlResolver _serverUrl = ServerUrlResolver(
    storage: _infra.secureStorage,
    config: _infra.config,
  );

  /// Public server-settings discovery (local-login/SSO availability).
  late final ServerSettingsService serverSettings = ServerSettingsService(
    urlResolver: _serverUrl,
    client: http,
    endpoints: _infra.endpoints,
  );

  /// Reads the server's release, to refuse one this app does not support.
  late final ServerVersionService serverVersion = ServerVersionService(
    urlResolver: _serverUrl,
    client: http,
    endpoints: _infra.endpoints,
  );

  /// Whether the signed-in server is supported; app-lifetime, so the banner
  /// and the uploads share one answer.
  late final ServerCompatibilityController serverCompatibility =
      ServerCompatibilityController(
        serverVersionService: serverVersion,
        onSupportRestored: _resumeHeldUploads,
        diagnostics: _infra.diagnostics,
      );

  /// Authenticated, token-refreshing multipart API client.
  late final ApiClient apiClient = ApiClient(
    storage: _infra.secureStorage,
    sessionStore: session,
    authService: service,
    config: _infra.config,
    baseClient: http,
    diagnostics: _infra.diagnostics,
  );

  /// Deletes the signed-in account on the server.
  late final AccountDeletionService accountDeletion = AccountDeletionService(
    apiClient: apiClient,
    endpoints: _infra.endpoints,
    config: _infra.config,
    readServerOrigin: session.getAuthenticatedOrigin,
  );
}
