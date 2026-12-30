import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/process_lock.dart';
import 'package:endurain/core/utils/serial_task_queue.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/models/health_metric_import_run.dart';
import 'package:endurain/features/health/models/health_metric_import_status.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/models/health_metric_span.dart';
import 'package:endurain/features/health/models/health_metric_sync_state.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_metric_repository.dart';
import 'package:endurain/features/health/repositories/health_metric_settings_repository.dart';
import 'package:endurain/features/health/services/health_metric_adapter.dart';
import 'package:endurain/features/health/services/health_metric_reader.dart';
import 'package:endurain/features/health/services/health_metric_sender.dart';
import 'package:endurain/features/health/services/health_metric_span_plan.dart';
import 'package:flutter/foundation.dart';

/// How many days every import reads again, today included: wearables save
/// data late, and apps correct it.
const _recentDays = 7;

/// Keeps the app and the headless engine of a background import from sending
/// the same days at the same time. Taken per window, so an import of years
/// never holds it for long.
const _lock = ProcessLock(
  'health_metric_import',
  staleAfter: Duration(minutes: 10),
);

/// Imports daily health data (steps, sleep, weight and water) from Apple Health
/// or Health Connect to the server.
///
/// Every import compares what the phone has with what was sent before and
/// sends the difference, app by app. [importRange] is the one the user starts:
/// it walks back over the chosen range and goes on where an earlier one
/// stopped. [importRecent] is the automatic one, over the last days. Only one
/// runs at a time.
///
/// Lives as long as the app, so an import goes on when the user leaves the
/// screen that started it; [status] is what screens follow.
class HealthMetricImportService {
  HealthMetricImportService({
    required this._adapter,
    required this._reader,
    required this._sender,
    required this._repository,
    required this._settings,
    required this._sdkStatus,
    required this._activeConnectionProfile,
    required this._diagnostics,
    required this._healthSyncEnabled,
    this._onServerChanged,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final HealthMetricAdapter _adapter;
  final HealthMetricReader _reader;
  final HealthMetricSender _sender;
  final HealthMetricRepository _repository;
  final HealthMetricSettingsRepository _settings;
  final Future<HealthSdkStatus> Function() _sdkStatus;
  final Future<ConnectionProfile?> Function() _activeConnectionProfile;
  final DiagnosticsRecorder _diagnostics;
  final bool _healthSyncEnabled;

  /// Called after every import that changed something on the server.
  final VoidCallback? _onServerChanged;
  final DateTime Function() _now;
  final SerialTaskQueue _queue = SerialTaskQueue();

  /// Keeps a slow read of [status] from replacing that of a later account.
  final SerialTaskQueue _refreshes = SerialTaskQueue();
  final ValueNotifier<HealthMetricImportStatus> _status = ValueNotifier(
    const HealthMetricImportStatus(),
  );

  /// The profile [status] tells about.
  String? _statusProfileId;

  /// The import running now, or `null`.
  HealthMetricImportRun? _running;

  /// The import of the active profile, for the screens that show it.
  ValueListenable<HealthMetricImportStatus> get status => _status;

  /// The name of the health store: Apple Health or Health Connect.
  String get storeName => _adapter.store.name;

  CalendarDay get _today => CalendarDay.ofLocal(_now());

  /// Reads [status] anew. Called when the account may have changed: an import
  /// running for another one is stopped. Never throws.
  Future<void> refreshStatus() => _refreshes.run(() async {
    try {
      await _refreshStatus();
    } catch (error) {
      _status.value = _status.value.copyWith(error: () => _failure(error));
    }
  });

  Future<void> _refreshStatus() async {
    final profile = await _activeConnectionProfile();
    if (_running case final running? when running.profile.id != profile?.id) {
      running.cancellation.cancel();
    }
    if (profile == null || !_healthSyncEnabled) {
      _statusProfileId = null;
      _status.value = const HealthMetricImportStatus();
      return;
    }
    final sdkStatus = await _sdkStatus();
    final isSetUp =
        sdkStatus == HealthSdkStatus.available && await _isSetUp(profile);
    final state = await _repository.syncState(profile.id);
    final isSameProfile = _statusProfileId == profile.id;
    final current = _status.value;
    _statusProfileId = profile.id;
    _status.value = HealthMetricImportStatus(
      isSupported: sdkStatus != HealthSdkStatus.unsupported,
      isSetUp: isSetUp,
      lastImportAt: state.lastImportAt,
      progress: isSameProfile ? current.progress : null,
      error: isSameProfile ? current.error : null,
    );
  }

  /// Asks for access to daily health data, after which the import counts as
  /// set up for the active profile, whatever the user answered: HealthKit never
  /// tells, and what is not allowed only counts as missing.
  Future<void> setUp() async {
    final profile = await _requireProfile();
    await _adapter.requestAccess();
    await _settings.setSetUp(profile.id);
    await refreshStatus();
  }

  /// The days an import of [range] goes through, and what keeps it from going
  /// further back.
  Future<HealthMetricSpan> span({
    required HealthMetricRange range,
    required Set<HealthMetricKind> kinds,
  }) async {
    final profile = await _requireProfile();
    return _span(range, kinds, await _serverDays(profile));
  }

  /// The records of [span] the server does not have yet, for up to
  /// [healthMetricBatchDays] days: the newest, or those before [previous].
  Future<HealthMetricPreview> preview(
    HealthMetricSpan span, {
    required Set<HealthMetricKind> kinds,
    HealthMetricPreview? previous,
  }) async {
    final profile = await _requireProfile();
    final last = previous?.first.addDays(-1) ?? span.last;
    final first = healthMetricWindowStart(last, span.first);
    final records = await _reader.read(first: first, last: last, kinds: kinds);
    return HealthMetricPreview(
      span: span,
      first: first,
      records: [
        ...?previous?.records,
        ...await _repository.notSent(
          profile.id,
          records,
          first: first,
          last: last,
        ),
      ],
    );
  }

  /// Imports the days of the range the user chose, newest first, until it is
  /// done or [cancelImport] is called. Does nothing while an import runs.
  ///
  /// Never throws; [status] tells how it went.
  Future<void> importRange() async {
    if (_running != null) return;
    await _run((import) async {
      final profile = import.profile;
      final days = await _serverDays(profile, import.cancellation);
      final span = await _span(
        await _settings.range(profile.id),
        import.kinds,
        days,
      );
      final total = span.last.differenceInDays(span.first) + 1;
      _progress(import, (done: 0, total: total));

      // Days an earlier import went through are only skipped once the recent
      // ones were read again.
      final recent = span.last.addDays(-_recentDays);
      var walk = (await _repository.syncState(profile.id)).walk;
      if (walk != null && !walk.kinds.containsAll(import.kinds)) walk = null;
      var last = span.last;
      // Days with something left to send, or that a kind could not be read on,
      // are not skipped by a later import, so nothing before them is remembered
      // either.
      final readableFrom = await _reader.firstDayOfAll(import.kinds);
      var isWhole = true;
      while (!last.isBefore(span.first) && !import.isCancelled) {
        if (walk != null &&
            !last.isAfter(walk.last) &&
            !last.isBefore(walk.first)) {
          last = walk.first.addDays(-1);
          continue;
        }
        final first = healthMetricWindowStart(last, span.first);
        isWhole &= await _importWindow(
          import,
          days: () async => days,
          first,
          last,
        );
        if (import.isCancelled) break;
        isWhole &= readableFrom == null || !first.isBefore(readableFrom);
        if (isWhole && !first.isAfter(recent)) {
          walk = walk.through(first, recent, import.kinds);
          await _repository.setWalk(profile.id, walk);
        }
        last = first.addDays(-1);
        _progress(import, (
          done: span.last.differenceInDays(first) + 1,
          total: total,
        ));
      }
      // The next import of the whole range reads all of it again.
      if (!import.isCancelled) await _repository.setWalk(profile.id, null);
    });
  }

  /// Stops the running import, after the request being sent.
  void cancelImport() => _running?.cancellation.cancel();

  /// Imports the last days when automatic import is on for the active profile.
  ///
  /// Returns whether it went without failures, or `null` when it is off, not
  /// set up, or not allowed to read anything. An import already running reads
  /// the same days, so nothing more is done then. Throws [AppException] when
  /// that cannot be told.
  Future<bool?> importRecent() async {
    if (!_healthSyncEnabled) return null;
    final profile = await _activeConnectionProfile();
    if (profile == null ||
        !await _settings.isAutoImportEnabled(profile.id) ||
        await _sdkStatus() != HealthSdkStatus.available ||
        !await _isSetUp(profile)) {
      return null;
    }
    final readable = (await _adapter.access()).readable;
    final kinds = await _settings.kinds(profile.id);
    if (kinds.isEmpty ||
        readable != null && kinds.intersection(readable).isEmpty) {
      return null;
    }
    if (_running != null) return true;
    if (_statusProfileId != profile.id) await refreshStatus();
    return _run((import) async {
      _progress(import, (done: 0, total: _recentDays));
      await _importWindow(
        import,
        days: () => _serverDays(import.profile, import.cancellation),
        _today.addDays(1 - _recentDays),
        _today,
      );
    }, checked: profile);
  }

  /// Sends the refused record [key] again, as the phone has it now. One the
  /// phone no longer has is forgotten.
  ///
  /// Never throws; [status] tells how it went.
  Future<void> retry(HealthMetricKey key) async {
    if (_running != null) return;
    await _run(
      (import) => _lock.run(() async {
        _progress(import, (done: 0, total: 1));
        final records = await _reader.read(
          first: key.day,
          last: key.day,
          kinds: {key.kind},
        );
        final record = records.where((record) => record.key == key).firstOrNull;
        if (record == null) {
          await _repository.delete(import.profile.id, key);
          return;
        }
        await _send(import, [record]);
      }),
    );
  }

  /// Forgets what was imported and chosen on this phone, for every profile.
  ///
  /// Called after sign-out. Stops a running import and waits for it, also for
  /// one in the background, so it cannot store anything after the delete.
  Future<void> deleteLocalData() {
    cancelImport();
    return _queue.run(() async {
      await _lock.run(() async {
        await _repository.deleteAll();
        await _settings.clearAll();
      });
      await refreshStatus();
    });
  }

  // ── One import ──────────────────────────────────────────────────────────

  /// Runs [action] as the import, and brings [status] up to date with how it
  /// ended. Returns whether nothing failed.
  ///
  /// Does nothing when another account than [checked], for which the import
  /// was found to apply, has signed in meanwhile.
  Future<bool> _run(
    Future<void> Function(HealthMetricImportRun import) action, {
    ConnectionProfile? checked,
  }) {
    return _queue.run(() async {
      final ConnectionProfile profile;
      final HealthMetricImportRun import;
      try {
        profile = await _requireProfile();
        if (checked != null && checked.id != profile.id) return true;
        import = HealthMetricImportRun(
          profile,
          await _settings.kinds(profile.id),
        );
      } catch (error) {
        _status.value = _status.value.copyWith(error: () => _failure(error));
        return false;
      }
      _running = import;
      try {
        await action(import);
        if (!import.isCancelled) await _saveFinished(import);
      } on HealthMetricImportCancelled {
        // Stopped while it waited for the server.
      } catch (error) {
        import.error = _failure(error);
      } finally {
        _running = null;
        _finish(import);
      }
      return import.error == null;
    });
  }

  static AppException _failure(Object error) =>
      AppException.from(error, fallback: AppErrorCode.healthDataImportFailed);

  void _finish(HealthMetricImportRun import) {
    _diagnostics.recordBreadcrumbSync(
      import.error == null
          ? DiagnosticsEvents.healthDailyImportFinished
          : DiagnosticsEvents.healthDailyImportFailed,
      details: import.diagnosticDetails,
    );
    if (import.changedServer) _onServerChanged?.call();
    if (_statusProfileId != import.profile.id) return;
    _status.value = _status.value.copyWith(
      progress: () => null,
      lastImportAt: import.finishedAt,
      error: () => import.error,
    );
  }

  void _progress(
    HealthMetricImportRun import,
    HealthMetricImportProgress progress,
  ) {
    if (_statusProfileId != import.profile.id) return;
    _status.value = _status.value.copyWith(
      progress: () => progress,
      error: () => null,
    );
  }

  /// Imports what is new or changed from [first] to [last]. [days] is asked
  /// only when there is something to send. Returns whether the server took the
  /// data of every app.
  Future<bool> _importWindow(
    HealthMetricImportRun import,
    CalendarDay first,
    CalendarDay last, {
    required Future<HealthMetricServerDays> Function() days,
  }) => _lock.run(() async {
    final records = await _repository.notSent(
      import.profile.id,
      await _reader.read(first: first, last: last, kinds: import.kinds),
      first: first,
      last: last,
    );
    if (records.isEmpty) return true;
    final allowed = await days();
    final byApp = <String, List<HealthMetricRecord>>{};
    for (final record in records) {
      if (!allowed.takes(record.day)) continue;
      byApp.putIfAbsent(record.originApp, () => []).add(record);
    }
    var isWhole = true;
    for (final batch in byApp.values) {
      try {
        await _send(import, batch);
      } on AppException catch (error) {
        // Only this app is one too many; those the server knows still go.
        if (error.code != AppErrorCode.healthDataSourceLimit) rethrow;
        import.error = error;
        isWhole = false;
      }
    }
    return isWhole;
  });

  Future<void> _send(
    HealthMetricImportRun import,
    List<HealthMetricRecord> records,
  ) => _sender.send(
    records,
    profile: import.profile,
    today: _today,
    cancellation: import.cancellation,
    onResult: (result) => _remember(import, result),
  );

  Future<void> _remember(
    HealthMetricImportRun import,
    HealthMetricSendResult result,
  ) async {
    // First, as it holds also when the phone cannot store the rest.
    import
      ..sent += result.taken.length
      ..refused += result.refused.length
      ..changedServer |= result.changed;
    final at = _now();
    await _repository.save(import.profile.id, [
      for (final record in result.taken)
        HealthMetricEntry.of(record, updatedAt: at),
      for (final record in result.refused)
        HealthMetricEntry.of(
          record,
          updatedAt: at,
          error: AppErrorCode.healthDataRefused,
        ),
    ]);
  }

  // ── Days ────────────────────────────────────────────────────────────────

  Future<HealthMetricServerDays> _serverDays(
    ConnectionProfile profile, [
    HealthMetricCancellation? cancellation,
  ]) => _sender.days(profile, today: _today, cancellation: cancellation);

  Future<HealthMetricSpan> _span(
    HealthMetricRange range,
    Set<HealthMetricKind> kinds,
    HealthMetricServerDays server,
  ) => planHealthMetricSpan(
    range: range,
    kinds: kinds,
    adapter: _adapter,
    server: server,
    today: _today,
  );

  Future<void> _saveFinished(HealthMetricImportRun import) =>
      _lock.run(() async {
        final id = import.profile.id;
        // The app may have deleted everything while this ran in the background.
        if (!await _settings.isSetUp(id)) return;
        final at = import.finishedAt = _now().toUtc();
        await _repository.setLastImportAt(id, at);
      });

  /// Whether the user went through [setUp]. The iOS keychain, which remembers
  /// it, outlives the app, but HealthKit asks anew once it is installed again.
  Future<bool> _isSetUp(ConnectionProfile profile) async {
    if (!await _settings.isSetUp(profile.id)) return false;
    final access = await _adapter.access();
    return access.readable != null || !access.needsRequest;
  }

  Future<ConnectionProfile> _requireProfile() async =>
      await _activeConnectionProfile() ??
      (throw const AppException(AppErrorCode.notAuthenticated));
}
