import 'dart:async';
import 'dart:convert';

import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/auth_session_store.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/constants/api_constants.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/core/network/http_diagnostics.dart';
import 'package:endurain/core/services/platform/multipart_upload_adapter.dart';
import 'package:endurain/core/utils/server_url_resolver.dart';
import 'package:http/http.dart' as http;

/// Authenticated API surface for the Endurain server.
///
/// Wraps an unauthenticated [BaseHttpClient] with the bearer-token concerns:
/// it resolves the active session's server origin, attaches a valid access
/// token, proactively refreshes a token that is about to expire, and
/// transparently refreshes-and-retries once on a `401`. Every request is scoped
/// to the expected connection profile so a response can never be applied to the
/// wrong account after a session change.
///
/// Two request families share this machinery:
/// - authenticated JSON verbs ([getJsonObject], [getJson], [postJsonObject])
///   for the server-sync endpoints, and
/// - multipart [uploadFile] for activity file uploads.
///
/// The unauthenticated auth/SSO/server-settings calls that first establish a
/// session use [BaseHttpClient] directly instead.
class ApiClient {
  ApiClient({
    SecureStorageService? storage,
    AuthSessionStore? sessionStore,
    AuthService? authService,
    BaseHttpClient? baseClient,
    MultipartUploadAdapter? uploadAdapter,
    Duration? uploadIdleTimeout,
    AppConfig config = AppConfig.defaults,
    DiagnosticsRecorder? diagnostics,
  }) : _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder() {
    final resolvedStore =
        sessionStore ??
        AuthSessionStore(
          storage: storage ?? SecureStorageService(),
          config: config,
        );
    _sessionStore = resolvedStore;
    _authService =
        authService ??
        AuthService(sessionStore: resolvedStore, storage: storage);
    _baseClient = baseClient ?? BaseHttpClient(diagnostics: _diagnostics);
    _uploadIdleTimeout = uploadIdleTimeout ?? ApiConstants.uploadIdleTimeout;
    _uploadAdapter = uploadAdapter ?? HttpMultipartUploadAdapter();
    _config = config;
  }

  late final AuthSessionStore _sessionStore;
  late final AuthService _authService;
  late final BaseHttpClient _baseClient;
  late final MultipartUploadAdapter _uploadAdapter;
  late final Duration _uploadIdleTimeout;
  late final AppConfig _config;
  final DiagnosticsRecorder _diagnostics;

