import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:endurain/core/constants/api_constants.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:endurain/core/network/http_diagnostics.dart';
import 'package:endurain/core/network/redirect_policy_client.dart';
import 'package:http/http.dart' as http;

/// Returns [error] as a transient [AppException] with [error] as its cause
/// when it is a transport failure: [AppErrorCode.secureConnectionFailed] for a
/// TLS error, so the user is told to check the certificate rather than the
/// connection, and [AppErrorCode.networkUnavailable] for a socket or
/// HTTP-protocol error or an [http.ClientException]. Any other error is
/// returned unchanged.
///
/// An [http.RequestAbortedException] reaching a caller is never its own
/// timeout: that abort fails a request the timeout has already given up on.
Object asTransportFailure(Object error) {
  if (error is TlsException) {
    return AppException(
      AppErrorCode.secureConnectionFailed,
      cause: error,
      isTransient: true,
    );
  }
  if (error is SocketException ||
      error is HttpException ||
      error is http.ClientException) {
    return AppException(
      AppErrorCode.networkUnavailable,
      cause: error,
      isTransient: true,
    );
  }
  return error;
}

/// A thin wrapper around [http.Client] that provides standard unauthenticated
/// request helpers used by auth, SSO, and server-settings services.
///
/// Responsibilities:
/// - Merges the shared [ApiConstants.clientTypeHeader] into every request.
/// - Checks the HTTP status code and delegates JSON decoding to [ApiResponse].
/// - Throws [AppException] with a caller-supplied [AppErrorCode] on non-2xx
///   responses so callers never have to hand-roll the status/decode branch.
///
/// A transport failure (the server could not be reached, or the connection
/// broke) becomes [AppErrorCode.networkUnavailable] with the original error
/// as its cause, so every caller reports it the same way.
///
/// Every request goes through [RedirectPolicyClient], so a redirect can never
/// carry the bearer token to a different origin or downgrade to plain HTTP.
///
/// Bearer-token refresh and injection belong in `ApiClient`, not here.
///
/// Every failed request (a `4xx`/`5xx` answer, a timeout, or a transport
/// error) is recorded to [DiagnosticsRecorder] by endpoint template only
/// (see `diagnosticEndpoint`).
class BaseHttpClient {
  static const Set<String> _methods = {'GET', 'POST', 'PUT', 'PATCH', 'DELETE'};

  BaseHttpClient({
    http.Client? httpClient,
    Duration? timeout,
    DiagnosticsRecorder? diagnostics,
  }) : _client = RedirectPolicyClient(httpClient ?? http.Client()),
       _timeout = timeout ?? ApiConstants.defaultRequestTimeout,
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder();

  final http.Client _client;
  final Duration _timeout;
  final DiagnosticsRecorder _diagnostics;

  static const Map<String, String> _defaultHeaders = {
    ApiConstants.clientTypeHeader: ApiConstants.clientTypeValue,
  };

  // ---------------------------------------------------------------------------
  // Low-level request methods (return the raw response for callers that need
  // full control over the response, e.g. logout which accepts any status).
  // ---------------------------------------------------------------------------

  Future<http.Response> get(Uri url, {Map<String, String>? extraHeaders}) {
    return send('GET', url, extraHeaders: extraHeaders);
  }

  Future<http.Response> post(
    Uri url, {
    Map<String, String>? extraHeaders,
    Object? body,
  }) {
    return send('POST', url, extraHeaders: extraHeaders, body: body);
  }

  /// Sends a request with the given [method], merging the shared default
  /// headers, applying the configured timeout, and converting a timeout into
  /// an [AppException] with [AppErrorCode.requestTimeout].
  ///
  /// The timeout covers the whole exchange, up to the last byte of the body,
  /// and aborts the request when it fires so the connection is not left open
  /// for an answer nobody reads.
  ///
  /// A `POST` or `PATCH` [body] is a [String], a `List<int>` or a
  /// `Map<String, String>` of form fields, as [http.Client.post] takes it; a
  /// `GET` sends none.
  ///
  /// Returns the raw [http.Response]; status checking and JSON decoding are the
  /// caller's responsibility (or use the high-level helpers below).
  ///
  /// Throws [AppException] with [AppErrorCode.unsupportedHttpMethod] for an
  /// unrecognized [method], and with [AppErrorCode.networkUnavailable] or
  /// [AppErrorCode.secureConnectionFailed] when the server cannot be reached
  /// (see [asTransportFailure]).
  Future<http.Response> send(
    String method,
    Uri url, {
    Map<String, String>? extraHeaders,
    Object? body,
  }) {
    if (!_methods.contains(method)) {
      throw AppException(AppErrorCode.unsupportedHttpMethod, details: method);
    }
    final abort = Completer<void>();
    final request = http.AbortableRequest(
      method,
      url,
      abortTrigger: abort.future,
    )..headers.addAll(_mergeHeaders(extraHeaders));
    final stopwatch = Stopwatch()..start();
    // The abort makes the abandoned exchange fail later; `timeout` keeps
    // listening to it, so that failure is consumed rather than unhandled.
    return _sendAndRead(request, method == 'GET' ? null : body)
        .timeout(
          _timeout,
          onTimeout: () {
            abort.complete();
            throw const AppException(AppErrorCode.requestTimeout);
          },
        )
        .then(
          (response) {
            if (response.statusCode >= 400) {
              recordHttpFailure(
                _diagnostics,
                method: method,
                url: url,
                elapsed: stopwatch.elapsed,
                status: response.statusCode,
              );
            }
            return response;
          },
          onError: (Object error, StackTrace stackTrace) {
            recordHttpFailure(
              _diagnostics,
              method: method,
              url: url,
              elapsed: stopwatch.elapsed,
              error: error,
            );
            return Future<http.Response>.error(
              asTransportFailure(error),
              stackTrace,
            );
          },
        );
  }

