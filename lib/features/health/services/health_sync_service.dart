import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/utils/serial_task_queue.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_upload_queue.dart';
import 'package:endurain/features/health/models/health_authorization_status.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/models/health_history_limit.dart';
import 'package:endurain/features/health/models/health_import_range.dart';
import 'package:endurain/features/health/models/health_imported_workout.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/models/health_workout_page.dart';
import 'package:endurain/features/health/models/health_workout_summary.dart';
import 'package:endurain/features/health/repositories/health_import_repository.dart';
import 'package:endurain/features/health/repositories/health_sync_settings_repository.dart';
import 'package:endurain/features/health/services/health_access_adapter.dart';
import 'package:endurain/features/health/services/health_discovery_cursor.dart';
import 'package:endurain/features/health/services/health_platform_adapter.dart';
import 'package:endurain/features/health/services/health_workout_file_builder.dart';
import 'package:endurain/features/health/services/health_workout_importer.dart';
import 'package:endurain/features/health/services/health_workout_page_reader.dart';

const int _defaultImportedPageSize = 20;

/// Orchestrates the health import pipeline.
///
/// A health workout becomes a GPX file (TCX without a route) and enters the
/// existing [LocalActivityRepository] → [ActivityUploadQueue] pipeline like a
/// GPS recording, with its durable storage, retry and idempotency.
class HealthSyncService {
  HealthSyncService({
    required this._adapter,
    required this._access,
    required HealthImportRepository importRepository,
    required this._localActivities,
    required this._uploadQueue,
    required this._fileBuilder,
    required this._syncSettings,
    required this._diagnostics,
    required this._healthSyncEnabled,
    required Future<ConnectionProfile?> Function() activeConnectionProfile,
    Future<bool> Function(String sourceId)? isRecordedElsewhere,
    DateTime Function()? now,
  }) : _importRepo = importRepository,
       _activeConnectionProfile = activeConnectionProfile,
       _isRecordedElsewhere = isRecordedElsewhere ?? _neverRecordedElsewhere,
       _now = now ?? DateTime.now;

  final HealthPlatformAdapter _adapter;
  final HealthAccessAdapter _access;
  final HealthImportRepository _importRepo;
  final LocalActivityRepository _localActivities;
  final ActivityUploadQueue _uploadQueue;
  final HealthWorkoutFileBuilder _fileBuilder;
  final HealthSyncSettingsRepository _syncSettings;
  final DiagnosticsRecorder _diagnostics;
  final bool _healthSyncEnabled;
  final Future<ConnectionProfile?> Function() _activeConnectionProfile;

  /// Whether another Endurain path already stored the health workout with
  /// this source id (a session handed over by the companion watch, which also
  /// saves its workout to the health platform). Such workouts are neither
  /// offered nor imported, so the same session is not uploaded twice.
  final Future<bool> Function(String sourceId) _isRecordedElsewhere;
  final DateTime Function() _now;

  static Future<bool> _neverRecordedElsewhere(String _) async => false;

  late final HealthWorkoutImporter _importer = HealthWorkoutImporter(
    importRepository: _importRepo,
    localActivities: _localActivities,
    fileBuilder: _fileBuilder,
    isRecordedElsewhere: _isRecordedElsewhere,
    now: _now,
  );

  late final HealthWorkoutPageReader _pageReader = HealthWorkoutPageReader(
    adapter: _adapter,
    diagnostics: _diagnostics,
    now: _now,
  );

  final HealthDiscoveryCursor _cursor = HealthDiscoveryCursor();
  final SerialTaskQueue _queue = SerialTaskQueue();

  /// Number of listed workouts whose route Health Connect withholds.
  int get routeConsentDeniedCount => _cursor.routeConsentDeniedCount;

  /// Whether the platform kept older workouts from the importable list.
  HealthHistoryLimit get historyLimit => _cursor.historyLimit;

  // ── Status ──────────────────────────────────────────────────────────────

  /// Returns the current SDK availability, or [HealthSdkStatus.unsupported]
  /// when the feature is disabled via the compile-time flag.
  Future<HealthSdkStatus> status() async {
    if (!_healthSyncEnabled) return HealthSdkStatus.unsupported;
    return _adapter.getSdkStatus();
  }

