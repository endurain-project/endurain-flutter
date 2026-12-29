import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/utils/single_flight.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';

/// App-lifetime durable queue that re-attempts activity uploads that did not
/// reach the server during recording.
///
/// A finished activity is always persisted locally first (file + metadata) with
/// an `pending`/`failed` upload status. This queue scans for those records and
/// drains them, so an activity recorded with no connectivity is uploaded later
/// without the user having to open the history screen and tap retry.
///
/// Triggers:
/// - app-resume (wired in `app.dart`),
/// - a `connectivitySignal` that emits `true` when connectivity is restored
///   (wired in `activity_module.dart`). It is an injected `Stream` so the
///   queue stays free of platform plugins and tests can drive it,
/// - a single retry timer: after each drain, the queue arms a [Timer] for the
///   earliest future `next_attempt_at` among records waiting out a backoff,
///   so a long foreground session retries them without a resume or
///   connectivity event.
///
/// [drain] is single-flight: concurrent calls share the same in-progress run,
/// so app-resume and a connectivity event cannot start two overlapping drains.
class ActivityUploadQueue {
  ActivityUploadQueue({
    required this._repository,
    required ActivityUploadService uploadService,
    this._retentionSettingsRepository,
    Future<bool> Function()? isUploadAuthorized,
    Future<ConnectionProfile?> Function()? activeConnectionProfile,
    Future<void> Function(ConnectionProfile profile)? reconcileProfile,
    DiagnosticsRecorder? diagnostics,
    DateTime Function()? now,
    Stream<bool>? connectivitySignal,
  }) : _uploadService = uploadService,
       _isUploadAuthorized = isUploadAuthorized ?? _alwaysAuthorized,
       _activeConnectionProfile = activeConnectionProfile,
       _reconcileProfile = reconcileProfile,
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder(),
       _now = now ?? DateTime.now {
    if (connectivitySignal != null) {
      _connectivitySubscription = connectivitySignal.listen((isOnline) {
        if (isOnline) {
          unawaited(drain());
        }
      });
    }
  }

  static Future<bool> _alwaysAuthorized() async => true;

  /// Whether the drain must act on [record]. The repository query already
  /// selects these records ([LocalActivityRepository.listUploadQueueCandidates]);
  /// this re-check keeps the rule in one readable place. The pass carries two
  /// distinct responsibilities, both resolved by
  /// [ActivityUploadService.performUploadAttempt] (which uploads a not-yet-
  /// uploaded record and, for an already-uploaded one, only finishes what is
  /// pending):
  /// - **upload**: a fresh `pending` record, or a `failed` one whose failure
  ///   was transient and so stays auto-retryable (`autoRetryEligible`); or
  /// - **finish**: an already-`uploaded` record whose post-upload file cleanup
  ///   was deferred (`fileCleanupPending`) or whose server type is still to be
  ///   set (`pendingServerTypeActivityId`) and must be retried, with no
  ///   upload.
  bool _requiresDrainPass(LocalActivityRecord record) {
    if (_isBackingOff(record)) {
      return false;
    }
    return switch (record.uploadStatus) {
      LocalActivityUploadStatus.pending => true,
      LocalActivityUploadStatus.failed =>
        record.autoRetryEligible || record.fileCleanupPending,
      LocalActivityUploadStatus.uploaded =>
        record.fileCleanupPending || record.pendingServerTypeActivityId != null,
    };
  }

  /// Whether the upload of [record] still has to wait. Only uploads wait:
  /// finishing an uploaded record is not paced by an upload backoff.
  /// A manual retry calls the upload service directly and so ignores it.
  bool _isBackingOff(LocalActivityRecord record) {
    final next = _nextAttemptAt(record);
    return record.uploadStatus != LocalActivityUploadStatus.uploaded &&
        next != null &&
        next.isAfter(_now());
  }

  /// The later of the end of [record]'s persisted backoff after a transient
  /// failure and of the wait its server asked for; null without either.
  DateTime? _nextAttemptAt(LocalActivityRecord record) {
    final own = record.nextUploadAttemptAt;
    final server = _uploadService.serverWaitUntil(record.connectionOrigin);
    if (own == null || server == null) return own ?? server;
    return server.isAfter(own) ? server : own;
  }

  final LocalActivityRepository _repository;
  final ActivityUploadService _uploadService;
  final ActivityRetentionSettingsRepository? _retentionSettingsRepository;
  final Future<bool> Function() _isUploadAuthorized;
  final Future<ConnectionProfile?> Function()? _activeConnectionProfile;

  /// Moves records the active profile owns under an earlier profile id onto
  /// it before the drain selects them (see `LegacyProfileAdoptionService`).
  final Future<void> Function(ConnectionProfile profile)? _reconcileProfile;
  final DiagnosticsRecorder _diagnostics;
  final DateTime Function() _now;

  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _retryTimer;
  bool _disposed = false;
  final StreamController<void> _drainCompletedController =
      StreamController<void>.broadcast();
  late final SingleFlight<void> _drainFlight = SingleFlight<void>(
    pass: _drainGuarded,
    onSettled: () {
      if (!_drainCompletedController.isClosed) {
        _drainCompletedController.add(null);
      }
    },
  );

  Stream<void> get onDrainCompleted => _drainCompletedController.stream;

  /// Re-attempts every locally-stored activity whose upload has not yet
  /// succeeded. Best-effort: a failure that may concern only that record does
  /// not stop the others, and each record keeps its persisted `failed` status
  /// for the UI. A failure every other upload would share ends the uploads of
  /// this drain.
  ///
  /// Single-flight: a concurrent call returns the in-progress future.
  Future<void> drain() => _drainFlight.run();

