import 'dart:async';
import 'dart:convert';

import 'package:endurain/core/constants/api_constants.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_upload_config.dart';
import 'package:endurain/features/activity/services/activity_upload_retry_policy.dart';
import 'package:endurain/features/activity/services/ingestion_job_poller.dart';
import 'package:endurain/features/activity/services/uploaded_activity_metrics_service.dart';
import 'package:http/http.dart' as http;

export 'activity_upload_config.dart'
    show ActivityUploadConfig, ActivityUploadRequest;
export 'activity_upload_retry_policy.dart'
    show
        ActivityUploadBackoff,
        ActivityUploadFailures,
        ActivityUploadRetryPolicy;
export 'ingestion_job_poller.dart'
    show
        IngestionJobFetcher,
        IngestionJobPoller,
        IngestionJobRead,
        IngestionPollPolicy;

/// Uploads a GPX file to the activity import endpoint.
///
/// The single injection seam for the transport. In production this is
/// `ApiClient.uploadFile` (token-refreshing, profile-scoped multipart); tests
/// pass a fake. The named parameters mirror `ApiClient.uploadFile` so the
/// method tear-off is a drop-in, preserving the idempotency key and the
/// origin/profile scoping.
typedef ActivityFileUploader = Future<http.StreamedResponse> Function(
  String endpoint,
  String filePath,
  String fieldName, {
  String? idempotencyKey,
  String? expectedOrigin,
  String? expectedProfileId,
});

class ActivityUploadService {
  ActivityUploadService({
    ActivityUploadConfig? config,
    ActivityFileUploader? uploadFile,
    ActivityUploadRetryPolicy? retryPolicy,
    ActivityUploadBackoff backoff = const ActivityUploadBackoff(),
    IngestionJobFetcher? fetchIngestionJob,
    IngestionPollPolicy? pollPolicy,
    UploadedActivityMetricsService? uploadedMetrics,
    Future<ConnectionProfile?> Function()? activeConnectionProfile,
    this._ensureServerSupported,
  }) : _config = config,
       _uploadFile = uploadFile,
       _retryPolicy = retryPolicy ?? const ActivityUploadRetryPolicy(),
       _backoff = backoff,
       _jobPoller = fetchIngestionJob == null
           ? null
           : IngestionJobPoller(
               fetchJob: fetchIngestionJob,
               policy: pollPolicy ?? const IngestionPollPolicy(),
             ),
       _uploadedMetrics = uploadedMetrics,
       _activeConnectionProfile = activeConnectionProfile;

  final ActivityUploadConfig? _config;
  final ActivityFileUploader? _uploadFile;
  final ActivityUploadRetryPolicy _retryPolicy;
  final ActivityUploadBackoff _backoff;
  final IngestionJobPoller? _jobPoller;
  final UploadedActivityMetricsService? _uploadedMetrics;
  final Future<ConnectionProfile?> Function()? _activeConnectionProfile;

  /// Throws `serverVersionUnsupported` while the server is older than this
  /// app supports, so nothing is sent that the server would refuse.
  final Future<void> Function()? _ensureServerSupported;
  final Map<String, Future<LocalActivityRecord>> _inFlightAttempts = {};

  bool get isConfigured =>
      (_config?.isConfigured ?? false) && _uploadFile != null;