  /// Upload a file with multipart/form-data
  ///
  /// When [idempotencyKey] is provided it is sent as the
  /// [ApiConstants.idempotencyKeyHeader], so the server recognizes a retried
  /// upload of the same activity. It must be printable ASCII without `"` or
  /// `\`: the header is a quoted string, and no key the app makes needs
  /// escaping.
  ///
  /// A final `4xx`/`5xx` answer or a transport error is recorded to
  /// diagnostics, and a transport error becomes an [AppException] through
  /// [asTransportFailure], as `BaseHttpClient` does for the JSON verbs.
  Future<http.StreamedResponse> uploadFile(
    String endpoint,
    String filePath,
    String fieldName, {
    String? idempotencyKey,
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    final stopwatch = Stopwatch()..start();
    // Only the path matters: the template drops the host.
    final url = Uri.parse(endpoint);
    try {
      final response = await _uploadFile(
        endpoint,
        filePath,
        fieldName,
        idempotencyKey: idempotencyKey,
        expectedOrigin: expectedOrigin,
        expectedProfileId: expectedProfileId,
      );
      if (response.statusCode >= 400) {
        recordHttpFailure(
          _diagnostics,
          method: 'POST',
          url: url,
          elapsed: stopwatch.elapsed,
          status: response.statusCode,
        );
      }
      return response;
    } catch (error, stackTrace) {
      recordHttpFailure(
        _diagnostics,
        method: 'POST',
        url: url,
        elapsed: stopwatch.elapsed,
        error: error,
      );
      Error.throwWithStackTrace(asTransportFailure(error), stackTrace);
    }
  }

  Future<http.StreamedResponse> _uploadFile(
    String endpoint,
    String filePath,
    String fieldName, {
    String? idempotencyKey,
    String? expectedOrigin,
    String? expectedProfileId,
  }) {
    // An upload that sends nothing more of its file, or gets no response
    // headers after sending it, for the idle timeout is aborted; a large file
    // on a slow link keeps going as long as it moves. Each attempt has its
    // own trigger, so the retry after a `401` is never aborted by the first
    // attempt's. A retry of an upload the server processed before the abort
    // is safe: it carries the same Idempotency-Key.
    Future<http.StreamedResponse> upload(Uri url, String accessToken) async {
      final abort = Completer<void>();
      final timedOut = Completer<Never>();
      Timer? idle;
      void restartIdleTimer() {
        idle?.cancel();
        idle = Timer(_uploadIdleTimeout, () {
          abort.complete();
          timedOut.completeError(
            const AppException(AppErrorCode.requestTimeout),
          );
        });
      }

      restartIdleTimer();
      try {
        return await Future.any([
          _uploadAdapter.uploadFile(
            url: url,
            headers: {
              ApiConstants.authorizationHeader: 'Bearer $accessToken',
              ApiConstants.clientTypeHeader: ApiConstants.clientTypeValue,
              if (idempotencyKey != null && idempotencyKey.isNotEmpty)
                ApiConstants.idempotencyKeyHeader: '"$idempotencyKey"',
            },
            filePath: filePath,
            fieldName: fieldName,
            abortTrigger: abort.future,
            onProgress: restartIdleTimer,
          ),
          timedOut.future,
        ]);
      } finally {
        idle?.cancel();
      }
    }

    return _sendRetryingAfter401(
      endpoint,
      upload,
      expectedOrigin: expectedOrigin,
      expectedProfileId: expectedProfileId,
    );
  }

  // ── Authenticated JSON verbs ─────────────────────────────────────────────

  /// Sends an authenticated `GET` and returns the decoded JSON object.
  ///
  /// Throws [AppException] with [failureCode] on a non-2xx response.
  Future<Map<String, dynamic>> getJsonObject(
    String endpoint, {
    required AppErrorCode failureCode,
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    return _sendAndDecode(
      'GET',
      endpoint,
      failureCode: failureCode,
      decode: ApiResponse.decodeJsonObject,
      expectedOrigin: expectedOrigin,
      expectedProfileId: expectedProfileId,
    );
  }

  /// Sends an authenticated `GET` and returns the decoded JSON object with the
  /// response headers (lower-cased names), for reads whose headers matter,
  /// such as the `Retry-After` of a job.
  ///
  /// Throws [AppException] with [failureCode] on a non-2xx response.
  Future<({Map<String, dynamic> body, Map<String, String> headers})>
  getJsonObjectWithHeaders(
    String endpoint, {
    required AppErrorCode failureCode,
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    return _sendAndDecode(
      'GET',
      endpoint,
      failureCode: failureCode,
      decode: (response) => (
        body: ApiResponse.decodeJsonObject(response),
        headers: response.headers,
      ),
      expectedOrigin: expectedOrigin,
      expectedProfileId: expectedProfileId,
    );
  }

  /// Sends an authenticated `GET` and returns the decoded JSON value (object or
  /// list).
  ///
  /// Throws [AppException] with [failureCode] on a non-2xx response.
  Future<Object?> getJson(
    String endpoint, {
    required AppErrorCode failureCode,
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    return _sendAndDecode(
      'GET',
      endpoint,
      failureCode: failureCode,
      decode: ApiResponse.decodeJson,
      expectedOrigin: expectedOrigin,
      expectedProfileId: expectedProfileId,
    );
  }

  /// Sends an authenticated `POST` with an optional JSON [body] and returns the
  /// decoded JSON object.
  Future<Map<String, dynamic>> postJsonObject(
    String endpoint, {
    Map<String, dynamic>? body,
    required AppErrorCode failureCode,
    String? expectedOrigin,
    String? expectedProfileId,
  }) => _sendJsonForObject(
    'POST',
    endpoint,
    body: body,
    failureCode: failureCode,
    expectedOrigin: expectedOrigin,
    expectedProfileId: expectedProfileId,
  );

  Future<Map<String, dynamic>> _sendJsonForObject(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    required AppErrorCode failureCode,
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    return _sendAndDecode(
      method,
      endpoint,
      body: body == null ? null : jsonEncode(body),
      extraHeaders: body == null
          ? null
          : const {
              ApiConstants.contentTypeHeader: ApiConstants.contentTypeJson,
            },
      failureCode: failureCode,
      decode: ApiResponse.decodeJsonObject,
      expectedOrigin: expectedOrigin,
      expectedProfileId: expectedProfileId,
    );
  }

  /// Sends an authorized request and decodes the response with [decode] when
  /// its status is `2xx`; any other status throws [ApiResponse.failure] with
  /// [failureCode].
  Future<T> _sendAndDecode<T>(
    String method,
    String endpoint, {
    Object? body,
    Map<String, String>? extraHeaders,
    required AppErrorCode failureCode,
    required T Function(http.Response response) decode,
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    final response = await _sendAuthorized(
      method,
      endpoint,
      body: body,
      extraHeaders: extraHeaders,
      expectedOrigin: expectedOrigin,
      expectedProfileId: expectedProfileId,
    );
    return ApiResponse.decodeOk(response, failureCode, decode);
  }

  /// Issues [method] against `<origin><endpoint>` with a bearer token; see
  /// [_sendRetryingAfter401].
  Future<http.Response> _sendAuthorized(
    String method,
    String endpoint, {
    Object? body,
    Map<String, String>? extraHeaders,
    String? expectedOrigin,
    String? expectedProfileId,
  }) {
    return _sendRetryingAfter401(
      endpoint,
      (url, accessToken) => _baseClient.send(
        method,
        url,
        extraHeaders: _authHeaders(accessToken, extraHeaders),
        body: body,
      ),
      expectedOrigin: expectedOrigin,
      expectedProfileId: expectedProfileId,
    );
  }

  /// Resolves the active session and [send]s to `<origin><endpoint>` with its
  /// access token. A `401` refreshes the session and sends once more; a `401`
  /// that persists after the refresh throws [AppErrorCode.sessionExpired].
  /// The body of a `401` is read to the end, so its connection is freed.
  Future<R> _sendRetryingAfter401<R extends http.BaseResponse>(
    String endpoint,
    Future<R> Function(Uri url, String accessToken) send, {
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    final session = await _getValidSession(
      expectedOrigin: expectedOrigin,
      expectedProfileId: expectedProfileId,
    );
    final serverUrl = ServerUrlResolver.normalize(
      session.origin,
      config: _config,
    );
    final url = Uri.parse('$serverUrl$endpoint');

    final response = await send(url, session.accessToken);
    if (response.statusCode != 401) {
      return response;
    }
    await _discardBody(response);
    final refreshed = await _refreshSessionAfter401(
      serverUrl: serverUrl,
      rejectedAccessToken: session.accessToken,
      expectedOrigin: expectedOrigin,
      expectedProfileId: expectedProfileId,
    );
    final retried = await send(url, refreshed.accessToken);
    if (retried.statusCode == 401) {
      await _discardBody(retried);
      throw const AppException(AppErrorCode.sessionExpired);
    }
    return retried;
  }

  /// Reads a streamed body to the end; a buffered one is already read.
  Future<void> _discardBody(http.BaseResponse response) async {
    if (response is http.StreamedResponse) {
      await response.stream.drain<void>();
    }
  }

  Map<String, String> _authHeaders(String token, [Map<String, String>? extra]) {
    return {ApiConstants.authorizationHeader: 'Bearer $token', ...?extra};
  }

  /// Refreshes the session after a `401` refused [rejectedAccessToken],
  /// returning the refreshed session when it still matches the expected
  /// profile and origin. When the stored session already holds another access
  /// token, a concurrent request refreshed it meanwhile: that session is
  /// returned without rotating the refresh token a second time.
  ///
  /// Throws [AppErrorCode.transientAuthUnavailable] when the refresh could not
  /// complete but the profile's session is still present (retryable),
  /// [AppErrorCode.serverUpgradeInProgress] when the server is upgrading
  /// (retryable), or [AppErrorCode.sessionExpired] when the session is gone or
  /// no longer matches (terminal).
  Future<AuthSession> _refreshSessionAfter401({
    required String serverUrl,
    required String rejectedAccessToken,
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    final current = await _sessionStore.readSession();
    if (current == null || current.accessToken == rejectedAccessToken) {
      final refreshed = await _authService.refreshToken();
      if (!refreshed) {
        final retainedSession = await _sessionStore.readSession();
        if (_matchesExpectedProfile(
          retainedSession,
          expectedOrigin: expectedOrigin,
          expectedProfileId: expectedProfileId,
        )) {
          // The refresh could not complete (transient network/server issue)
          // but the session for this profile is still present. Signal a
          // retryable condition rather than a terminal session-expired error.
          throw const AppException(AppErrorCode.transientAuthUnavailable);
        }
        throw const AppException(AppErrorCode.sessionExpired);
      }
    }

    final refreshedSession = await _sessionStore.readSession();
    if (!_matchesExpectedProfile(
          refreshedSession,
          expectedOrigin: expectedOrigin,
          expectedProfileId: expectedProfileId,
        ) ||
        refreshedSession!.origin != serverUrl ||
        refreshedSession.accessToken.isEmpty) {
      throw const AppException(AppErrorCode.sessionExpired);
    }
    return refreshedSession;
  }

  Future<AuthSession> _getValidSession({
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    var session = await _sessionStore.readSession();
    if (!_matchesExpectedProfile(
      session,
      expectedOrigin: expectedOrigin,
      expectedProfileId: expectedProfileId,
    )) {
      throw const AppException(AppErrorCode.notAuthenticated);
    }

    if (DateTime.now()
        .toUtc()
        .add(const Duration(minutes: 2))
        .isAfter(session!.accessTokenExpiresAt)) {
      final refreshed = await _authService.refreshToken();
      session = await _sessionStore.readSession();
      if (!_matchesExpectedProfile(
        session,
        expectedOrigin: expectedOrigin,
        expectedProfileId: expectedProfileId,
      )) {
        throw const AppException(AppErrorCode.sessionExpired);
      }
      if (!refreshed) {
        // Token expiring soon and the proactive refresh failed transiently;
        // the session is retained, so surface a retryable error.
        throw const AppException(AppErrorCode.transientAuthUnavailable);
      }
    }

    if (session!.accessToken.isEmpty) {
      throw const AppException(AppErrorCode.notAuthenticated);
    }
    return session;
  }

  bool _matchesExpectedProfile(
    AuthSession? session, {
    String? expectedOrigin,
    String? expectedProfileId,
  }) {
    if (session == null) {
      return false;
    }
    if (expectedProfileId != null && session.profileId != expectedProfileId) {
      return false;
    }
    if (expectedOrigin == null) {
      return true;
    }
    final normalizedExpected = ServerUrlResolver.normalize(
      expectedOrigin,
      config: _config,
    );
    return session.origin == normalizedExpected;
  }
}
