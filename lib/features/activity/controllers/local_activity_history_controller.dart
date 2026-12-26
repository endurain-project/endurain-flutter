import 'dart:async';
import 'dart:isolate';
import 'dart:math';
import 'dart:ui';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/services/platform/share_service.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/repositories/activity_retention_settings_repository.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/features/activity/services/gpx_route_parser.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:flutter/foundation.dart';

/// GPX documents larger than this (in UTF-16 code units) are parsed on a
/// background isolate; smaller ones parse faster inline than an isolate spawn.
const int gpxIsolateParseThreshold = 64 * 1024;

GpxRoute? _parseGpxRoute(String gpx) => const GpxRouteParser().parse(gpx);

class LocalActivityHistoryController extends SafeNotifier {
  LocalActivityHistoryController({
    required this._activeConnectionProfile,
    required this._accountChanges,
    required this._repository,
    required ActivityUploadService uploadService,
    required this._shareService,
    this._retentionSettingsRepository,
    DateTime Function()? now,
    DiagnosticsRecorder? diagnostics,
    Future<void> Function(String localActivityId)? removeImportProvenance,
    Stream<void>? uploadCompletedSignal,
  }) : _uploadService = uploadService,
       _now = now ?? DateTime.now,
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder(),
       _removeImportProvenance = removeImportProvenance {
    // A sign-out can leave the history open: both session modes stay on
    // home, which this screen is pushed over.
    _accountChanges.addListener(_reloadForAccount);
    _uploadCompletedSubscription = uploadCompletedSignal?.listen(
      (_) => unawaited(_reloadShown(_loadedExtent)),
    );
  }

  static const int _pageSize = 20;

  /// The signed-in account, `null` when none is: the history lists only the
  /// records it may see ([LocalActivityRecord.isVisibleTo]).
  final Future<ConnectionProfile?> Function() _activeConnectionProfile;

  /// Fires when the signed-in account may have changed; the history then
  /// reloads what it shows for the account signed in.
  final Listenable _accountChanges;
  final LocalActivityRepository _repository;
  final ActivityUploadService _uploadService;
  final ShareService _shareService;
  final ActivityRetentionSettingsRepository? _retentionSettingsRepository;
  final DateTime Function() _now;
  final DiagnosticsRecorder _diagnostics;
  final Future<void> Function(String localActivityId)? _removeImportProvenance;

  /// Fires when a pass over the upload queue ended, which may have changed the
  /// upload status of the records shown.
  StreamSubscription<void>? _uploadCompletedSubscription;

  List<LocalActivityRecord> _records = const [];

  /// The record [loadRecord] shows, or `null` while the paged list is shown.
  String? _recordId;
  Set<String> _busyRecordIds = const {};

  /// Loaders in flight; [isLoading] holds until the last one ends.
  int _activeLoads = 0;

  /// Bumped whenever the list is replaced or an item removed, so a page that
  /// was read against the earlier list is dropped instead of appended.
  int _listGeneration = 0;
  AppException? _error;
  bool _hasMore = true;
  bool _retainUploadedFiles = true;

  /// The last retention value known to be in storage (read or written).
  bool _storedRetainUploadedFiles = true;

  /// Bumped by every save, so a read or a failed write that a newer save
  /// superseded never overwrites what the switch shows.
  int _retainSaveGeneration = 0;

  /// Retention writes run one at a time, in call order, so storage always ends
  /// on the last successful write. Reads wait behind it too, so a refresh
  /// during a pending write sees the written value.
  Future<void> _retainWriteQueue = Future<void>.value();

  List<LocalActivityRecord> get records => List.unmodifiable(_records);

  bool get isLoading => _activeLoads > 0;

  AppException? get error => _error;

  bool get hasMore => _hasMore;

  bool isBusy(String id) => _busyRecordIds.contains(id);

  /// Whether the file retention switch can be shown. It is hidden when no
  /// retention repository was provided, since the value could not be saved.
  bool get canConfigureFileRetention => _retentionSettingsRepository != null;

  /// Whether an activity file is kept on device after a successful upload.
  bool get retainUploadedFiles => _retainUploadedFiles;

  LocalActivityRecord? recordById(String id) {
    for (final record in _records) {
      if (record.id == id) {
        return record;
      }
    }
    return null;
  }

  Future<bool> hasActivityFile(LocalActivityRecord record) {
    return _repository.hasActivityFile(record);
  }

