import 'dart:convert';

import 'package:endurain/core/constants/api_constants.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:http/http.dart' as http;

class ApiResponse {
  const ApiResponse._();

  static Object? decodeJson(http.Response response) {
    try {
      return json.decode(response.body);
    } catch (error) {
      throw AppException(AppErrorCode.unexpectedResponseFormat, cause: error);
    }
  }

  static Map<String, dynamic> decodeJsonObject(http.Response response) {
    final data = decodeJson(response);
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    throw const AppException(AppErrorCode.unexpectedResponseFormat);
  }

  /// Decodes [response] with [decode] when its status is `2xx`, such as the
  /// `202 Accepted` of a queued job; any other status throws [failure] with
  /// [code].
  static T decodeOk<T>(
    http.Response response,
    AppErrorCode code,
    T Function(http.Response response) decode,
  ) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decode(response);
    }
    throw failure(response, code);
  }

  /// The problem `type` of the `503` the server answers every request with
  /// while it upgrades its stored data.
  static const String upgradeInProgressType =
      'urn:endurain:error:upgrade-in-progress';

  /// The problem `type` of the `409` refusing a request whose
  /// `Idempotency-Key` an earlier request still being served carries. Sent
  /// with a `Retry-After`, after which the repeated request gets that one's
  /// outcome.
  static const String idempotencyKeyInFlightType =
      'urn:endurain:error:idempotency-key-in-flight';

  /// The problem `type` of the `409` refusing what clashes with something the
  /// server already has.
  static const String conflictType = 'urn:endurain:error:conflict';

  /// The failed [response] as an [AppException] with [code], or with
  /// [AppErrorCode.serverUpgradeInProgress] when the server is upgrading: that
  /// refusal is the same for every request and says nothing about this one.
  static AppException failure(http.Response response, AppErrorCode code) {
    final type = problemType(response);
    final isUpgrading = type == upgradeInProgressType;
    return AppException(
      isUpgrading ? AppErrorCode.serverUpgradeInProgress : code,
      details: errorDetail(response),
      statusCode: response.statusCode,
      problemType: type,
      isTransient: isUpgrading,
      retryAfter: refusalRetryAfter(response.statusCode, response.headers),
    );
  }

  /// The `Retry-After` in [headers] (lower-cased names), given in seconds,
  /// the form Endurain sends; `null` when absent or malformed.
  static Duration? retryAfter(Map<String, String> headers) {
    final seconds = int.tryParse(
      headers[ApiConstants.retryAfterHeader]?.trim() ?? '',
    );
    return seconds == null || seconds < 0 ? null : Duration(seconds: seconds);
  }

  /// The [retryAfter] of a refusal whose [status] asks the client to wait
  /// before trying again; `null` for any other status.
  static Duration? refusalRetryAfter(int status, Map<String, String> headers) {
    return _pacingStatuses.contains(status) ? retryAfter(headers) : null;
  }

  /// Refusals whose `Retry-After` paces the next attempt.
  static const Set<int> _pacingStatuses = {408, 429, 503};

  /// The RFC 9457 problem `type` of [response], or `null` when its body is not
  /// a problem document.
  static String? problemType(http.Response response) {
    try {
      final data = json.decode(response.body);
      if (data is Map) {
        final type = data['type'];
        if (type is String && type.isNotEmpty) {
          return type;
        }
      }
    } catch (_) {
      // Not JSON: no problem document to read.
    }
    return null;
  }

  static String requiredString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    throw const AppException(AppErrorCode.unexpectedResponseFormat);
  }

  static int requiredPositiveInt(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is int && value > 0) {
      return value;
    }
    throw const AppException(AppErrorCode.unexpectedResponseFormat);
  }

  /// Error fields in priority order: RFC 9457 problem documents (`detail`,
  /// then `title`) followed by legacy `message`/`error` bodies.
  static const _errorKeys = ['detail', 'title', 'message', 'error'];

  /// Extracts a bounded error message from the first nonblank error field.
  static String? errorDetail(http.Response response) {
    if (response.body.trim().isEmpty) {
      return null;
    }

    try {
      final data = json.decode(response.body);
      if (data is Map) {
        for (final key in _errorKeys) {
          final value = _bounded(data[key]?.toString());
          if (value != null) {
            return value;
          }
        }
        return null;
      }
    } catch (_) {
      // Not JSON: only a plain-text answer is a message meant for people. An
      // HTML error page from a reverse proxy, or a body of unknown type, is
      // markup, so the caller falls back to its own message.
      return _isPlainText(response) ? _bounded(response.body) : null;
    }

    // JSON body but not a map (e.g. an array): do not surface raw content.
    return null;
  }

  static bool _isPlainText(http.Response response) =>
      response.headers['content-type']?.toLowerCase().startsWith(
        'text/plain',
      ) ??
      false;

  // Maximum character length returned as an error detail. Long or HTML bodies
  // are truncated to prevent arbitrary server text reaching the UI.
  static const int _maxDetailLength = 200;

  static String? _bounded(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.length <= _maxDetailLength) return trimmed;
    return '${trimmed.substring(0, _maxDetailLength)}\u2026';
  }
}
