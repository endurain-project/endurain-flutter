import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/time_span.dart';
import 'package:endurain/core/utils/copy_with.dart';
import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/features/activity/models/activity_track_metrics.dart';
import 'package:endurain/features/activity/models/activity_type.dart';

enum LocalActivityUploadStatus {
  pending,
  uploaded,
  failed;

  static LocalActivityUploadStatus fromJson(Object? value) {
    return switch (value) {
      'pending' => LocalActivityUploadStatus.pending,
      'uploaded' => LocalActivityUploadStatus.uploaded,
      'failed' => LocalActivityUploadStatus.failed,
      _ => LocalActivityUploadStatus.failed,
    };
  }

  String toJson() => name;
}

class LocalActivityRecord {
  const LocalActivityRecord({
    required this.id,
    required this.activityType,
    required this.startedAt,
    required this.endedAt,
    required this.elapsedDurationSeconds,
    required this.distanceMeters,
    required this.pointCount,
    required this.activityFileName,
    required this.uploadStatus,
    required this.createdAt,
    required this.updatedAt,
    this.movingDurationSeconds,
    this.averageSpeedMetersPerSecond,
    this.maxSpeedMetersPerSecond,
    this.elevationGainMeters,
    this.averageHeartRateBpm,
    this.averagePowerWatts,
    this.averageCadenceRpm,
    this.uploadedAt,
    this.lastUploadAttemptAt,
    this.lastUploadErrorCode,
    this.autoRetryEligible = true,
    this.fileCleanupPending = false,
    this.uploadAttemptCount = 0,
    this.nextUploadAttemptAt,
    this.pendingServerTypeActivityId,
    this.idempotencyKey,
    this.connectionOrigin,
    this.connectionProfileId,
    this.originApp,
    this.originName,
    this.pauses,
  });

  /// A new record of a finished track whose activity file is stored as
  /// [activityFileName], waiting for its upload.
  LocalActivityRecord.measured({
    required this.id,
    required this.activityType,
    required this.startedAt,
    required this.endedAt,
    required ActivityTrackMetrics metrics,
    required this.pointCount,
    required this.activityFileName,
    required this.createdAt,
    this.idempotencyKey,
    this.connectionOrigin,
    this.connectionProfileId,
    this.originApp,
    this.originName,
    this.pauses,
  }) : elapsedDurationSeconds = metrics.elapsedSeconds.floor(),
       movingDurationSeconds = metrics.movingDurationSeconds,
       distanceMeters = metrics.distanceMeters,
       averageSpeedMetersPerSecond = metrics.averageSpeedMetersPerSecond,
       maxSpeedMetersPerSecond = metrics.maxSpeedMetersPerSecond,
       elevationGainMeters = metrics.elevationGainMeters,
       averageHeartRateBpm = metrics.averageHeartRateBpm,
       averagePowerWatts = metrics.averagePowerWatts,
       averageCadenceRpm = metrics.averageCadenceRpm,
       uploadStatus = LocalActivityUploadStatus.pending,
       updatedAt = createdAt,
       uploadedAt = null,
       lastUploadAttemptAt = null,
       lastUploadErrorCode = null,
       autoRetryEligible = true,
       fileCleanupPending = false,
       uploadAttemptCount = 0,
       nextUploadAttemptAt = null,
       pendingServerTypeActivityId = null;

  final String id;
  final ActivityType activityType;
  final DateTime startedAt;
  final DateTime endedAt;

  /// Time from the first to the last fix, pauses included. Records stored
  /// without a [movingDurationSeconds] hold the recording time without pauses.
  final int elapsedDurationSeconds;

  /// Time spent moving as the server computes it, the duration it shows for
  /// the activity. `null` when the track was not measured.
  final double? movingDurationSeconds;
  final double distanceMeters;
  final double? averageSpeedMetersPerSecond;
  final double? maxSpeedMetersPerSecond;
  final double? elevationGainMeters;
  final int? averageHeartRateBpm;
  final int? averagePowerWatts;
  final int? averageCadenceRpm;
  final int pointCount;
  final String activityFileName;

  /// The format of the stored activity file, or null when the file name has
  /// no known extension.
  ActivityFileFormat? get fileFormat =>
      ActivityFileFormat.ofFileName(activityFileName);

  final LocalActivityUploadStatus uploadStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? uploadedAt;
  final DateTime? lastUploadAttemptAt;
  final AppErrorCode? lastUploadErrorCode;

  /// Whether the durable queue may retry this record without user action.
  ///
  /// Network, timeout, and server 5xx failures remain eligible. Permanent
  /// request, authentication, configuration, and missing-file failures do not.
  final bool autoRetryEligible;

