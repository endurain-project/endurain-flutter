import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/models/health_metric_import_status.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/features/health/models/health_metric_span.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_metric_repository.dart';
import 'package:endurain/features/health/repositories/health_metric_settings_repository.dart';
import 'package:endurain/features/health/services/health_access_service.dart';
import 'package:endurain/features/health/services/health_auto_sync_service.dart';
import 'package:endurain/features/health/services/health_metric_adapter.dart';
import 'package:endurain/features/health/services/health_metric_import_service.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// Which list the import screen shows.
enum DailyHealthDataView { available, imported }

/// Drives the screen that imports daily health data: what to import, what is
/// not imported yet, and what was.
///
/// The import itself belongs to [HealthMetricImportService] and goes on
/// without this controller; the lists are read anew whenever one ends.
///
/// Route-owned: a screen calls [load] when it opens.
class DailyHealthDataController extends SafeNotifier {
  DailyHealthDataController({
    required this._service,
    required this._settings,
    required this._repository,
    required this._adapter,
    required this._access,
    required this._autoSync,
    required this._sdkStatus,
    required this._activeConnectionProfile,
    required this._diagnostics,
  }) : _wasRunning = _service.status.value.isRunning {
    _service.status.addListener(_onStatusChanged);
  }

  static const int _importedPageSize = 40;

  final HealthMetricImportService _service;
  final HealthMetricSettingsRepository _settings;
  final HealthMetricRepository _repository;
  final HealthMetricAdapter _adapter;
  final HealthAccessService _access;
  final HealthAutoSyncService _autoSync;
  final Future<HealthSdkStatus> Function() _sdkStatus;
  final Future<ConnectionProfile?> Function() _activeConnectionProfile;
  final DiagnosticsRecorder _diagnostics;

  bool _wasRunning;
  ConnectionProfile? _profile;

  /// Goes up with every read of the available days, so an older one still
  /// running does not replace what a newer one found.
  int _previewRequest = 0;

  /// Like [_previewRequest], for what was imported.
  int _importedRequest = 0;

  // ── State ───────────────────────────────────────────────────────────────

  HealthSdkStatus _platform = HealthSdkStatus.unsupported;
  HealthSdkStatus get platform =>
      _profile == null ? HealthSdkStatus.unsupported : _platform;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  AppException? _loadError;

  /// Why the screen could not be opened.
  AppException? get loadError => _loadError;

  AppException? _actionError;

  /// Why the last thing the user did had no effect.
  AppException? get actionError => _actionError;

  /// The name of the health store: Apple Health or Health Connect.
  String get storeName => _adapter.store.name;

  /// The server the data goes to, as people know it.
  String get serverName => Uri.parse(_profile?.origin ?? '').authority;

  HealthMetricImportStatus get status => _service.status.value;

  bool _isBusy = false;

  /// Whether a question to the user or a setting is still being handled.
  bool get isBusy => _isBusy;

  /// Whether what to import can be changed now.
  bool get canChange => !_isBusy && !status.isRunning;

  Set<HealthMetricKind> _kinds = const {};
  Set<HealthMetricKind> get kinds => _kinds;

  HealthMetricRange _range = HealthMetricRange.last30Days;
  HealthMetricRange get range => _range;

  bool _autoImport = false;
  bool get autoImport => _autoImport;

  Set<HealthMetricKind>? _readable;

  /// What the user wants to import but Health Connect does not allow. Always
  /// empty on iOS, which never tells.
  Set<HealthMetricKind> get notAllowed => switch (_readable) {
    final readable? => _kinds.difference(readable),
    null => const {},
  };

  bool _accessDeclined = false;

  /// Whether asking changed nothing, so access can only be allowed in Health
  /// Connect itself.
  bool get accessDeclined => _accessDeclined;

  bool _historyDeclined = false;

  /// Like [accessDeclined], for access to past data.
  bool get historyDeclined => _historyDeclined;

  DailyHealthDataView _view = DailyHealthDataView.available;
  DailyHealthDataView get view => _view;

  HealthMetricPreview? _preview;

  /// What is not imported yet, or `null` before it was read.
  HealthMetricPreview? get preview => _preview;

  bool _isLoadingPreview = false;
  bool get isLoadingPreview => _isLoadingPreview;

  AppException? _previewError;