  /// Uploads one GPX and returns the id of the server activity it became, or
  /// `null` when the server names none.
  Future<String?> uploadGpx(ActivityUploadRequest request) async {
    final config = _config;
    final uploader = _uploadFile;
    if (config == null || !config.isConfigured || uploader == null) {
      throw const AppException(AppErrorCode.activityUploadNotConfigured);
    }

    late final http.StreamedResponse response;
    try {
      response = await uploader(
        config.endpoint,
        request.filePath,
        config.fieldName,
        idempotencyKey: request.idempotencyKey,
        expectedOrigin: request.expectedOrigin,
        expectedProfileId: request.expectedProfileId,
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw AppException(AppErrorCode.activityUploadFailed, cause: error);
    }

    final status = response.statusCode;
    if (status == 202) {
      final job = await _readAcceptedJob(response, config);
      final poller = _jobPoller;
      if (job == null || poller == null) return null;
      return poller.awaitCompletion(
        job.endpoint,
        firstWait: job.retryAfter,
        expectedOrigin: request.expectedOrigin,
        expectedProfileId: request.expectedProfileId,
      );
    }
    final succeeded = status >= 200 && status < 300;
    if (succeeded || status == 401) {
      // Neither outcome reads the body; drain it so the connection is freed.
      await response.stream.drain<void>();
      if (succeeded) return null;
      throw const AppException(AppErrorCode.sessionExpired);
    }
    final problemType = await _readProblemType(response);
    if (status == 409) {
      // The server's cap on open uploads (10 per user). Not worth an
      // immediate retry, but the next drain uploads it once a job finishes.
      throw const AppException(
        AppErrorCode.activityUploadFailed,
        details: uploadLimitDetails,
      );
    }
    final retryAfter = _retryAfterStatuses.contains(status)
        ? parseRetryAfter(response.headers[ApiConstants.retryAfterHeader])
        : null;
    if (problemType == ApiResponse.upgradeInProgressType) {
      throw AppException(
        AppErrorCode.serverUpgradeInProgress,
        retryAfter: retryAfter,
      );
    }

    throw AppException(
      AppErrorCode.activityUploadFailed,
      details: switch (status) {
        403 when problemType.contains('mfa-enrolment-required') =>
          mfaEnrolmentRequiredDetails,
        413 => fileTooLargeDetails,
        415 => unsupportedFileTypeDetails,
        _ => 'HTTP $status',
      },
      retryAfter: retryAfter,
    );
  }

  /// Refused-upload statuses whose `Retry-After` paces the next attempt.
  static const Set<int> _retryAfterStatuses = {408, 429, 503};

  /// [AppException.details] of an upload the server refused because an
  /// administrator requires two-step verification the account has not set up.
  static const String mfaEnrolmentRequiredDetails = 'mfa_enrolment_required';

  /// [AppException.details] of a file over the server's size limit (`413`).
  static const String fileTooLargeDetails = 'file_too_large';

  /// [AppException.details] of a file type the server does not accept (`415`).
  static const String unsupportedFileTypeDetails = 'unsupported_file_type';

  /// [AppException.details] of an upload refused at the server's cap on open
  /// uploads; such a record stays eligible for the next automatic retry.
  static const String uploadLimitDetails =
      ActivityUploadFailures.uploadLimitDetails;

  /// Reads the RFC 9457 problem `type` of a refused upload; empty when the
  /// body is missing or not a problem document.
  static Future<String> _readProblemType(http.StreamedResponse response) async {
    return ApiResponse.problemType(await http.Response.fromStream(response)) ??
        '';
  }

  /// Reads the job a `202 Accepted` names: the path to poll (the
  /// `Content-Location` when it is a job path on this API, else built from the
  /// body's `id`) and the first `Retry-After`.
  ///
  /// Returns `null` for a `202` that names no job, which callers treat as
  /// already complete.
  static Future<({String endpoint, Duration? retryAfter})?> _readAcceptedJob(
    http.StreamedResponse response,
    ActivityUploadConfig config,
  ) async {
    final retryAfter = parseRetryAfter(
      response.headers[ApiConstants.retryAfterHeader],
    );
    final location = response.headers[ApiConstants.contentLocationHeader];
    if (location != null && config.isJobPath(location)) {
      await response.stream.drain<void>();
      return (endpoint: location, retryAfter: retryAfter);
    }
    try {
      final body = json.decode(await response.stream.bytesToString());
      final id = body is Map ? body['id'] : null;
      if (id is String && id.isNotEmpty) {
        return (
          endpoint: config.ingestionJobEndpoint(id),
          retryAfter: retryAfter,
        );
      }
    } catch (_) {
      // No readable job: treated as finished, like an inline import.
    }
    return null;
  }

  /// Parses a `Retry-After` given in seconds (the form Endurain sends).
  static Duration? parseRetryAfter(String? value) {
    final seconds = int.tryParse(value?.trim() ?? '');
    return seconds == null || seconds < 0 ? null : Duration(seconds: seconds);
  }

  /// Performs a complete upload workflow for [record]:
  /// pending → upsert → GPX read → upload → uploaded → retention cleanup →
  /// the server's metrics.
  ///
  /// On failure the record is persisted as [LocalActivityUploadStatus.failed]
  /// and the exception is re-thrown so callers can update UI state.
  ///
  /// Transient failures (5xx responses and network-level errors) are retried
  /// up to [ActivityUploadRetryPolicy.maxAttempts] times before giving up.
  ///
  /// Returns the final [LocalActivityRecord] with an `uploaded` status on
  /// success. If the server upload succeeds but post-upload GPX cleanup fails,
  /// the record remains `uploaded` and carries
  /// [AppErrorCode.activityGpxCleanupFailed] in [LocalActivityRecord.lastUploadErrorCode].
  Future<LocalActivityRecord> performUploadAttempt({
    required LocalActivityRecord record,
    required LocalActivityRepository repository,
    ActivityRetentionSettingsRepository? retentionRepository,
    DateTime Function()? now,
  }) {
    final existing = _inFlightAttempts[record.id];
    if (existing != null) {
      return existing;
    }
    final attempt =
        _performUploadAttempt(
          record: record,
          repository: repository,
          retentionRepository: retentionRepository,
          now: now,
        ).whenComplete(() {
          unawaited(_inFlightAttempts.remove(record.id));
        });
    _inFlightAttempts[record.id] = attempt;
    return attempt;
  }

  static bool _lacksConnection(LocalActivityRecord record) =>
      record.connectionOrigin == null && record.connectionProfileId == null;

  /// Activities recorded while signed out carry no origin/profile. When the
  /// user has since signed in, claim just this record for the active
  /// connection so a manual upload or retry works without a restart. Other
  /// guest records stay unassigned until their own upload or the queue drain.
  Future<LocalActivityRecord> _claimForActiveProfile(
    LocalActivityRecord record,
    LocalActivityRepository repository,
    DateTime Function() clock,
  ) async {
    final profileProvider = _activeConnectionProfile;
    if (profileProvider == null) {
      return record;
    }
    final profile = await profileProvider();
    if (profile == null) {
      return record;
    }
    await repository.bindRecordToProfile(
      id: record.id,
      origin: profile.origin,
      profileId: profile.id,
      updatedAt: clock().toUtc(),
    );
    return await repository.get(record.id) ?? record;
  }

  Future<LocalActivityRecord> _performUploadAttempt({
    required LocalActivityRecord record,
    required LocalActivityRepository repository,
    ActivityRetentionSettingsRepository? retentionRepository,
    DateTime Function()? now,
  }) async {
    final persisted = await repository.get(record.id);
    if (persisted == null) {
      throw const AppException(AppErrorCode.activityLocalActivityNotFound);
    }
    var current = persisted;
    if (current.uploadStatus != LocalActivityUploadStatus.uploaded &&
        _lacksConnection(current)) {
      current = await _claimForActiveProfile(
        current,
        repository,
        now ?? DateTime.now,
      );
    }
    if (current.uploadStatus == LocalActivityUploadStatus.uploaded) {
      if (current.gpxCleanupPending) {
        return _retryUploadedGpxCleanup(
          record: current,
          repository: repository,
          retentionRepository: retentionRepository,
          now: now ?? DateTime.now,
        );
      }
      return current;
    }
    final connectionOrigin = current.connectionOrigin;
    if (connectionOrigin == null || connectionOrigin.isEmpty) {
      throw const AppException(AppErrorCode.notAuthenticated);
    }
    final connectionProfileId = current.connectionProfileId;
    if (connectionProfileId == null || connectionProfileId.isEmpty) {
      throw const AppException(AppErrorCode.notAuthenticated);
    }
    final clock = now ?? DateTime.now;
    final attemptedAt = clock().toUtc();

    LocalActivityRecord updated = current.copyWith(
      uploadStatus: LocalActivityUploadStatus.pending,
      updatedAt: attemptedAt,
      lastUploadAttemptAt: attemptedAt,
      lastUploadErrorCode: null,
      autoRetryEligible: true,
      // The attempt is under way, so the previous backoff no longer applies.
      nextUploadAttemptAt: null,
    );
    if (!await repository.updateIfPresent(updated)) {
      throw const AppException(AppErrorCode.activityLocalActivityNotFound);
    }

    final maxAttempts = _retryPolicy.maxAttempts.clamp(1, 1 << 20);
    Duration? nextWait;
    String? serverActivityId;

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (attempt > 0) {
        await _retryPolicy.delay(attempt, nextWait!);
      }
      try {
        if (!isConfigured) {
          throw const AppException(AppErrorCode.activityUploadNotConfigured);
        }
        await _ensureServerSupported?.call();
        final filePath = await repository.readGpxFilePath(updated);
        serverActivityId = await uploadGpx(
          ActivityUploadRequest(
            filePath: filePath,
            idempotencyKey: updated.effectiveIdempotencyKey,
            expectedOrigin: updated.connectionOrigin,
            expectedProfileId: updated.connectionProfileId,
          ),
        );

        final uploadedAt = clock().toUtc();
        updated = updated.copyWith(
          uploadStatus: LocalActivityUploadStatus.uploaded,
          updatedAt: uploadedAt,
          uploadedAt: uploadedAt,
          lastUploadAttemptAt: attemptedAt,
          lastUploadErrorCode: null,
          autoRetryEligible: false,
          uploadAttemptCount: 0,
          nextUploadAttemptAt: null,
        );
        if (!await repository.updateIfPresent(updated)) {
          throw const AppException(AppErrorCode.activityLocalActivityNotFound);
        }

        final cleanupError = await _cleanupUploadedGpx(
          record: updated,
          repository: repository,
          retentionRepository: retentionRepository,
        );
        if (cleanupError != null) {
          updated = updated.copyWith(
            updatedAt: clock().toUtc(),
            lastUploadErrorCode: cleanupError.code,
            gpxCleanupPending: true,
          );
          await repository.updateIfPresent(updated);
        }

        break;
      } catch (error) {
        if (attempt < maxAttempts - 1 &&
            ActivityUploadFailures.isTransient(error)) {
          nextWait = _retryPolicy.waitFor(
            error is AppException ? error.retryAfter : null,
          );
          // A Retry-After too long to wait here ends the attempt; the
          // transient failure keeps the record eligible for the next drain.
          if (nextWait != null) continue;
        }
        final failedAt = clock().toUtc();
        // Only failures that fix themselves with time back off. A lost
        // session or an older server is resolved by signing in or updating
        // the server, which the next drain handles at once, and permanent
        // failures are not retried.
        final backsOff =
            ActivityUploadFailures.isTransient(error) ||
            ActivityUploadFailures.isUploadLimit(error);
        final failureCount = updated.uploadAttemptCount + (backsOff ? 1 : 0);
        final failedRecord = updated.copyWith(
          uploadStatus: LocalActivityUploadStatus.failed,
          updatedAt: failedAt,
          lastUploadAttemptAt: attemptedAt,
          lastUploadErrorCode: _safeUploadErrorCode(error),
          // Signing in again or updating the server resolves it, not the
          // user retrying this record, so it stays eligible for the drain
          // that follows.
          autoRetryEligible:
              backsOff || ActivityUploadFailures.blocksEveryUpload(error),
          uploadAttemptCount: failureCount,
          nextUploadAttemptAt: backsOff
              ? failedAt.add(_backoff.delayAfter(failureCount))
              : null,
        );
        await repository.updateIfPresent(failedRecord);
        rethrow;
      }
    }

    final uploadedMetrics = _uploadedMetrics;
    if (serverActivityId == null || uploadedMetrics == null) return updated;
    return uploadedMetrics.refresh(
      record: updated,
      serverActivityId: serverActivityId,
      repository: repository,
      now: clock,
    );
  }