  /// The server accepted this activity, but removing its local activity file
  /// still needs retrying because retention is disabled.
  final bool fileCleanupPending;

  /// Consecutive transient upload failures since the last success, persisted
  /// so the backoff survives app restarts. Reset when the upload succeeds.
  final int uploadAttemptCount;

  /// Earliest time the durable queue may retry this record on its own. `null`
  /// means no backoff is pending. A manual retry ignores it.
  final DateTime? nextUploadAttemptAt;

  /// The id of the server activity whose type is still to be set to
  /// [activityType], or `null` when nothing is pending.
  ///
  /// Set when a TCX file of an activity the server would type otherwise
  /// uploads ([ActivityType.needsServerTypeAfterTcxUpload]), since TCX names
  /// only running and biking.
  final String? pendingServerTypeActivityId;

  /// Stable key used for server-side upload de-duplication.
  ///
  /// `null` for GPS recordings, whose [id] is already a stable, persisted
  /// identity generated once at recording start. Health imports set this to a
  /// value derived from the source workout's UUID so that re-importing the same
  /// workout (e.g. after a reinstall that loses the local dedup table) collapses
  /// to the same server activity. Use [effectiveIdempotencyKey] when uploading.
  final String? idempotencyKey;

  /// Canonical origin selected when the activity was persisted.
  ///
  /// A `null` value means the activity was recorded in guest mode. It remains
  /// local until a future explicit assignment action chooses its destination.
  final String? connectionOrigin;
  final String? connectionProfileId;

  /// The bundle id or package name of the app that recorded the activity, sent
  /// with every upload attempt. Null for Endurain's own recordings, and for an
  /// import whose app is not known.
  final String? originApp;

  /// The name people know [originApp] by, or null when it is not known.
  final String? originName;

  /// When the recording was paused, in time order. Null when it is not known:
  /// an activity stored before pauses were, or imported from Health.
  final List<TimeSpan>? pauses;

  /// Whether the account [profile] (`null` when none is signed in) may see
  /// this record in the local history: one it owns, or one no account owns
  /// yet, which the next sign-in claims. Another account's records stay on
  /// the device, out of view, until that account signs in again.
  bool isVisibleTo(ConnectionProfile? profile) {
    if (connectionOrigin == null && connectionProfileId == null) {
      return true;
    }
    return profile != null &&
        connectionOrigin == profile.origin &&
        connectionProfileId == profile.id;
  }

  /// The key to send as the upload `Idempotency-Key`: the explicit
  /// [idempotencyKey] when set, otherwise the stable record [id].
  String get effectiveIdempotencyKey => idempotencyKey ?? id;

  /// The duration to show, in whole seconds: the time spent moving, as on the
  /// server, or the recording time of a record without one.
  int get durationSeconds =>
      movingDurationSeconds?.floor() ?? elapsedDurationSeconds;

  /// This record with the values of [metrics].
  LocalActivityRecord withMetrics(ActivityTrackMetrics metrics) => copyWith(
    elapsedDurationSeconds: metrics.elapsedSeconds.floor(),
    movingDurationSeconds: metrics.movingDurationSeconds,
    distanceMeters: metrics.distanceMeters,
    averageSpeedMetersPerSecond: metrics.averageSpeedMetersPerSecond,
    maxSpeedMetersPerSecond: metrics.maxSpeedMetersPerSecond,
    elevationGainMeters: metrics.elevationGainMeters,
    averageHeartRateBpm: metrics.averageHeartRateBpm,
    averagePowerWatts: metrics.averagePowerWatts,
    averageCadenceRpm: metrics.averageCadenceRpm,
  );