  /// Loads and parses the GPS route for [record] so a map can be drawn from the
  /// retained GPX file. Returns `null` when the activity is not a GPX one (a
  /// TCX file has no route), the file is missing (e.g. deleted after upload)
  /// or contains no track points, so callers can hide the map without
  /// special-casing errors.
  Future<GpxRoute?> loadRoute(LocalActivityRecord record) async {
    if (record.fileFormat != ActivityFileFormat.gpx) {
      return null;
    }
    try {
      if (!await hasActivityFile(record)) {
        return null;
      }
      final gpx = await _repository.readActivityFileContents(record);
      // A long activity's GPX is megabytes of text: parse it off the UI thread.
      return gpx.length > gpxIsolateParseThreshold
          ? await Isolate.run(() => _parseGpxRoute(gpx))
          : _parseGpxRoute(gpx);
    } catch (error) {
      // The caller still gets null (no map), but the failure is no longer
      // invisible in the diagnostics report.
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.activityRouteLoadFailed,
        details: {'id': record.id, ...diagnosticErrorDetails(error)},
      );
      return null;
    }
  }

  /// The laps stored with [record], or none for a recording without a Lap
  /// press. A failed read also gives none, so the details screen leaves the
  /// laps out, and is recorded in the diagnostics.
  Future<List<RecordingLap>> loadLaps(LocalActivityRecord record) async {
    try {
      return await _repository.getLaps(record.id);
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.activityLapsLoadFailed,
        details: {'id': record.id, ...diagnosticErrorDetails(error)},
      );
      return const [];
    }
  }

  /// Loads the first page of records and the file retention preference.
  ///
  /// The two loads are independent, so a failing preference read never blanks
  /// the list.
  Future<void> load() async {
    await Future.wait([_loadFirstPage(), _loadRetainUploadedFiles()]);
  }

  Future<void> _loadFirstPage() => _reloadFromStart(_pageSize);

  /// Re-reads the rows already loaded (at least one page) from the start in
  /// one query, so a refresh keeps the user's place in a long list.
  Future<void> refresh() async {
    await Future.wait([
      _reloadFromStart(_loadedExtent),
      _loadRetainUploadedFiles(),
    ]);
  }

  Future<void> _reloadFromStart(int limit) async {
    _recordId = null;
    final generation = ++_listGeneration;
    _beginLoad();
    try {
      // One extra row tells whether anything follows what was asked for.
      final rows = await _repository.listPage(
        offset: 0,
        limit: limit + 1,
        profile: await _activeConnectionProfile(),
      );
      if (generation == _listGeneration) {
        _records = rows.take(limit).toList();
        _hasMore = rows.length > limit;
      }
    } catch (error) {
      if (generation == _listGeneration) {
        _error = _asAppException(error);
      }
    } finally {
      _endLoad();
    }
  }

  /// Loads one record for a details route without depending on list paging.
  Future<void> loadRecord(String id) async {
    _recordId = id;
    final generation = ++_listGeneration;
    _beginLoad();
    try {
      final record = await _repository.get(id);
      final profile = await _activeConnectionProfile();
      if (generation == _listGeneration) {
        _records = record != null && record.isVisibleTo(profile)
            ? [record]
            : const [];
        _hasMore = false;
      }
    } catch (error) {
      if (generation == _listGeneration) {
        _error = _asAppException(error);
      }
    } finally {
      _endLoad();
    }
  }

  Future<void> loadMore() async {
    if (isLoading || !_hasMore) {
      return;
    }
    final generation = _listGeneration;
    _beginLoad(clearError: false);
    try {
      final page = await _repository.listPage(
        offset: _records.length,
        limit: _pageSize,
        profile: await _activeConnectionProfile(),
      );
      if (generation == _listGeneration) {
        _records = [..._records, ...page];
        _hasMore = page.length == _pageSize;
      }
    } catch (error) {
      if (generation == _listGeneration) {
        _error = _asAppException(error);
      }
    } finally {
      _endLoad();
    }
  }

  /// Re-reads what is shown, from the start, so no row or page read for the
  /// earlier account stays.
  void _reloadForAccount() {
    if (isDisposed) {
      return;
    }
    final extent = _loadedExtent;
    // Hidden at once, not when the reload ends: it may fail and keep them.
    // The reload notifies as it starts.
    _records = const [];
    unawaited(_reloadShown(extent));
  }

  /// The rows a reload asks for: those already loaded, at least one page.
  int get _loadedExtent => max(_records.length, _pageSize);

  /// Re-reads the one record [loadRecord] shows, or the list's first [extent]
  /// rows.
  Future<void> _reloadShown(int extent) => switch (_recordId) {
    final id? => loadRecord(id),
    null => _reloadFromStart(extent),
  };

  void _beginLoad({bool clearError = true}) {
    _activeLoads += 1;
    if (clearError) {
      _error = null;
    }
    notify();
  }

  void _endLoad() {
    _activeLoads -= 1;
    notify();
  }

  Future<void> _loadRetainUploadedFiles() async {
    final repository = _retentionSettingsRepository;
    if (repository == null) {
      return;
    }
    final generation = _retainSaveGeneration;
    try {
      // Read behind any pending write, so the result reflects it. Queued
      // writes never fail (they handle their own errors), so the read always
      // runs.
      final stored = await _retainWriteQueue.then(
        (_) => repository.isRetainUploadedFilesEnabled(),
      );
      if (generation != _retainSaveGeneration) {
        // A save started while this read was in flight; it owns the value.
        return;
      }
      _retainUploadedFiles = stored;
      _storedRetainUploadedFiles = stored;
      notify();
    } catch (_) {
      // Keep the safe default (retain) when the preference cannot be read.
    }
  }

  /// Persists the uploaded-files retention preference.
  ///
  /// Applied optimistically so the switch responds immediately. Writes are
  /// queued in call order; if the latest one fails, the switch reverts to the
  /// last value known to be stored. An earlier write that fails while a newer
  /// one is queued leaves the switch alone, since the newer write decides.
  Future<void> setRetainUploadedFiles(bool value) {
    final repository = _retentionSettingsRepository;
    if (repository == null) {
      return Future<void>.value();
    }
    final generation = ++_retainSaveGeneration;
    _retainUploadedFiles = value;
    notify();
    final write = _retainWriteQueue.then((_) async {
      try {
        await repository.setRetainUploadedFilesEnabled(value);
        _storedRetainUploadedFiles = value;
      } catch (_) {
        if (generation == _retainSaveGeneration) {
          _retainUploadedFiles = _storedRetainUploadedFiles;
          notify();
        }
      }
    });
    _retainWriteQueue = write;
    return write;
  }

  /// Shares the activity file of the record with [id], with the MIME type of
  /// its format.
  Future<void> exportActivityFile(
    String id, {
    String? subject,
    Rect? sharePositionOrigin,
  }) async {
    final record = await _repository.get(id);
    if (record == null) {
      throw const AppException(AppErrorCode.activityLocalActivityNotFound);
    }
    final path = await _repository.readActivityFilePath(record);
    await _shareService.shareFiles(
      [path],
      // Reading the path succeeded, so the storage accepted the file name and
      // its extension names a format.
      mimeType: record.fileFormat!.mimeType,
      subject: subject,
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  Future<void> retryUpload(String id) async {
    if (_busyRecordIds.contains(id)) {
      return;
    }
    final record = await _repository.get(id);
    if (record == null) {
      throw const AppException(AppErrorCode.activityLocalActivityNotFound);
    }

    _setBusy(id, busy: true);
    try {
      await _uploadService.performUploadAttempt(
        record: record,
        repository: _repository,
        retentionRepository: _retentionSettingsRepository,
        now: _now,
      );
      await _refreshRecord(id);
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.activityUploadRetryFailed,
        details: {'id': id, ...diagnosticErrorDetails(error)},
      );
      await _refreshRecord(id);
      rethrow;
    } finally {
      _setBusy(id, busy: false);
    }
  }

  Future<void> delete(String id) async {
    if (_busyRecordIds.contains(id)) {
      return;
    }
    _setBusy(id, busy: true);
    try {
      await _repository.delete(id);
      await _removeImportProvenance?.call(id);
      _listGeneration += 1;
      _records = _records.where((record) => record.id != id).toList();
      notify();
    } finally {
      _setBusy(id, busy: false);
    }
  }

  Future<void> _refreshRecord(String id) async {
    final updated = await _repository.get(id);
    final profile = await _activeConnectionProfile();
    final index = _records.indexWhere((record) => record.id == id);
    // The attempt may have signed the account out (a rejected token refresh).
    if (updated == null || !updated.isVisibleTo(profile)) {
      if (index >= 0) {
        _records = [..._records]..removeAt(index);
      }
      notify();
      return;
    }
    if (index < 0) {
      _records = [updated, ..._records];
    } else {
      _records = [..._records]..[index] = updated;
    }
    notify();
  }

  @override
  void dispose() {
    _accountChanges.removeListener(_reloadForAccount);
    unawaited(_uploadCompletedSubscription?.cancel());
    super.dispose();
  }

  void _setBusy(String id, {required bool busy}) {
    final ids = {..._busyRecordIds};
    if (busy) {
      ids.add(id);
    } else {
      ids.remove(id);
    }
    _busyRecordIds = ids;
    notify();
  }

  /// Normalizes any caught error into a typed [AppException] so the controller
  /// only ever exposes a typed error the UI can localize.
  AppException _asAppException(Object error) {
    return error is AppException
        ? error
        : AppException(AppErrorCode.activityLocalLoadFailed, cause: error);
  }
}