  /// Maps any exception to a typed [AppErrorCode] safe for persistence.
  static AppErrorCode _safeUploadErrorCode(Object error) {
    return error is AppException
        ? error.code
        : AppErrorCode.activityUploadFailed;
  }

  static Future<bool> _shouldRetainUploadedGpx(
    ActivityRetentionSettingsRepository? repo,
  ) async {
    return await repo?.isRetainUploadedGpxEnabled() ?? true;
  }

  static Future<AppException?> _cleanupUploadedGpx({
    required LocalActivityRecord record,
    required LocalActivityRepository repository,
    ActivityRetentionSettingsRepository? retentionRepository,
  }) async {
    try {
      if (await _shouldRetainUploadedGpx(retentionRepository)) {
        return null;
      }
      await repository.deleteGpx(record);
      return null;
    } on AppException catch (error) {
      return AppException(AppErrorCode.activityGpxCleanupFailed, cause: error);
    } catch (error) {
      return AppException(AppErrorCode.activityGpxCleanupFailed, cause: error);
    }
  }

  Future<LocalActivityRecord> _retryUploadedGpxCleanup({
    required LocalActivityRecord record,
    required LocalActivityRepository repository,
    required ActivityRetentionSettingsRepository? retentionRepository,
    required DateTime Function() now,
  }) async {
    final cleanupError = await _cleanupUploadedGpx(
      record: record,
      repository: repository,
      retentionRepository: retentionRepository,
    );
    final updated = record.copyWith(
      updatedAt: now().toUtc(),
      gpxCleanupPending: cleanupError != null,
      lastUploadErrorCode: cleanupError?.code,
    );
    await repository.updateIfPresent(updated);
    return updated;
  }
}