  LocalActivityRecord copyWith({
    String? id,
    ActivityType? activityType,
    DateTime? startedAt,
    DateTime? endedAt,
    int? elapsedDurationSeconds,
    Object? movingDurationSeconds = kUnset,
    double? distanceMeters,
    Object? averageSpeedMetersPerSecond = kUnset,
    Object? maxSpeedMetersPerSecond = kUnset,
    Object? elevationGainMeters = kUnset,
    Object? averageHeartRateBpm = kUnset,
    Object? averagePowerWatts = kUnset,
    Object? averageCadenceRpm = kUnset,
    int? pointCount,
    String? activityFileName,
    LocalActivityUploadStatus? uploadStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? uploadedAt = kUnset,
    Object? lastUploadAttemptAt = kUnset,
    Object? lastUploadErrorCode = kUnset,
    bool? autoRetryEligible,
    bool? fileCleanupPending,
    int? uploadAttemptCount,
    Object? nextUploadAttemptAt = kUnset,
    Object? pendingServerTypeActivityId = kUnset,
    Object? idempotencyKey = kUnset,
    Object? connectionOrigin = kUnset,
    Object? connectionProfileId = kUnset,
    Object? originApp = kUnset,
    Object? originName = kUnset,
    Object? pauses = kUnset,
  }) {
    return LocalActivityRecord(
      id: id ?? this.id,
      activityType: activityType ?? this.activityType,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      elapsedDurationSeconds:
          elapsedDurationSeconds ?? this.elapsedDurationSeconds,
      movingDurationSeconds: identical(movingDurationSeconds, kUnset)
          ? this.movingDurationSeconds
          : movingDurationSeconds as double?,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      averageSpeedMetersPerSecond:
          identical(averageSpeedMetersPerSecond, kUnset)
          ? this.averageSpeedMetersPerSecond
          : averageSpeedMetersPerSecond as double?,
      maxSpeedMetersPerSecond: identical(maxSpeedMetersPerSecond, kUnset)
          ? this.maxSpeedMetersPerSecond
          : maxSpeedMetersPerSecond as double?,
      elevationGainMeters: identical(elevationGainMeters, kUnset)
          ? this.elevationGainMeters
          : elevationGainMeters as double?,
      averageHeartRateBpm: identical(averageHeartRateBpm, kUnset)
          ? this.averageHeartRateBpm
          : averageHeartRateBpm as int?,
      averagePowerWatts: identical(averagePowerWatts, kUnset)
          ? this.averagePowerWatts
          : averagePowerWatts as int?,
      averageCadenceRpm: identical(averageCadenceRpm, kUnset)
          ? this.averageCadenceRpm
          : averageCadenceRpm as int?,
      pointCount: pointCount ?? this.pointCount,
      activityFileName: activityFileName ?? this.activityFileName,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      uploadedAt: identical(uploadedAt, kUnset)
          ? this.uploadedAt
          : uploadedAt as DateTime?,
      lastUploadAttemptAt: identical(lastUploadAttemptAt, kUnset)
          ? this.lastUploadAttemptAt
          : lastUploadAttemptAt as DateTime?,
      lastUploadErrorCode: identical(lastUploadErrorCode, kUnset)
          ? this.lastUploadErrorCode
          : lastUploadErrorCode as AppErrorCode?,
      autoRetryEligible: autoRetryEligible ?? this.autoRetryEligible,
      fileCleanupPending: fileCleanupPending ?? this.fileCleanupPending,
      uploadAttemptCount: uploadAttemptCount ?? this.uploadAttemptCount,
      nextUploadAttemptAt: identical(nextUploadAttemptAt, kUnset)
          ? this.nextUploadAttemptAt
          : nextUploadAttemptAt as DateTime?,
      pendingServerTypeActivityId:
          identical(pendingServerTypeActivityId, kUnset)
          ? this.pendingServerTypeActivityId
          : pendingServerTypeActivityId as String?,
      idempotencyKey: identical(idempotencyKey, kUnset)
          ? this.idempotencyKey
          : idempotencyKey as String?,
      connectionOrigin: identical(connectionOrigin, kUnset)
          ? this.connectionOrigin
          : connectionOrigin as String?,
      connectionProfileId: identical(connectionProfileId, kUnset)
          ? this.connectionProfileId
          : connectionProfileId as String?,
      originApp: identical(originApp, kUnset)
          ? this.originApp
          : originApp as String?,
      originName: identical(originName, kUnset)
          ? this.originName
          : originName as String?,
      pauses: identical(pauses, kUnset)
          ? this.pauses
          : pauses as List<TimeSpan>?,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'activityType': activityType.apiValue,
      'startedAt': startedAt.toUtcIso8601(),
      'endedAt': endedAt.toUtcIso8601(),
      'elapsedDurationSeconds': elapsedDurationSeconds,
      if (movingDurationSeconds != null)
        'movingDurationSeconds': movingDurationSeconds,
      'distanceMeters': distanceMeters,
      if (averageSpeedMetersPerSecond != null)
        'averageSpeedMetersPerSecond': averageSpeedMetersPerSecond,
      if (maxSpeedMetersPerSecond != null)
        'maxSpeedMetersPerSecond': maxSpeedMetersPerSecond,
      if (elevationGainMeters != null)
        'elevationGainMeters': elevationGainMeters,
      if (averageHeartRateBpm != null)
        'averageHeartRateBpm': averageHeartRateBpm,
      if (averagePowerWatts != null) 'averagePowerWatts': averagePowerWatts,
      if (averageCadenceRpm != null) 'averageCadenceRpm': averageCadenceRpm,
      'pointCount': pointCount,
      'gpxFileName': activityFileName,
      'uploadStatus': uploadStatus.toJson(),
      'createdAt': createdAt.toUtcIso8601(),
      'updatedAt': updatedAt.toUtcIso8601(),
      if (uploadedAt != null) 'uploadedAt': uploadedAt!.toUtcIso8601(),
      if (lastUploadAttemptAt != null)
        'lastUploadAttemptAt': lastUploadAttemptAt!.toUtcIso8601(),
      if (lastUploadErrorCode != null)
        'lastUploadErrorCode': lastUploadErrorCode!.name,
      'autoRetryEligible': autoRetryEligible,
      'gpxCleanupPending': fileCleanupPending,
      'uploadAttemptCount': uploadAttemptCount,
      if (nextUploadAttemptAt != null)
        'nextUploadAttemptAt': nextUploadAttemptAt!.toUtcIso8601(),
      if (pendingServerTypeActivityId != null)
        'pendingServerTypeActivityId': pendingServerTypeActivityId,
      if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
      if (connectionOrigin != null) 'connectionOrigin': connectionOrigin,
      if (connectionProfileId != null)
        'connectionProfileId': connectionProfileId,
      if (originApp != null) 'originApp': originApp,
      if (originName != null) 'originName': originName,
      if (pauses case final pauses?) 'pauses': timeSpansToJson(pauses),
    };
  }