  Future<http.Response> _sendAndRead(http.Request request, Object? body) async {
    switch (body) {
      case null:
        break;
      case String():
        request.body = body;
      case List<Object?>():
        request.bodyBytes = body.cast<int>();
      case Map<Object?, Object?>():
        request.bodyFields = body.cast<String, String>();
      default:
        throw ArgumentError(
          'Unsupported request body type ${body.runtimeType}',
        );
    }
    return readCapped(await _client.send(request));
  }

  /// Reads [response] like [http.Response.fromStream], refusing a body over
  /// [ApiConstants.maxResponseBytes] with
  /// [AppErrorCode.unexpectedResponseFormat] as soon as it is known to be one.
  /// `ApiClient` reads its upload answers through it too.
  static Future<http.Response> readCapped(
    http.StreamedResponse response,
  ) async {
    const limit = ApiConstants.maxResponseBytes;
    final declared = response.contentLength;
    if (declared != null && declared > limit) {
      // Cancelled unread: a body never listened to would keep its connection.
      await response.stream.listen(null).cancel();
      throw const AppException(
        AppErrorCode.unexpectedResponseFormat,
        details: 'response too large',
      );
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response.stream) {
      if (bytes.length + chunk.length > limit) {
        // Leaving the loop cancels the subscription, which closes the stream.
        throw const AppException(
          AppErrorCode.unexpectedResponseFormat,
          details: 'response too large',
        );
      }
      bytes.add(chunk);
    }
    return http.Response.bytes(
      bytes.takeBytes(),
      response.statusCode,
      request: response.request,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  // ---------------------------------------------------------------------------
  // High-level helpers: check status, decode JSON, throw on failure.
  // ---------------------------------------------------------------------------

  /// Makes a GET request and returns the decoded JSON object.
  ///
  /// Throws [AppException] with [failureCode] when the server returns a
  /// non-2xx status. Throws [AppException] with
  /// [AppErrorCode.unexpectedResponseFormat] when the body is not a JSON
  /// object.
  Future<Map<String, dynamic>> getJsonObject(
    Uri url, {
    Map<String, String>? extraHeaders,
    required AppErrorCode failureCode,
  }) async {
    final response = await get(url, extraHeaders: extraHeaders);
    return ApiResponse.decodeOk(
      response,
      failureCode,
      ApiResponse.decodeJsonObject,
    );
  }

  /// Makes a GET request and returns the decoded JSON value (object or list).
  ///
  /// Throws [AppException] with [failureCode] on non-2xx responses.
  Future<Object?> getJson(
    Uri url, {
    Map<String, String>? extraHeaders,
    required AppErrorCode failureCode,
  }) async {
    final response = await get(url, extraHeaders: extraHeaders);
    return ApiResponse.decodeOk(response, failureCode, ApiResponse.decodeJson);
  }

  /// Makes a POST request with a JSON body and returns the decoded JSON object.
  ///
  /// [jsonBody] is encoded automatically. Pass a pre-encoded [String] or
  /// form-encoded body via [rawBody] and set [extraHeaders] to the appropriate
  /// Content-Type if needed.
  ///
  /// Throws `AppException` with [failureCode] on non-2xx responses.
  Future<Map<String, dynamic>> postJsonObject(
    Uri url, {
    Map<String, String>? extraHeaders,
    Map<String, dynamic>? jsonBody,
    Object? rawBody,
    required AppErrorCode failureCode,
  }) async {
    assert(
      jsonBody == null || rawBody == null,
      'Provide either jsonBody or rawBody, not both.',
    );
    final encodedBody = jsonBody != null ? jsonEncode(jsonBody) : rawBody;
    final headers = jsonBody != null
        ? {
            ApiConstants.contentTypeHeader: ApiConstants.contentTypeJson,
            ...?extraHeaders,
          }
        : extraHeaders;
    final response = await post(url, extraHeaders: headers, body: encodedBody);
    return ApiResponse.decodeOk(
      response,
      failureCode,
      ApiResponse.decodeJsonObject,
    );
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  Map<String, String> _mergeHeaders(Map<String, String>? extra) {
    if (extra == null || extra.isEmpty) {
      return _defaultHeaders;
    }
    return {..._defaultHeaders, ...extra};
  }
}