  Future<void> _drainGuarded() async {
    // Re-armed below only when a record is still waiting out a backoff.
    _retryTimer?.cancel();
    _retryTimer = null;
    try {
      await _drain();
    } catch (error) {
      // Per-record failures are handled inside the drain; this catches what
      // is left (storage, profile lookup), so a failed drain is observable
      // and never an unhandled error from a fire-and-forget trigger.
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.activityUploadQueueDrainFailed,
        details: diagnosticErrorDetails(error),
      );
    }
  }

  Future<void> _drain() async {
    if (!_uploadService.isConfigured) {
      return;
    }
    // Skip while unauthenticated (e.g. offline guest mode): activities stay
    // locally persisted as pending and drain once the user signs in.
    if (!await _isUploadAuthorized()) {
      return;
    }

    final profileProvider = _activeConnectionProfile;
    final activeProfile = profileProvider == null
        ? null
        : await profileProvider();

    // Claim any activities recorded before a server was connected (guest mode
    // leaves them with no origin/profile) for the now-active connection, so a
    // backlog captured offline finally uploads after sign-in.
    if (activeProfile != null) {
      await _repository.bindUnassignedToProfile(
        origin: activeProfile.origin,
        profileId: activeProfile.id,
        updatedAt: _now().toUtc(),
      );
      await _reconcileProfile?.call(activeProfile);
    }

    final records = await _repository.listUploadQueueCandidates();
    final retryableRecords = records.where(_requiresDrainPass);
    final pending = profileProvider == null
        ? retryableRecords.toList()
        : _recordsForActiveProfile(retryableRecords.toList(), activeProfile);
    if (pending.isEmpty) {
      _scheduleRetry(records, profileProvider, activeProfile);
      return;
    }

    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.activityUploadQueueDrainStarted,
      details: {'count': pending.length},
    );

    var uploaded = 0;
    var failed = 0;
    var uploadsBlocked = false;
    for (final record in pending) {
      // Once every upload fails the same way, only finish the deferred file
      // cleanups of uploaded records, which need no server.
      if (uploadsBlocked &&
          !(record.uploadStatus == LocalActivityUploadStatus.uploaded &&
              record.fileCleanupPending)) {
        continue;
      }
      try {
        await _uploadService.performUploadAttempt(
          record: record,
          repository: _repository,
          retentionRepository: _retentionSettingsRepository,
          now: _now,
        );
        uploaded++;
      } catch (error) {
        // Best effort: the record is persisted as failed with its typed error
        // code; keep draining the rest. A per-record breadcrumb makes a
        // specific failing activity observable, not just the aggregate count.
        failed++;
        _diagnostics.recordBreadcrumbSync(
          DiagnosticsEvents.activityUploadQueueRecordFailed,
          details: {'id': record.id, ...diagnosticErrorDetails(error)},
        );
        // A lost session, an older server or one that is down fails every
        // remaining upload the same way; those records stay retryable and
        // drain after the next sign-in, the server update or the retry of
        // this record.
        if (ActivityUploadFailures.blocksEveryUpload(error) ||
            ActivityUploadFailures.isServerWide(error)) {
          uploadsBlocked = true;
        }
      }
    }

    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.activityUploadQueueDrainFinished,
      details: {'uploaded': uploaded, 'failed': failed},
    );

    // Failed attempts just persisted a new backoff; re-read to arm the timer.
    _scheduleRetry(
      await _repository.listUploadQueueCandidates(),
      profileProvider,
      activeProfile,
    );
  }

  /// Arms the single retry timer for the earliest future [_nextAttemptAt]
  /// among the active profile's [records] whose upload has to wait.
  /// Only reached after the configuration, authorization and profile gates of
  /// [_drain] passed, so a signed-out app never schedules a retry.
  void _scheduleRetry(
    List<LocalActivityRecord> records,
    Future<ConnectionProfile?> Function()? profileProvider,
    ConnectionProfile? activeProfile,
  ) {
    if (_disposed) {
      return;
    }
    final scoped = profileProvider == null
        ? records
        : _recordsForActiveProfile(records, activeProfile);
    final now = _now();
    DateTime? earliest;
    for (final record in scoped) {
      final next = _nextAttemptAt(record);
      final waiting =
          record.uploadStatus != LocalActivityUploadStatus.uploaded &&
          next != null &&
          next.isAfter(now) &&
          (record.uploadStatus == LocalActivityUploadStatus.pending ||
              record.autoRetryEligible);
      if (waiting && (earliest == null || next.isBefore(earliest))) {
        earliest = next;
      }
    }
    _retryTimer?.cancel();
    _retryTimer = null;
    if (earliest == null) {
      return;
    }
    _retryTimer = Timer(earliest.difference(now), () {
      _retryTimer = null;
      unawaited(drain());
    });
  }

  List<LocalActivityRecord> _recordsForActiveProfile(
    List<LocalActivityRecord> records,
    ConnectionProfile? profile,
  ) {
    if (profile == null) return const [];
    return records
        .where(
          (record) =>
              record.connectionOrigin == profile.origin &&
              record.connectionProfileId == profile.id,
        )
        .toList();
  }

  void dispose() {
    _disposed = true;
    _retryTimer?.cancel();
    _retryTimer = null;
    unawaited(_connectivitySubscription?.cancel());
    _connectivitySubscription = null;
    unawaited(_drainCompletedController.close());
  }
}