  factory LocalActivityRecord.fromJson(Map<dynamic, dynamic> json) {
    final id = jsonRequiredString(json['id'], 'id');
    final startedAt = jsonRequiredDateTime(json['startedAt'], 'startedAt');
    final endedAt = jsonRequiredDateTime(json['endedAt'], 'endedAt');
    final createdAt = jsonRequiredDateTime(json['createdAt'], 'createdAt');
    final updatedAt = jsonRequiredDateTime(json['updatedAt'], 'updatedAt');

    return LocalActivityRecord(
      id: id,
      activityType: ActivityType.fromApiValue(jsonString(json['activityType'])),
      startedAt: startedAt,
      endedAt: endedAt,
      elapsedDurationSeconds: jsonInt(json['elapsedDurationSeconds']) ?? 0,
      movingDurationSeconds: jsonDouble(json['movingDurationSeconds']),
      distanceMeters: jsonDouble(json['distanceMeters']) ?? 0,
      averageSpeedMetersPerSecond: jsonDouble(
        json['averageSpeedMetersPerSecond'],
      ),
      maxSpeedMetersPerSecond: jsonDouble(json['maxSpeedMetersPerSecond']),
      elevationGainMeters: jsonDouble(json['elevationGainMeters']),
      averageHeartRateBpm: jsonInt(json['averageHeartRateBpm']),
      averagePowerWatts: jsonInt(json['averagePowerWatts']),
      averageCadenceRpm: jsonInt(json['averageCadenceRpm']),
      pointCount: jsonInt(json['pointCount']) ?? 0,
      activityFileName: jsonRequiredString(json['gpxFileName'], 'gpxFileName'),
      uploadStatus: LocalActivityUploadStatus.fromJson(json['uploadStatus']),
      createdAt: createdAt,
      updatedAt: updatedAt,
      uploadedAt: jsonDateTime(json['uploadedAt']),
      lastUploadAttemptAt: jsonDateTime(json['lastUploadAttemptAt']),
      lastUploadErrorCode: appErrorCodeByName(json['lastUploadErrorCode']),
      autoRetryEligible: json['autoRetryEligible'] is bool
          ? json['autoRetryEligible'] as bool
          : true,
      fileCleanupPending: json['gpxCleanupPending'] is bool
          ? json['gpxCleanupPending'] as bool
          : false,
      uploadAttemptCount: jsonInt(json['uploadAttemptCount']) ?? 0,
      nextUploadAttemptAt: jsonDateTime(json['nextUploadAttemptAt']),
      pendingServerTypeActivityId: jsonString(
        json['pendingServerTypeActivityId'],
      ),
      idempotencyKey: jsonString(json['idempotencyKey']),
      connectionOrigin: jsonString(json['connectionOrigin']),
      connectionProfileId: jsonString(json['connectionProfileId']),
      originApp: jsonString(json['originApp']),
      originName: jsonString(json['originName']),
      pauses: timeSpansFromJson(json['pauses']),
    );
  }
}