  // ── Authorization ───────────────────────────────────────────────────────

  /// Returns whether the import is on for the signed-in account, without
  /// asking the user anything.
  ///
  /// The import is on once the user started it ([startImporting]), whatever
  /// else asked for the platform access. Health Connect then reports a
  /// refused read of workouts as [HealthAuthorizationStatus.denied];
  /// HealthKit never tells, so the import is [HealthAuthorizationStatus.granted].
  Future<HealthAuthorizationStatus> currentAuthorizationStatus() async {
    if (!_healthSyncEnabled) return HealthAuthorizationStatus.denied;
    final profile = await _activeConnectionProfile();
    if (profile == null || !await _syncSettings.isConnected(profile.id)) {
      return HealthAuthorizationStatus.notDetermined;
    }
    final grants = await _access.grants();
    await _ensureProfileUnchanged(profile);
    return grants.read.mayBeAllowed(HealthDataKind.workouts)
        ? HealthAuthorizationStatus.granted
        : HealthAuthorizationStatus.denied;
  }

  /// Starts the import for the signed-in account. The platform access is
  /// asked for separately, through the app's one request.
  Future<void> startImporting() {
    return _serialize(() async {
      final profile = await _requireActiveProfile();
      await _syncSettings.setConnected(profile.id, true);
    });
  }

  /// Stops the import for the signed-in account: turns automatic import off
  /// and forgets which workouts were imported. The platform access stays,
  /// since saving recordings uses it too.
  Future<void> disconnect() {
    return _serialize(() async {
      final profile = await _requireActiveProfile();
      await _syncSettings.clearForProfile(profile.id);
      await _importRepo.clearForProfile(profile.id);
      _cursor.reset();
    });
  }

  /// Clears the route-scoped discovery cursor and candidate cache.
  ///
  /// The owning `HealthSyncController` calls this on dispose so the importable
  /// list's view state does not linger on this app-lifetime service after the
  /// user leaves the health-sync route. Serialized against in-flight discovery
  /// so any concurrent page read completes first.
  Future<void> clearDiscoveryCache() {
    return _serialize(() async => _cursor.reset());
  }

  Future<DateTime?> lastSyncAt() async {
    final profile = await _requireActiveProfile();
    return _importRepo.lastSyncAt(profile.id);
  }

  // ── Preview ─────────────────────────────────────────────────────────────

  Future<HealthWorkoutPage> loadAvailable({
    HealthImportRange range = HealthImportRange.defaultRange,
  }) => _loadList(range);

  Future<HealthWorkoutPage> loadMoreAvailable() => _loadList(null);

  /// Lists the first page of [range], or adds the next page of the listed
  /// range when it is `null`.
  Future<HealthWorkoutPage> _loadList(HealthImportRange? range) {
    if (!_healthSyncEnabled) {
      return Future.value(const HealthWorkoutPage(items: [], hasMore: false));
    }
    return _serialize(() async {
      final profile = await _requireActiveProfile();
      if (range != null || _cursor.profileId != profile.id) {
        _beginDiscovery(
          _cursor,
          profile,
          range ?? _cursor.range ?? HealthImportRange.defaultRange,
        );
      }
      await _readNextPage(profile, _cursor);
      return HealthWorkoutPage(
        items: List.unmodifiable(_cursor.candidates),
        hasMore: _cursor.hasMore,
      );
    });
  }

  void _beginDiscovery(
    HealthDiscoveryCursor cursor,
    ConnectionProfile profile,
    HealthImportRange range,
  ) {
    cursor.begin(
      profileId: profile.id,
      range: range,
      bounds: range.resolve(_now()),
    );
  }

  Future<List<HealthWorkout>> _readNextPage(
    ConnectionProfile profile,
    HealthDiscoveryCursor cursor,
  ) => _pageReader.readNextPage(
    cursor,
    isAlreadyHandled: (id) => _importer.isAlreadyHandled(profile, id),
    ensureCurrent: () => _ensureProfileUnchanged(profile),
  );

