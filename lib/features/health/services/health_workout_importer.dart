import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/utils/scoped_storage_key.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_track_metrics_calculator.dart';
import 'package:endurain/features/activity/services/track_samples.dart';
import 'package:endurain/features/health/models/health_imported_workout.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/repositories/health_import_repository.dart';
import 'package:endurain/features/health/services/health_workout_file_builder.dart';

/// Turns discovered health workouts into local activities and keeps the
/// import provenance consistent: dedupes against earlier imports and
/// workouts another Endurain path recorded, adopts pre-migration imports, and
/// writes the activity file (GPX with a route, TCX without), activity record
/// and provenance row for a new import.
///
/// Holds no state and does no profile checks or serialization; the caller
/// (`HealthSyncService`) pins the profile and serializes access.
class HealthWorkoutImporter {
  HealthWorkoutImporter({
    required HealthImportRepository importRepository,
    required LocalActivityRepository localActivities,
    required HealthWorkoutFileBuilder fileBuilder,
    required Future<bool> Function(String sourceId) isRecordedElsewhere,
    required DateTime Function() now,
    ActivityTrackMetricsCalculator metricsCalculator =
        const ActivityTrackMetricsCalculator(),
  }) : _importRepo = importRepository,
       _localActivities = localActivities,
       _fileBuilder = fileBuilder,
       _isRecordedElsewhere = isRecordedElsewhere,
       _now = now,
       _metricsCalculator = metricsCalculator;

  final HealthImportRepository _importRepo;
  final LocalActivityRepository _localActivities;
  final HealthWorkoutFileBuilder _fileBuilder;
  final Future<bool> Function(String sourceId) _isRecordedElsewhere;
  final DateTime Function() _now;
  final ActivityTrackMetricsCalculator _metricsCalculator;

  /// Whether the workout with [sourceId] is already imported for [profile]
  /// (adopting a stray pre-migration import) or was recorded by another
  /// Endurain path, so it is neither offered nor imported.
  Future<bool> isAlreadyHandled(
    ConnectionProfile profile,
    String sourceId,
  ) async {
    var importedLocalId = await _importRepo.localActivityIdFor(
      profileId: profile.id,
      sourceId: sourceId,
    );
    importedLocalId ??= await _adoptStrayImport(profile, sourceId);
    return importedLocalId != null || await _isRecordedElsewhere(sourceId);
  }

  /// One page of [profile]'s imported workouts, newest first, each with its
  /// local activity when it still exists.
  Future<HealthImportedWorkoutPage> listImported(
    ConnectionProfile profile, {
    required int offset,
    required int limit,
  }) async {
    final rows = await _importRepo.listImported(
      profileId: profile.id,
      offset: offset,
      limit: limit + 1,
    );
    final pageRows = rows.take(limit).toList();
    final localActivities = await _localActivities.getByIds(
      pageRows.map((entry) => entry.localActivityId).toSet(),
    );
    final localById = {
      for (final activity in localActivities) activity.id: activity,
    };
    return HealthImportedWorkoutPage(
      items: [
        for (final entry in pageRows)
          HealthImportedWorkout(
            sourceId: entry.sourceId,
            localActivityId: entry.localActivityId,
            importedAt: entry.importedAt,
            localActivity: localById[entry.localActivityId],
          ),
      ],
      hasMore: rows.length > limit,
    );
  }

  Future<void> persist(ConnectionProfile profile, HealthWorkout workout) async {
    final existingMappedLocalId = await _importRepo.localActivityIdFor(
      profileId: profile.id,
      sourceId: workout.sourceId,
    );
    final localId =
        existingMappedLocalId ?? _localIdFor(profile.id, workout.sourceId);
    final existing = await _localActivities.get(localId);
    if (existing != null) {
      if (existing.connectionOrigin != profile.origin ||
          existing.connectionProfileId != profile.id) {
        throw const AppException(AppErrorCode.healthImportFailed);
      }
      await _importRepo.markImported(
        profileId: profile.id,
        sourceId: workout.sourceId,
        localActivityId: localId,
      );
      return;
    }
    final samples = TrackSamples();
    final file = _fileBuilder.build(workout, samples: samples);

    final record = LocalActivityRecord.measured(
      id: localId,
      activityType: workout.type,
      startedAt: workout.startedAt,
      endedAt: workout.endedAt,
      metrics: switch (file.format) {
        ActivityFileFormat.gpx => _metricsCalculator.calculate(
          samples,
          workout.type,
        ),
        ActivityFileFormat.tcx => _metricsCalculator.calculateWithoutRoute(
          samples,
          workout.type,
          movingSeconds: workout.movingSeconds,
          distanceMeters: workout.distanceMeters,
        ),
      },
      pointCount: workout.route.length,
      activityFileName: await _localActivities.writeActivityFile(
        id: localId,
        format: file.format,
        contents: file.contents,
      ),
      createdAt: _now(),
      // Derive the upload idempotency key from the stable source workout UUID
      // so a re-import (e.g. after the local dedup table is lost) collapses to
      // the same server activity instead of creating a duplicate.
      idempotencyKey: existingMappedLocalId == null
          ? localId
          : 'health_${workout.sourceId}',
      connectionOrigin: profile.origin,
      connectionProfileId: profile.id,
      originApp: workout.originApp,
      originName: workout.originName,
    );

    await _localActivities.upsert(record);
    await _importRepo.markImported(
      profileId: profile.id,
      sourceId: workout.sourceId,
      localActivityId: localId,
    );
  }

  /// Reconciles a workout imported under a pre-origin-qualified profile id.
  ///
  /// Older app versions keyed health provenance on the raw server account id,
  /// which is not unique across origins. Returns the adopted local activity id
  /// when a stray provenance row for [sourceId] is confirmed — by its linked
  /// local activity's origin and (migrated) profile id — to belong to the
  /// active [profile], re-keying that row onto the current profile id. Returns
  /// `null` when there is nothing to adopt, so discovery treats the workout as
  /// importable. The linked activity is the source of truth, so a workout
  /// imported for a *different* connection on the same device is never adopted.
  Future<String?> _adoptStrayImport(
    ConnectionProfile profile,
    String sourceId,
  ) async {
    final strays = await _importRepo.importsForSource(sourceId);
    for (final stray in strays) {
      if (stray.profileId == profile.id) {
        // Already keyed to the active profile; the direct lookup handled it.
        continue;
      }
      final record = await _localActivities.get(stray.localActivityId);
      if (record != null &&
          record.connectionOrigin == profile.origin &&
          record.connectionProfileId == profile.id) {
        await _importRepo.reassignImportProfile(
          sourceId: sourceId,
          fromProfileId: stray.profileId,
          toProfileId: profile.id,
        );
        return stray.localActivityId;
      }
    }
    return null;
  }

  String _localIdFor(String profileId, String sourceId) {
    return scopedStorageKey('health', '$profileId\n$sourceId');
  }
}
