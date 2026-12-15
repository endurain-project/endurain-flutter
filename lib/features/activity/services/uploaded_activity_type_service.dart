import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_upload_retry_policy.dart';
import 'package:endurain/features/activity/services/uploaded_activity_metrics_service.dart';

/// Sets the type of the server activity [activityId]
/// (`PATCH /activities/{activity_id}`).
///
/// [ifMatch] is the quoted entity tag of the version that was read, which the
/// server requires to refuse an edit of a newer one. In production this wraps
/// `ApiClient.patchJsonObject` (token-refreshing, profile-scoped).
typedef ServerActivityTypeSetter = Future<void> Function(
  String activityId,
  ActivityType type, {
  required String ifMatch,
  String? expectedOrigin,
  String? expectedProfileId,
});

/// Sets the type of the server activity a TCX walk or hike became.
///
/// TCX names no walk or hike, so the file says "other" and the server types
/// the activity as a workout. Until the type is set, the record names the
/// server activity in [LocalActivityRecord.pendingServerTypeActivityId].
class UploadedActivityTypeService {
  const UploadedActivityTypeService({
    required ServerActivityFetcher fetchActivity,
    required ServerActivityTypeSetter setActivityType,
    DiagnosticsRecorder diagnostics = const NoopDiagnosticsRecorder(),
  }) : _fetch = fetchActivity,
       _setType = setActivityType,
       _diagnostics = diagnostics;

  final ServerActivityFetcher _fetch;
  final ServerActivityTypeSetter _setType;
  final DiagnosticsRecorder _diagnostics;

  /// The type the server gives an activity whose TCX file names "other".
  static const String _serverWorkoutType = 'workout';

  /// Sets the type of the server activity [record] names, when the server
  /// still types it as a workout, and returns the record without it pending.
  ///
  /// An activity the server typed otherwise keeps that type: it merged the
  /// upload into an activity of its own, or the user edited it meanwhile.
  /// [activity] is the server activity when the caller has just read it; it is
  /// read here otherwise.
  ///
  /// Never throws: the upload succeeded. A failure that may pass keeps the type
  /// pending for the next attempt; a refusal that will not pass gives up.
  Future<LocalActivityRecord> apply({
    required LocalActivityRecord record,
    required LocalActivityRepository repository,
    required DateTime Function() now,
    Map<String, dynamic>? activity,
  }) async {
    final activityId = record.pendingServerTypeActivityId;
    if (activityId == null) return record;
    try {
      final current =
          activity ??
          await _fetch(
            activityId,
            expectedOrigin: record.connectionOrigin,
            expectedProfileId: record.connectionProfileId,
          );
      if (current['activity_type'] == _serverWorkoutType) {
        final version = jsonInt(current['version']);
        if (version == null) {
          throw const AppException(AppErrorCode.unexpectedResponseFormat);
        }
        await _setType(
          activityId,
          record.activityType,
          ifMatch: '"$version"',
          expectedOrigin: record.connectionOrigin,
          expectedProfileId: record.connectionProfileId,
        );
      }
    } catch (error) {
      final abandon = _isPermanent(error);
      _diagnostics.recordBreadcrumbSync(
        abandon
            ? DiagnosticsEvents.activityServerTypeAbandoned
            : DiagnosticsEvents.activityServerTypeFailed,
        details: {'id': record.id, ...diagnosticErrorDetails(error)},
      );
      if (!abandon) return record;
    }
    final done = record.copyWith(
      pendingServerTypeActivityId: null,
      updatedAt: now().toUtc(),
    );
    await repository.updateIfPresent(done);
    return done;
  }

  /// Whether [error] will not pass by trying again: the server refused the
  /// request (a `4xx` other than a timeout, rate limit or a version that
  /// changed meanwhile, which the next read resolves) or answered with
  /// something unreadable.
  static bool _isPermanent(Object error) {
    if (error is! AppException) return false;
    if (error.code == AppErrorCode.unexpectedResponseFormat) return true;
    final status = error.statusCode;
    return status != null &&
        status >= 400 &&
        status < 500 &&
        status != 412 &&
        !ActivityUploadFailures.isTransientStatus(status);
  }
}