  Future<HealthImportedWorkoutPage> listImported({
    int offset = 0,
    int limit = _defaultImportedPageSize,
  }) {
    return _serialize(() async {
      final profile = await _requireActiveProfile();
      final page = await _importer.listImported(
        profile,
        offset: offset,
        limit: limit,
      );
      await _ensureProfileUnchanged(profile);
      return page;
    });
  }

  Future<void> restoreMissingImport(HealthImportedWorkout imported) {
    return _serialize(() async {
      final profile = await _requireActiveProfile();
      final activeLocalActivityId = await _importRepo.localActivityIdFor(
        profileId: profile.id,
        sourceId: imported.sourceId,
      );
      if (activeLocalActivityId != imported.localActivityId) {
        throw const AppException(AppErrorCode.healthImportFailed);
      }
      if (await _localActivities.get(imported.localActivityId) != null) {
        throw const AppException(AppErrorCode.healthImportFailed);
      }
      await _ensureProfileUnchanged(profile);
      await _importRepo.removeByLocalActivityId(imported.localActivityId);
    });
  }

  // ── Selective import ────────────────────────────────────────────────────

  /// Imports the workouts identified by [sourceIds].
  ///
  /// Finds each ID in the most recent [loadAvailable] result and reads its
  /// workout again, with its route and heart rate, one page of the list at a
  /// time. Skips IDs that are non-importable (route withheld) or already
  /// imported (idempotent / safe to call twice). An ID that is in neither the
  /// list nor the import history cannot be imported and counts as failed, and
  /// so does a workout that is gone, or lost its route, since it was listed.
  ///
  /// Returns the number of workouts successfully imported. Failures are
  /// counted but do not abort the rest of the batch.
  Future<({int imported, int failed})> importWorkouts(
    Iterable<String> sourceIds,
  ) {
    if (!_healthSyncEnabled) {
      return Future.value((imported: 0, failed: 0));
    }

    final ids = Set<String>.of(sourceIds);
    return _serialize(() async {
      final profile = await _requireActiveProfile();
      if (_cursor.profileId != profile.id) {
        _beginDiscovery(_cursor, profile, HealthImportRange.defaultRange);
        await _readNextPage(profile, _cursor);
      }

      final listedIds = {for (final w in _cursor.candidates) w.sourceId};
      var imported = 0;
      var failed = await _countUnhandled(profile, ids.difference(listedIds));
      for (final MapEntry(key: window, value: listed)
          in _cursor.importableByWindow(ids).entries) {
        final result = await _importListed(profile, window, listed);
        imported += result.imported;
        failed += result.failed;
      }
      await _finishImport(
        profile,
        imported: imported,
        failed: failed,
        advanceWatermark: imported > 0,
      );
      return (imported: imported, failed: failed);
    });
  }

  /// How many of [sourceIds] are neither imported nor recorded elsewhere, so
  /// a selected workout without data is reported as failed instead of being
  /// dropped silently.
  Future<int> _countUnhandled(
    ConnectionProfile profile,
    Iterable<String> sourceIds,
  ) async {
    var count = 0;
    for (final sourceId in sourceIds) {
      if (!await _importer.isAlreadyHandled(profile, sourceId)) count++;
    }
    return count;
  }

  /// Reads the [listed] workouts of one page again and imports them.
  Future<({int imported, int failed})> _importListed(
    ConnectionProfile profile,
    HealthDiscoveryWindow window,
    List<HealthWorkoutSummary> listed,
  ) async {
    final listedById = {for (final w in listed) w.sourceId: w};
    final List<HealthWorkout> workouts;
    try {
      await _ensureProfileUnchanged(profile);
      workouts = await _pageReader.readAgain(
        window,
        listedById.keys.toSet(),
        isAlreadyHandled: (id) => _importer.isAlreadyHandled(profile, id),
      );
    } catch (error) {
      _recordImportFailure(error);
      return (imported: 0, failed: listed.length);
    }
    // A workout is imported only once, so one that lost the route it was
    // listed with is not imported without it.
    final importable = [
      for (final workout in workouts)
        if (workout.isImportable &&
            (workout.hasRoute || !listedById[workout.sourceId]!.hasRoute))
          workout,
    ];
    final result = await _persistAll(profile, importable);
    final missing = listedById.keys.toSet().difference({
      for (final workout in importable) workout.sourceId,
    });
    return (
      imported: result.imported,
      failed: result.failed + await _countUnhandled(profile, missing),
    );
  }

