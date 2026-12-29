import 'dart:async';
import 'dart:io';

import 'package:endurain/core/models/app_exception.dart';
import 'package:http/http.dart' as http;

/// Controls how many times `ActivityUploadService.performUploadAttempt`
/// retries transient failures and how long it waits between attempts.
///
/// Set [maxAttempts] to `1` (the default) to disable automatic retry and keep
/// the same single-attempt behaviour as before. Set it to a higher value for
/// post-recording uploads that benefit from silent recovery.
///
/// Between attempts it waits [retryDelay], or longer when the failed response
/// carried a `Retry-After`. A `Retry-After` beyond [maxRetryAfter] is not
/// waited out in-process: the attempt ends there and the record is uploaded by
/// a queue drain once that time has passed.
///
/// Inject a no-op [delay] in tests to avoid real sleeps.
class ActivityUploadRetryPolicy {
  const ActivityUploadRetryPolicy({
    this.maxAttempts = 1,
    this.retryDelay = const Duration(seconds: 2),
    this.maxRetryAfter = const Duration(seconds: 60),
    Future<void> Function(int attempt, Duration wait)? delay,
  }) : delay = delay ?? _defaultDelay;

  final int maxAttempts;

  /// The wait between attempts when the server did not ask for a longer one.
  final Duration retryDelay;

  /// The longest server-requested `Retry-After` waited in-process. Longer
  /// requests end the attempt instead, so a busy server cannot hold the
  /// upload queue (or a user's manual retry) for minutes while the app may
  /// be suspended anyway.
  final Duration maxRetryAfter;

  /// Waits `wait` before attempt number `attempt`; replaced in tests.
  final Future<void> Function(int attempt, Duration wait) delay;

  static Future<void> _defaultDelay(int attempt, Duration wait) =>
      Future.delayed(wait);

  /// The wait before the next attempt: [retryDelay], or the server's
  /// [retryAfter] when that is longer. Null when [retryAfter] exceeds
  /// [maxRetryAfter]: the retry is left to a later queue drain.
  Duration? waitFor(Duration? retryAfter) {
    if (retryAfter == null) return retryDelay;
    if (retryAfter > maxRetryAfter) return null;
    return retryAfter > retryDelay ? retryAfter : retryDelay;
  }
}

/// Until when each server asked not to be sent uploads.
///
/// Kept in memory: the record whose upload the server refused stores the wait
/// too, so after a restart at most one other upload is tried early.
class ServerUploadWaits {
  final Map<String, DateTime> _until = {};

  /// Remembers the wait [error], a failed upload to [origin], asks for from
  /// [at] on, when it concerns every upload to that server.
  void note(String origin, Object error, {required DateTime at}) {
    final wait = ActivityUploadFailures.serverWait(error);
    if (wait == null || !ActivityUploadFailures.isServerWide(error)) return;
    _until[origin] = at.add(wait);
  }

  /// When the wait of the server at [origin] ends, or null when it asked for
  /// none. May be in the past.
  DateTime? until(String? origin) => _until[origin];
}

/// Classifies upload failures for retry decisions.
abstract final class ActivityUploadFailures {
  /// [AppException.details] of an upload refused at the server's cap on open
  /// uploads; such a record stays eligible for the next automatic retry.
  static const String uploadLimitDetails = 'upload_limit';

  /// The longest `Retry-After` honored, so a misconfigured proxy cannot hold
  /// uploads for days. As long as the longest backoff between retries.
  static const Duration _maxServerWait = Duration(hours: 6);

  /// How long the server asked to wait after the failure [error], or null
  /// when it did not say.
  static Duration? serverWait(Object error) {
    final wait = error is AppException ? error.retryAfter : null;
    return wait != null && wait > _maxServerWait ? _maxServerWait : wait;
  }

  /// Whether [error] concerns the server or the way to it, so any other
  /// upload would fail too: it is unreachable, too slow, upgrading, over its
  /// limits, or something else answers for it. A `500`, or an upload the
  /// server is still processing, may concern the one file.
  static bool isServerWide(Object error) {
    if (error is! AppException) return false;
    return switch (error.code) {
      AppErrorCode.networkUnavailable ||
      AppErrorCode.secureConnectionFailed ||
      AppErrorCode.requestTimeout ||
      AppErrorCode.serverUpgradeInProgress ||
      AppErrorCode.transientAuthUnavailable => true,
      AppErrorCode.unexpectedResponseFormat => error.isTransient,
      AppErrorCode.activityUploadFailed => const {
        408,
        429,
        502,
        503,
        504,
      }.contains(error.statusCode),
      _ => false,
    };
  }

  /// Whether [error] fails every upload the same way until the user acts:
  /// the stored session can no longer authorize one (sign in again), or the
  /// server is older than this app supports (update the server). After the
  /// first one the queue attempts no further upload in that drain, and the
  /// record waits for the next drain without a backoff.
  static bool blocksEveryUpload(Object error) =>
      error is AppException &&
      (error.code == AppErrorCode.sessionExpired ||
          error.code == AppErrorCode.notAuthenticated ||
          error.code == AppErrorCode.serverVersionUnsupported);

  /// Returns true if [error] represents a failure worth retrying (5xx, 408 or
  /// 429 response, a server upgrade, a timeout, an unreachable server, a failed
  /// TLS handshake or other network-level I/O error, secure storage
  /// temporarily unreadable, or any failure marked
  /// [AppException.isTransient]). Auth failures, missing file, and
  /// configuration errors are not transient.
  ///
  /// An unexpected non-[AppException] (e.g. a `TypeError`/`StateError` from a
  /// programming bug) is only retried when it is a known I/O/network failure;
  /// genuine bugs fail fast instead of burning the retry budget and masking
  /// the defect.
  static bool isTransient(Object error) {
    if (error is! AppException) {
      return isTransientIoError(error);
    }
    if (error.isTransient ||
        error.code == AppErrorCode.requestTimeout ||
        error.code == AppErrorCode.networkUnavailable ||
        error.code == AppErrorCode.secureConnectionFailed ||
        error.code == AppErrorCode.serverUpgradeInProgress ||
        error.code == AppErrorCode.transientAuthUnavailable ||
        error.code == AppErrorCode.secureStorageReadFailed) {
      return true;
    }
    if (error.code != AppErrorCode.activityUploadFailed) {
      return false;
    }
    // Only known network/I/O causes are transient. Unexpected adapter or
    // parsing failures require manual review instead of looping on resume.
    if (error.cause case final cause?) {
      return isTransientIoError(cause);
    }
    final status = error.statusCode;
    return status != null && isTransientStatus(status);
  }

  /// Whether an HTTP [status] refusal is worth retrying: 5xx, 408 (request
  /// timeout) or 429 (rate limited). Any other status is permanent.
  static bool isTransientStatus(int status) =>
      status == 408 || status == 429 || (status >= 500 && status < 600);

  /// Whether [error] is the server's cap on open uploads: retried at the next
  /// drain, not at once.
  static bool isUploadLimit(Object error) =>
      error is AppException &&
      error.code == AppErrorCode.activityUploadFailed &&
      error.details == uploadLimitDetails;

  /// Whether [error] is a known transient I/O/network failure.
  static bool isTransientIoError(Object error) {
    return error is SocketException ||
        error is http.ClientException ||
        error is TimeoutException ||
        error is HttpException;
  }
}
