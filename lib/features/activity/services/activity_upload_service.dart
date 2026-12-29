import 'dart:async';

import 'package:endurain/core/constants/api_constants.dart';
import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:endurain/core/utils/retry_backoff.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_upload_config.dart';
import 'package:endurain/features/activity/services/activity_upload_file.dart';
import 'package:endurain/features/activity/services/activity_upload_retry_policy.dart';
import 'package:endurain/features/activity/services/ingestion_job_poller.dart';
import 'package:endurain/features/activity/services/uploaded_activity_finisher.dart';
import 'package:endurain/features/activity/services/uploaded_activity_metrics_service.dart';
import 'package:endurain/features/activity/services/uploaded_activity_type_service.dart';
import 'package:endurain/features/activity/services/uploaded_file_cleanup.dart';
import 'package:http/http.dart' as http;

export 'activity_upload_config.dart'
    show ActivityUploadConfig, ActivityUploadRequest;
export 'activity_upload_retry_policy.dart'
    show ActivityUploadFailures, ActivityUploadRetryPolicy;
export 'ingestion_job_poller.dart'
    show
        IngestionJobFetcher,
        IngestionJobPoller,
        IngestionJobRead,
        IngestionPollPolicy;

/// Uploads an activity file (GPX or TCX) to the activity import endpoint.
///
/// The single injection seam for the transport. In production this is
/// `ApiClient.uploadFile` (token-refreshing, profile-scoped multipart); tests
/// pass a fake. The named parameters mirror `ApiClient.uploadFile` so the
/// method tear-off is a drop-in, preserving the idempotency key and the
/// origin/profile scoping.
typedef ActivityFileUploader = Future<http.Response> Function(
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
    RetryBackoff backoff = const RetryBackoff(),
    IngestionJobFetcher? fetchIngestionJob,
    IngestionPollPolicy? pollPolicy,
    UploadedActivityMetricsService? uploadedMetrics,
    UploadedActivityTypeService? uploadedType,
    Future<ConnectionProfile?> Function()? activeConnectionProfile,
    Future<bool> Function(String recordId)? isFileStillNeeded,
    ActivityUploadFiles? uploadFiles,
    this._ensureServerSupported,
  }) : _config = config,
       _uploadFiles = uploadFiles ?? ActivityUploadFiles(),
       _uploadFile = uploadFile,
       _retryPolicy = retryPolicy ?? const ActivityUploadRetryPolicy(),
       _backoff = backoff,
       _jobPoller = fetchIngestionJob == null
           ? null
           : IngestionJobPoller(
               fetchJob: fetchIngestionJob,
               policy: pollPolicy ?? const IngestionPollPolicy(),
             ),
       _activeConnectionProfile = activeConnectionProfile,
       _fileCleanup = UploadedFileCleanup(
         isFileStillNeeded: isFileStillNeeded,
       ) {
    _finisher = UploadedActivityFinisher(
      fileCleanup: _fileCleanup,
      metrics: uploadedMetrics,
      type: uploadedType,
    );
  }

  final ActivityUploadConfig? _config;
  final ActivityFileUploader? _uploadFile;
  final ActivityUploadRetryPolicy _retryPolicy;
  final RetryBackoff _backoff;
  final IngestionJobPoller? _jobPoller;
  final Future<ConnectionProfile?> Function()? _activeConnectionProfile;
  final UploadedFileCleanup _fileCleanup;
  final ActivityUploadFiles _uploadFiles;
  late final UploadedActivityFinisher _finisher;

  /// Throws `serverVersionUnsupported` while the server is older than this
  /// app supports, so nothing is sent that the server would refuse.
  final Future<void> Function()? _ensureServerSupported;
  final Map<String, Future<LocalActivityRecord>> _inFlightAttempts = {};
  final ServerUploadWaits _serverWaits = ServerUploadWaits();

  bool get isConfigured =>
      (_config?.isConfigured ?? false) && _uploadFile != null;

  /// Uploads one activity file and returns the id of the server activity it
  /// became, or `null` when the server names none.
  Future<String?> uploadActivityFile(ActivityUploadRequest request) async {
    final config = _config;
    final uploader = _uploadFile;
    if (config == null || !config.isConfigured || uploader == null) {
      throw const AppException(AppErrorCode.activityUploadNotConfigured);
    }

    late final http.Response response;
    try {
      response = await uploader(
        config.endpointFor(request),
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
      final job = _readAcceptedJob(response, config);
      final poller = _jobPoller;
      if (poller == null) {
        throw _acceptedWithoutJob;
      }
      return poller.awaitCompletion(
        job.endpoint,
        firstWait: job.retryAfter,
        expectedOrigin: request.expectedOrigin,
        expectedProfileId: request.expectedProfileId,
      );
    }
    if (status >= 200 && status < 300) {
      // The server accepts an upload only with a `202`, so something else
      // answered, such as a Wi-Fi login page. The file was not stored; the
      // upload works again once that is out of the way.
      throw AppException(
        AppErrorCode.unexpectedResponseFormat,
        details: 'HTTP $status',
        statusCode: status,
        isTransient: true,
      );
    }
    // (A `401` never gets here: the API client refreshes the session, or
    // throws [AppErrorCode.sessionExpired].)
    final problemType = ApiResponse.problemType(response) ?? '';
    if (problemType == ApiResponse.idempotencyKeyInFlightType) {
      // The server still serves an earlier upload with this record's key,
      // such as one sent before the app was killed. Repeating it after the
      // Retry-After returns that upload's outcome.
      throw AppException(
        AppErrorCode.activityUploadFailed,
        details: 'HTTP $status',
        statusCode: status,
        isTransient: true,
        retryAfter: ApiResponse.retryAfter(response.headers),
      );
    }
    if (status == 409) {
      // The server's cap on open uploads (10 per user). Not worth an
      // immediate retry, but the next drain uploads it once a job finishes.
      throw const AppException(
        AppErrorCode.activityUploadFailed,
        details: uploadLimitDetails,
        statusCode: 409,
      );
    }
    final retryAfter = ApiResponse.refusalRetryAfter(status, response.headers);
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
      statusCode: status,
      retryAfter: retryAfter,
    );
  }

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

  /// Reads the job a `202 Accepted` names: the path to poll (the
  /// `Content-Location` when it is a job path on this API, else built from the
  /// body's `id`) and the first `Retry-After`.
  ///
  /// A `202` only says the server took the file. Without a job to follow the
  /// app cannot tell whether it was stored, so the upload is not done and its
  /// file stays; a retry sends the same Idempotency-Key, so the server
  /// answers with the original upload's outcome.
  static const AppException _acceptedWithoutJob = AppException(
    AppErrorCode.unexpectedResponseFormat,
    details: 'accepted without a job',
    statusCode: 202,
  );

  /// Throws [AppErrorCode.unexpectedResponseFormat] for a `202` that names no
  /// job.
  static ({String endpoint, Duration? retryAfter}) _readAcceptedJob(
    http.Response response,
    ActivityUploadConfig config,
  ) {
    final retryAfter = ApiResponse.retryAfter(response.headers);
    final location = response.headers[ApiConstants.contentLocationHeader];
    if (location != null && config.isJobPath(location)) {
      return (endpoint: location, retryAfter: retryAfter);
    }
    if (ApiResponse.decodeJson(response) case {'id': final String id}
        when id.isNotEmpty) {
      return (
        endpoint: config.ingestionJobEndpoint(id),
        retryAfter: retryAfter,
      );
    }
    throw _acceptedWithoutJob;
  }

  /// Performs a complete upload workflow for [record]:
  /// pending → upsert → file read → upload → uploaded →
  /// retention cleanup → the server's metrics → the server's type.
  ///
  /// On failure the record is persisted as [LocalActivityUploadStatus.failed]
  /// and the exception is re-thrown so callers can update UI state.
  ///
  /// Transient failures (5xx responses and network-level errors) are retried
  /// up to [ActivityUploadRetryPolicy.maxAttempts] times before giving up.
  ///
  /// Returns the final [LocalActivityRecord] with an `uploaded` status on
  /// success. If the server upload succeeds but post-upload file cleanup fails,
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

  /// When automatic uploads to the server at [origin] may go on, as far as it
  /// asked to wait; see [ServerUploadWaits.until].
  DateTime? serverWaitUntil(String? origin) => _serverWaits.until(origin);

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
      return _finisher.finishPending(
        record: current,
        repository: repository,
        retentionRepository: retentionRepository,
        now: now ?? DateTime.now,
      );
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
        final file = await _uploadFiles.prepare(updated, repository);
        try {
          serverActivityId = await uploadActivityFile(
            ActivityUploadRequest(
              filePath: file.path,
              idempotencyKey: updated.effectiveIdempotencyKey,
              expectedOrigin: updated.connectionOrigin,
              expectedProfileId: updated.connectionProfileId,
              originApp: updated.originApp,
              originName: updated.originName,
            ),
          );
        } finally {
          await file.release();
        }
        // TCX names only running and biking, so the server types any other
        // activity sent as TCX wrongly and its type is set after the upload.
        final needsServerType =
            file.format == ActivityFileFormat.tcx &&
            updated.activityType.needsServerTypeAfterTcxUpload;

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
          pendingServerTypeActivityId: needsServerType
              ? serverActivityId
              : null,
        );
        if (!await repository.updateIfPresent(updated)) {
          throw const AppException(AppErrorCode.activityLocalActivityNotFound);
        }

        final cleanup = await _fileCleanup.run(
          record: updated,
          repository: repository,
          retentionRepository: retentionRepository,
        );
        if (cleanup.isPending) {
          updated = updated.copyWith(
            updatedAt: clock().toUtc(),
            lastUploadErrorCode: cleanup.error?.code,
            fileCleanupPending: true,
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
          // A Retry-After too long to wait here ends the attempt; a drain
          // retries the record after it.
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
        _serverWaits.note(connectionOrigin, error, at: failedAt);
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
              ? failedAt.add(_waitAfter(error, failureCount))
              : null,
        );
        await repository.updateIfPresent(failedRecord);
        rethrow;
      }
    }

    return _finisher.finishUpload(
      record: updated,
      serverActivityId: serverActivityId,
      repository: repository,
      now: clock,
    );
  }

  /// The longer of the backoff and the wait the server asked for.
  Duration _waitAfter(Object error, int failureCount) {
    final backoff = _backoff.delayAfter(failureCount);
    final asked = ActivityUploadFailures.serverWait(error) ?? Duration.zero;
    return asked > backoff ? asked : backoff;
  }

  /// Maps any exception to a typed [AppErrorCode] safe for persistence.
  static AppErrorCode _safeUploadErrorCode(Object error) {
    return error is AppException
        ? error.code
        : AppErrorCode.activityUploadFailed;
  }
}