  /// Stores each of [workouts] as a local activity, skipping any that was
  /// imported or recorded elsewhere meanwhile.
  Future<({int imported, int failed})> _persistAll(
    ConnectionProfile profile,
    List<HealthWorkout> workouts,
  ) async {
    var imported = 0;
    var failed = 0;
    for (final workout in workouts) {
      if (await _importRepo.isImported(
            profileId: profile.id,
            sourceId: workout.sourceId,
          ) ||
          await _isRecordedElsewhere(workout.sourceId)) {
        continue;
      }
      try {
        await _ensureProfileUnchanged(profile);
        await _importer.persist(profile, workout);
        imported++;
      } catch (error) {
        failed++;
        _recordImportFailure(error);
      }
    }
    return (imported: imported, failed: failed);
  }

  void _recordImportFailure(Object error) {
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.healthImportWorkoutFailed,
      details: diagnosticErrorDetails(error),
    );
  }

  Future<void> _finishImport(
    ConnectionProfile profile, {
    required int imported,
    required int failed,
    required bool advanceWatermark,
    int held = 0,
  }) async {
    if (advanceWatermark) {
      await _importRepo.setLastSyncAt(profile.id, _now());
    }
    if (imported > 0) {
      unawaited(_uploadQueue.drain());
    }
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.healthImportWorkouts,
      details: {'imported': imported, 'failed': failed, 'held': held},
    );
  }

  /// Imports every importable workout in [bounds] for [profile], as one
  /// automatic pass (see `HealthAutoSyncService`).
  ///
  /// A workout whose route may still arrive ([HealthWorkout.isHeldBack]) is
  /// left out; `heldUntil` is when the first such hold ends. The last-sync
  /// time only moves when nothing failed or is held, so the next pass reads
  /// those again. With `null` [bounds] nothing is read and only the sync time
  /// is recorded.
  ///
  /// Throws [AppException] with [AppErrorCode.notAuthenticated] when the
  /// active profile is no longer [profile].
  Future<({int imported, int failed, DateTime? heldUntil})> importIncremental(
    ConnectionProfile profile,
    HealthImportBounds? bounds,
  ) {
    if (!_healthSyncEnabled) {
      return Future.value((imported: 0, failed: 0, heldUntil: null));
    }
    return _serialize(() async {
      await _ensureProfileUnchanged(profile);
      // Its own discovery state, so the Health Sync screen's list and paging
      // stay as they are.
      final workouts = bounds == null
          ? const <HealthWorkout>[]
          : await _readNextPage(
              profile,
              HealthDiscoveryCursor()..begin(
                profileId: profile.id,
                range: HealthImportRange.defaultRange,
                bounds: bounds,
              ),
            );
      final now = _now();
      final held = workouts.where((w) => w.isHeldBack(now)).toList();
      final (:imported, :failed) = await _persistAll(profile, [
        for (final workout in workouts)
          if (workout.isImportable && !workout.isHeldBack(now)) workout,
      ]);
      // The watermark only moves when nothing failed or is held back: such a
      // workout must stay inside the next pass's window.
      await _finishImport(
        profile,
        imported: imported,
        failed: failed,
        held: held.length,
        advanceWatermark: failed == 0 && held.isEmpty,
      );
      return (
        imported: imported,
        failed: failed,
        heldUntil: firstHoldEnd(held),
      );
    });
  }

  // ── Private ─────────────────────────────────────────────────────────────

  Future<ConnectionProfile> _requireActiveProfile() async {
    final profile = await _activeConnectionProfile();
    if (profile == null) {
      throw const AppException(AppErrorCode.notAuthenticated);
    }
    return profile;
  }

  Future<void> _ensureProfileUnchanged(ConnectionProfile expected) async {
    final current = await _activeConnectionProfile();
    if (current?.id != expected.id || current?.origin != expected.origin) {
      throw const AppException(AppErrorCode.notAuthenticated);
    }
  }

  Future<T> _serialize<T>(Future<T> Function() operation) =>
      _queue.run(operation);
}
