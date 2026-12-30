import 'dart:async';
import 'dart:convert';

import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/auth_session_store.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/constants/api_constants.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:endurain/core/network/api_session_resolver.dart';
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
/// - authenticated JSON verbs ([getJsonObject], [getJson], [postJsonObject],
///   [patchJsonObject], [putJsonObject]) and [delete]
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
    _sessions = ApiSessionResolver(
      sessionStore: resolvedStore,
      authService:
          authService ??
          AuthService(sessionStore: resolvedStore, storage: storage),
      config: config,
    );
    _baseClient = baseClient ?? BaseHttpClient(diagnostics: _diagnostics);
    _uploadIdleTimeout = uploadIdleTimeout ?? ApiConstants.uploadIdleTimeout;
    _uploadAdapter = uploadAdapter ?? HttpMultipartUploadAdapter();
    _config = config;
  }

  late final ApiSessionResolver _sessions;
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
  /// The answer comes back with its body read, under the same size limit as
  /// the JSON verbs ([BaseHttpClient.readCapped]).
  ///
  /// A final `4xx`/`5xx` answer or a transport error is recorded to
  /// diagnostics, and a transport error becomes an [AppException] through
  /// [asTransportFailure], as `BaseHttpClient` does for the JSON verbs.
  Future<http.Response> uploadFile(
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

  Future<http.Response> _uploadFile(
    String endpoint,
    String filePath,
    String fieldName, {
    String? idempotencyKey,
    String? expectedOrigin,
    String? expectedProfileId,
  }) {
    // An upload that sends nothing more of its file, gets no response headers
    // after sending it, or gets no complete body after the headers, for the
    // idle timeout is aborted; a large file on a slow link keeps going as long
    // as it moves. Each attempt has its own trigger, so the retry after a
    // `401` is never aborted by the first attempt's. A retry of an upload the
    // server processed before the abort is safe: it carries the same
    // Idempotency-Key.
    Future<http.Response> upload(Uri url, String accessToken) async {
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
        Future<http.Response> send() async {
          final response = await _uploadAdapter.uploadFile(
            url: url,
            headers: {
              ApiConstants.authorizationHeader: 'Bearer $accessToken',
              ApiConstants.clientTypeHeader: ApiConstants.clientTypeValue,
              ..._idempotencyHeader(idempotencyKey),
            },
            filePath: filePath,
            fieldName: fieldName,
            abortTrigger: abort.future,
            onProgress: restartIdleTimer,
          );
          // The body gets a full idle window of its own.
          restartIdleTimer();
          return BaseHttpClient.readCapped(response);
        }

        return await Future.any([send(), timedOut.future]);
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
  ///
  /// [idempotencyKey] is as in [uploadFile]: a request repeated with the same
  /// key creates nothing twice. [ifMatch] is as in [patchJsonObject].
  Future<Map<String, dynamic>> postJsonObject(
    String endpoint, {
    Map<String, dynamic>? body,
    String? idempotencyKey,
    String? ifMatch,
    required AppErrorCode failureCode,
    String? expectedOrigin,
    String? expectedProfileId,
  }) => _sendJsonForObject(
    'POST',
    endpoint,
    body: body,
    extraHeaders: {
      ..._idempotencyHeader(idempotencyKey),
      ApiConstants.ifMatchHeader: ?ifMatch,
    },
    failureCode: failureCode,
    expectedOrigin: expectedOrigin,
    expectedProfileId: expectedProfileId,
  );

  /// Sends an authenticated `PATCH` with a JSON [body] and returns the decoded
  /// JSON object.
  ///
  /// [ifMatch] is the quoted entity tag of the version the caller read; the
  /// server refuses an edit of a newer one with `412`.
  Future<Map<String, dynamic>> patchJsonObject(
    String endpoint, {
    required Map<String, dynamic> body,
    required String ifMatch,
    required AppErrorCode failureCode,
    String? expectedOrigin,
    String? expectedProfileId,
  }) => _sendJsonForObject(
    'PATCH',
    endpoint,
    body: body,
    extraHeaders: {ApiConstants.ifMatchHeader: ifMatch},
    failureCode: failureCode,
    expectedOrigin: expectedOrigin,
    expectedProfileId: expectedProfileId,
  );

  /// Sends an authenticated `PUT` with a JSON [body] and returns the decoded
  /// JSON object. [ifMatch] is as in [patchJsonObject].
  Future<Map<String, dynamic>> putJsonObject(
    String endpoint, {
    required Map<String, dynamic> body,
    required String ifMatch,
    required AppErrorCode failureCode,
  }) => _sendJsonForObject(
    'PUT',
    endpoint,
    body: body,
    extraHeaders: {ApiConstants.ifMatchHeader: ifMatch},
    failureCode: failureCode,
  );

  /// Sends an authenticated `DELETE`. [ifMatch] is as in [patchJsonObject].
  ///
  /// Throws [AppException] with [failureCode] on a non-2xx response.
  Future<void> delete(
    String endpoint, {
    required String ifMatch,
    required AppErrorCode failureCode,
  }) => _sendAndDecode<void>(
    'DELETE',
    endpoint,
    extraHeaders: {ApiConstants.ifMatchHeader: ifMatch},
    failureCode: failureCode,
    decode: (_) {},
  );

  /// The header that names a request with [key], a quoted string.
  static Map<String, String> _idempotencyHeader(String? key) =>
      key == null || key.isEmpty
      ? const {}
      : {ApiConstants.idempotencyKeyHeader: '"$key"'};

  Future<Map<String, dynamic>> _sendJsonForObject(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? extraHeaders,
    required AppErrorCode failureCode,
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    return _sendAndDecode(
      method,
      endpoint,
      body: body == null ? null : jsonEncode(body),
      extraHeaders: {
        if (body != null)
          ApiConstants.contentTypeHeader: ApiConstants.contentTypeJson,
        ...?extraHeaders,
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
  Future<http.Response> _sendRetryingAfter401(
    String endpoint,
    Future<http.Response> Function(Uri url, String accessToken) send, {
    String? expectedOrigin,
    String? expectedProfileId,
  }) async {
    final session = await _sessions.validSession(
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
    final refreshed = await _sessions.refreshAfter401(
      serverUrl: serverUrl,
      rejectedAccessToken: session.accessToken,
      expectedOrigin: expectedOrigin,
      expectedProfileId: expectedProfileId,
    );
    final retried = await send(url, refreshed.accessToken);
    if (retried.statusCode == 401) {
      throw const AppException(AppErrorCode.sessionExpired);
    }
    return retried;
  }

  Map<String, String> _authHeaders(String token, [Map<String, String>? extra]) {
    return {ApiConstants.authorizationHeader: 'Bearer $token', ...?extra};
  }
}