  /// Why the newest days could not be read. Those listed before stay.
  AppException? get previewError => _previewError;

  AppException? _moreError;

  /// Why the days before those listed could not be read.
  AppException? get moreError => _moreError;

  List<HealthMetricEntry> _imported = const [];

  /// What was imported, newest day first.
  List<HealthMetricEntry> get imported => _imported;

  bool _hasMoreImported = false;
  bool get hasMoreImported => _hasMoreImported;

  bool _hasRefused = false;

  /// Whether the server refused a value that has not changed since.
  bool get hasRefused => _hasRefused;

  bool _isLoadingImported = false;
  bool get isLoadingImported => _isLoadingImported;

  AppException? _importedError;
  AppException? get importedError => _importedError;

  bool _isStopping = false;

  /// Whether the user stopped the import, which still ends its last request.
  bool get isStopping => _isStopping;

  // ── Reading ─────────────────────────────────────────────────────────────

  /// Reads everything the screen shows.
  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    notify();
    try {
      _platform = await _sdkStatus();
      _profile = await _activeConnectionProfile();
      await _service.refreshStatus();
      if (_profile case final profile?
          when _platform == HealthSdkStatus.available) {
        _kinds = await _settings.kinds(profile.id);
        _range = await _settings.range(profile.id);
        _autoImport = await _autoSync.isDailyDataEnabled();
        _readable = (await _adapter.access()).readable;
      }
    } catch (error) {
      _loadError = _failure(error, DiagnosticsEvents.healthLoadStatusFailed);
    }
    _isLoading = false;
    notify();
    await _loadLists();
  }

  Future<void> _loadLists() async {
    if (isDisposed || !status.isSetUp || _loadError != null) return;
    await Future.wait([loadAvailable(), loadImported()]);
  }

  /// Reads the newest days that are not imported yet.
  Future<void> loadAvailable() => _loadPreview(null);

  /// Reads the days before those already listed.
  Future<void> loadMoreAvailable() async {
    final preview = _preview;
    if (preview == null || preview.isComplete || _isLoadingPreview) return;
    await _loadPreview(preview);
  }

  Future<void> _loadPreview(HealthMetricPreview? previous) async {
    final request = ++_previewRequest;
    final kinds = _kinds;
    _isLoadingPreview = true;
    _previewError = null;
    _moreError = null;
    notify();
    HealthMetricPreview? preview;
    AppException? failure;
    try {
      if (kinds.isNotEmpty) {
        final span =
            previous?.span ?? await _service.span(range: _range, kinds: kinds);
        preview = await _service.preview(
          span,
          kinds: kinds,
          previous: previous,
        );
      }
    } catch (error) {
      failure = _failure(error, DiagnosticsEvents.healthLoadStatusFailed);
    }
    if (isDisposed || request != _previewRequest) return;
    _isLoadingPreview = false;
    if (failure == null) {
      _preview = preview;
    } else if (previous == null) {
      _previewError = failure;
    } else {
      _moreError = failure;
    }
    notify();
  }

  /// Reads what was imported, as far as it is listed already.
  Future<void> loadImported() => _loadImported(
    _imported.length > _importedPageSize ? _imported.length : _importedPageSize,
  );

  Future<void> loadMoreImported() =>
      _loadImported(_imported.length + _importedPageSize);

  Future<void> _loadImported(int limit) async {
    final profile = _profile;
    if (profile == null) return;
    final request = ++_importedRequest;
    _isLoadingImported = true;
    _importedError = null;
    notify();
    List<HealthMetricEntry>? entries;
    bool? hasRefused;
    AppException? failure;
    try {
      hasRefused = await _repository.hasRefused(profile.id);
      entries = await _repository.list(profile.id, offset: 0, limit: limit + 1);
    } catch (error) {
      failure = _failure(error, DiagnosticsEvents.healthLoadStatusFailed);
    }
    if (isDisposed || request != _importedRequest) return;
    _isLoadingImported = false;
    _importedError = failure;
    _hasRefused = hasRefused ?? _hasRefused;
    if (entries != null) {
      _imported = entries.take(limit).toList();
      _hasMoreImported = entries.length > limit;
    }
    notify();
  }

  /// Looks again whether something can be read that could not before. Access
  /// is changed outside the app, so the screen calls it when the user returns.
  Future<void> recheckAccess() async {
    if (_isLoading || status.isRunning) return;
    if (_platform != HealthSdkStatus.available) return load();
    if (!status.isSetUp || _loadError != null) return;
    final couldReadMore =
        notAllowed.isNotEmpty ||
        _preview == null ||
        _preview!.records.isEmpty ||
        _preview!.span.limit == HealthMetricLimit.readableHistory;
    if (!couldReadMore) return;
    await _act(() async {
      _readable = (await _adapter.access()).readable;
    });
    await loadAvailable();
  }

  // ── What the user does ──────────────────────────────────────────────────

  void selectView(DailyHealthDataView view) {
    _view = view;
    notify();
  }

  Future<void> setKind(HealthMetricKind kind, {required bool isOn}) =>
      _change((profile) async {
        final kinds = isOn ? {..._kinds, kind} : _kinds.difference({kind});
        await _settings.setKinds(profile.id, kinds);
        _kinds = kinds;
      });

  Future<void> setRange(HealthMetricRange range) => _change((profile) async {
    await _settings.setRange(profile.id, range);
    _range = range;
  });

  /// Runs [action], which changes what is imported, and lists that.
  Future<void> _change(
    Future<void> Function(ConnectionProfile profile) action,
  ) async {
    final profile = _profile;
    if (profile == null || !canChange) return;
    final isSaved = await _act(
      () => action(profile),
      event: DiagnosticsEvents.healthAutoSyncSettingFailed,
    );
    if (!isSaved) return;
    // What another choice found says nothing about this one.
    _preview = null;
    if (status.isSetUp) await loadAvailable();
  }

  Future<void> setAutoImport(bool enabled) => _act(() async {
    try {
      await _autoSync.setDailyDataEnabled(enabled);
    } finally {
      // The choice may be kept although a later step failed.
      _autoImport = await _autoSync.isDailyDataEnabled();
    }
  }, event: DiagnosticsEvents.healthAutoSyncSettingFailed);

  /// Asks for access to daily health data, for the first time or again.
  Future<void> requestAccess() async {
    final before = notAllowed;
    final didAsk = await _act(() async {
      await _service.setUp();
      _readable = (await _adapter.access()).readable;
      // Health Connect stops asking after two denials.
      _accessDeclined =
          notAllowed.isNotEmpty && notAllowed.length == before.length;
    });
    if (didAsk) await _loadLists();
  }

  /// Asks Health Connect for access to past data.
  Future<void> requestHistoryAccess() async {
    var isAllowed = false;
    await _act(() async {
      isAllowed = await _access.requestHistoryAccess();
      _historyDeclined = !isAllowed;
    });
    if (isAllowed) await loadAvailable();
  }

  Future<void> installHealthConnect() => _act(_access.installHealthConnect);

  Future<void> startImport() => _service.importRange();

  void stopImport() {
    _isStopping = true;
    _service.cancelImport();
    notify();
  }

  /// Sends a value the server refused again.
  Future<void> retry(HealthMetricEntry entry) => _service.retry(entry.key);

  /// Runs [action] as the one thing being handled. Returns whether it worked;
  /// a failure is recorded as [event].
  Future<bool> _act(
    Future<void> Function() action, {
    String event = DiagnosticsEvents.healthRequestAccessFailed,
  }) async {
    if (_isBusy) return false;
    _isBusy = true;
    _actionError = null;
    notify();
    try {
      await action();
    } catch (error) {
      _actionError = _failure(error, event);
    }
    _isBusy = false;
    notify();
    return _actionError == null;
  }

  AppException _failure(Object error, String event) {
    final failure = error is AppException
        ? error
        : AppException(AppErrorCode.healthDataImportFailed, cause: error);
    _diagnostics.recordBreadcrumbSync(
      event,
      details: diagnosticErrorDetails(failure),
    );
    return failure;
  }

  void _onStatusChanged() {
    final isRunning = _service.status.value.isRunning;
    if (_wasRunning && !isRunning) {
      _isStopping = false;
      if (!_isLoading) unawaited(_loadLists());
    }
    _wasRunning = isRunning;
    notify();
  }

  @override
  void dispose() {
    _service.status.removeListener(_onStatusChanged);
    super.dispose();
  }
}
