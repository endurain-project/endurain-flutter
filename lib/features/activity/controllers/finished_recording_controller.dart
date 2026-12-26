import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_upload_state.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/models/stored_activity_file.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_finalizer.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// Holds the finished recording on screen: stores it on the phone, uploads it
/// and deletes it.
///
/// `ActivityRecordingController` owns it, decides when a recording is finished
/// and turns a failed [save] into the recording's own state.
class FinishedRecordingController extends SafeNotifier {
  FinishedRecordingController({
    required this._uploadService,
    required this._repository,
    required this._finalizer,
    this._retentionSettingsRepository,
    Future<bool> Function()? isUploadAuthorized,
    this._onStored,
    DiagnosticsRecorder? diagnostics,
    DateTime Function()? now,
  }) : _isUploadAuthorized = isUploadAuthorized ?? _alwaysAuthorized,
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder(),
       _now = now ?? DateTime.now;

  static Future<bool> _alwaysAuthorized() async => true;

  final ActivityUploadService _uploadService;
  final LocalActivityRepository _repository;
  final ActivityFinalizer _finalizer;
  final ActivityRetentionSettingsRepository? _retentionSettingsRepository;
  final Future<bool> Function() _isUploadAuthorized;

  /// Runs once a finished recording is stored (saving it to Health).
  final Future<void> Function()? _onStored;
  final DiagnosticsRecorder _diagnostics;
  final DateTime Function() _now;

  LocalActivityRecord? _record;
  ActivityUploadStatus _uploadStatus = ActivityUploadStatus.idle;
  AppException? _uploadError;
  Future<void>? _activeUpload;

  /// The saved record of the finished recording, or `null` until it is stored.
  LocalActivityRecord? get record => _record;

  ActivityUploadStatus get uploadStatus => _uploadStatus;

  AppException? get uploadError => _uploadError;

  /// Stores [state] as the activity [id], with the points from [pages].
  /// Returns why it could not be stored, or `null` once it is.
  ///
  /// A recovered recording can be saved again when the app died after saving
  /// it but before the recorder let go of it. The saved record is kept then
  /// (it may already be uploaded) instead of being replaced by a pending one.
  Future<ActivityRecordingError?> save({
    required ActivityRecordingState state,
    required String id,
    required Stream<List<TrackRun>> pages,
    required String? connectionOrigin,
    required String? connectionProfileId,
  }) async {
    try {
      final existing = await _repository.get(id);
      if (existing != null) {
        _setRecord(existing);
        return null;
      }
      final file = await _writeGpx(state: state, id: id, pages: pages);
      if (file == null) {
        return ActivityRecordingError.gpxGenerationFailed;
      }
      _setRecord(
        await _finalizer.persist(
          state: state,
          id: id,
          file: file,
          connectionOrigin: connectionOrigin,
          connectionProfileId: connectionProfileId,
        ),
      );
      return null;
    } catch (error) {
      _record = null;
      _setUploadState(
        ActivityUploadStatus.failed,
        error: error is AppException
            ? error
            : AppException(AppErrorCode.activityLocalSaveFailed, cause: error),
      );
      return ActivityRecordingError.localSaveFailed;
    }
  }

  /// Streams the GPX from the recorder's store. A file that cannot be stored
  /// fails like any local save (rethrown); a document that cannot be built
  /// fails as a GPX generation failure and returns null.
  Future<StoredActivityFile?> _writeGpx({
    required ActivityRecordingState state,
    required String id,
    required Stream<List<TrackRun>> pages,
  }) async {
    try {
      return await _finalizer.writeGpx(state: state, pages: pages, id: id);
    } on AppException {
      rethrow;
    } catch (error) {
      // Sanitized breadcrumb only — record the error type, never coordinates,
      // so a field report can pinpoint a GPX-generation failure (the one path
      // that can lose a just-finished workout) without leaking GPS data.
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.activityGpxGenerationFailed,
        details: diagnosticErrorDetails(error),
      );
      return null;
    }
  }

  /// Hands the saved recording on: reports it stored and starts its upload.
  /// Signed out, it waits as pending; the upload queue sends it after the
  /// next sign-in.
  Future<void> handOver() async {
    unawaited(_onStored?.call());
    if (await _isUploadAuthorized()) {
      unawaited(upload());
    } else {
      _setUploadState(ActivityUploadStatus.awaitingSignIn);
    }
  }

  /// Uploads the saved recording; a call during an upload awaits that one.
  Future<void> upload() {
    final record = _record;
    if (record == null) {
      return Future<void>.value();
    }
    return _activeUpload ??= _upload(record)
        .whenComplete(() => _activeUpload = null);
  }

  Future<void> _upload(LocalActivityRecord record) async {
    _setUploadState(ActivityUploadStatus.uploading);
    try {
      final uploaded = await _uploadService.performUploadAttempt(
        record: record,
        repository: _repository,
        retentionRepository: _retentionSettingsRepository,
        now: _now,
      );
      _record = uploaded;
      if (uploaded.lastUploadErrorCode ==
          AppErrorCode.activityGpxCleanupFailed) {
        _setUploadState(
          ActivityUploadStatus.cleanupFailed,
          error: const AppException(AppErrorCode.activityGpxCleanupFailed),
        );
        return;
      }
      _setUploadState(ActivityUploadStatus.uploaded);
    } catch (error) {
      _setUploadState(
        ActivityUploadStatus.failed,
        error: error is AppException
            ? error
            : AppException(AppErrorCode.activityUploadFailed, cause: error),
      );
    }
  }

  /// Deletes the saved recording from the phone, if there is one. Returns
  /// whether nothing of it is left; a failure shows in [uploadStatus].
  Future<bool> delete() async {
    final record = _record;
    if (record == null) {
      return true;
    }
    try {
      await _repository.delete(record.id);
      return true;
    } on AppException catch (error) {
      _setUploadState(ActivityUploadStatus.cleanupFailed, error: error);
      return false;
    }
  }

  /// Lets go of the finished recording; what was saved stays on the phone.
  void clear() {
    _record = null;
    _setUploadState(ActivityUploadStatus.idle);
  }

  void _setRecord(LocalActivityRecord record) {
    _record = record;
    notify();
  }

  void _setUploadState(ActivityUploadStatus status, {AppException? error}) {
    _uploadStatus = status;
    _uploadError = error;
    notify();
  }
}
