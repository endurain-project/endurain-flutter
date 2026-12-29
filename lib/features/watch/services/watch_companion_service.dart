import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/utils/serial_task_queue.dart';
import 'package:endurain/core/utils/single_flight.dart';
import 'package:endurain/features/watch/models/watch_session_handoff.dart';
import 'package:endurain/features/watch/models/watch_settings.dart';
import 'package:endurain/features/watch/models/watch_transport_event.dart';
import 'package:endurain/features/watch/services/watch_session_ingestion_service.dart';
import 'package:endurain/features/watch/services/watch_transport_adapter.dart';
import 'package:flutter/foundation.dart';

/// Summary of one sync pass over the pending watch handoffs.
class WatchSyncSummary {
  const WatchSyncSummary({
    this.ingested = 0,
    this.duplicates = 0,
    this.skipped = 0,
    this.deferred = 0,
    this.failed = 0,
  });

  final int ingested;
  final int duplicates;

  /// Empty sessions, acknowledged and dropped.
  final int skipped;

  /// Sessions left queued on the watch without being an error: still
  /// incomplete or unreadable by this app version.
  final int deferred;

  final int failed;

  bool get hasNewActivities => ingested > 0;

  WatchSyncSummary operator +(WatchSyncSummary other) => WatchSyncSummary(
    ingested: ingested + other.ingested,
    duplicates: duplicates + other.duplicates,
    skipped: skipped + other.skipped,
    deferred: deferred + other.deferred,
    failed: failed + other.failed,
  );
}

/// App-lifetime coordinator that pulls finished sessions off a paired watch and
/// feeds them into the phone's existing activity pipeline.
///
/// It owns no UI state and no upload logic of its own: [WatchTransportAdapter]
/// provides the sessions, [WatchSessionIngestionService] persists them, and the
/// injected `onActivitiesIngested` callback (wired to the durable upload queue)
/// takes it from there.
///
/// [syncPendingSessions] is single-flight, so a link-status change, a push
/// event, and an app-resume cannot start overlapping drains. A request that
/// arrives while a drain is running schedules one follow-up pass, so a handoff
/// queued after the running pass read the list is still picked up. Sync passes
/// and [discardPendingSessions] take turns on the inbox, never overlapping.
class WatchCompanionService {
  WatchCompanionService({
    required WatchTransportAdapter transport,
    required WatchSessionIngestionService ingestionService,
    required Future<WatchSettings> Function() readSettings,
    Listenable? settingsChanges,
    Future<void> Function()? onActivitiesIngested,
    DiagnosticsRecorder? diagnostics,
  }) : _transport = transport,
       _ingestionService = ingestionService,
       _readSettings = readSettings,
       _settingsChanges = settingsChanges,
       _onActivitiesIngested = onActivitiesIngested,
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder() {
    _eventSubscription = _transport.events.listen(
      _handleEvent,
      // A transport-level failure must not escape as an uncaught async error:
      // the handoffs stay queued and the next sync pass retries them.
      onError: _recordFailure,
    );
    _settingsChanges?.addListener(_publishChangedSettings);
  }

  final WatchTransportAdapter _transport;
  final WatchSessionIngestionService _ingestionService;
  final Future<WatchSettings> Function() _readSettings;

  /// Notifies when a setting [_readSettings] reads changed outside the
  /// settings screens that publish on save, such as the units.
  final Listenable? _settingsChanges;
  final Future<void> Function()? _onActivitiesIngested;
  final DiagnosticsRecorder _diagnostics;

  StreamSubscription<WatchTransportEvent>? _eventSubscription;

  /// Runs [publishSettings] calls one at a time, in call order.
  final SerialTaskQueue _publishWork = SerialTaskQueue();

  /// Serializes the work that reads the inbox: sync passes and discards.
  final SerialTaskQueue _inboxWork = SerialTaskQueue();
  late final SingleFlight<WatchSyncSummary> _syncFlight =
      SingleFlight<WatchSyncSummary>(
        pass: () => _inboxWork.run(_runSync),
        combine: (total, next) => total + next,
        canContinue: () => !_disposed,
      );
  bool _disposed = false;

  /// Drains every pending handoff, persisting each finished watch session as a
  /// local activity and acknowledging the ones that reached a terminal state.
  ///
  /// Never throws: transport failures are reported as a breadcrumb and the
  /// handoffs stay queued for the next pass.
  ///
  /// A call made while a drain is running joins it, and also schedules one
  /// more pass once it finishes; the returned summary covers both passes.
  Future<WatchSyncSummary> syncPendingSessions() => _syncFlight.run();

  /// Discards every pending handoff without storing it, those this app
  /// version cannot read included, so neither the phone nor the watch keeps
  /// those sessions. Used when the user deletes the local data at sign-out.
  ///
  /// Runs after a sync pass in progress, so whatever that pass stored is
  /// already in the local activities the caller deletes next. A watch out of
  /// reach keeps its own copies until the acknowledgements reach it.
  ///
  /// Unlike [syncPendingSessions], a transport failure is thrown, so the
  /// caller can report that some sessions were not discarded.
  Future<void> discardPendingSessions() {
    return _inboxWork.run(_transport.discardHandoffs);
  }

  Future<WatchSyncSummary> _runSync() async {
    if (_disposed) {
      return const WatchSyncSummary();
    }

    final paths = await _pendingHandoffs();
    // Nothing pending (which includes every build and platform without a
    // watch transport): stay silent so each app resume does not add empty
    // breadcrumbs to diagnostics and crash reports.
    if (paths == null || paths.isEmpty) {
      return const WatchSyncSummary();
    }
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.watchSyncStarted,
      details: {'pending': paths.length},
    );

    var ingested = 0;
    var duplicates = 0;
    var skipped = 0;
    var deferred = 0;
    var failed = 0;
    // One session is stored before the next is read: the waiting ones together
    // may not fit in memory.
    for (final path in paths) {
      final WatchSessionHandoff? handoff;
      try {
        handoff = await _transport.readHandoff(path);
      } catch (error) {
        _recordFailure(error);
        failed++;
        continue;
      }
      if (handoff == null) {
        deferred++;
        continue;
      }
      final result = await _ingestionService.ingest(handoff);
      switch (result.outcome) {
        case WatchIngestionOutcome.ingested:
          ingested++;
        case WatchIngestionOutcome.duplicate:
          duplicates++;
        case WatchIngestionOutcome.empty:
          skipped++;
        case WatchIngestionOutcome.incomplete:
        case WatchIngestionOutcome.unreadable:
          deferred++;
        case WatchIngestionOutcome.failed:
          failed++;
      }
      if (result.isAcknowledgeable) {
        // A failed acknowledgement is harmless: the handoff is re-delivered and
        // the deterministic id makes the next ingestion a duplicate.
        try {
          await _transport.acknowledgeHandoff(handoff.sessionId);
        } catch (_) {
          // Intentionally ignored; the session is already stored locally.
        }
      }
    }

    final summary = WatchSyncSummary(
      ingested: ingested,
      duplicates: duplicates,
      skipped: skipped,
      deferred: deferred,
      failed: failed,
    );
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.watchSyncFinished,
      details: {
        'ingested': ingested,
        'duplicates': duplicates,
        'skipped': skipped,
        'deferred': deferred,
        'failed': failed,
      },
    );

    final onActivitiesIngested = _onActivitiesIngested;
    if (summary.hasNewActivities && onActivitiesIngested != null) {
      // The upload queue owns its own retries (app resume, connectivity), so a
      // failure here is contained rather than escaping this fire-and-forget
      // call: the sessions are already stored locally.
      try {
        await onActivitiesIngested();
      } catch (error) {
        _recordFailure(error);
      }
    }
    return summary;
  }

  /// Sends the settings the watch apps follow (auto-pause) to the paired
  /// watch. Called at launch and after the user changes them; the watch keeps
  /// the latest value, so a watch out of range catches up when it reconnects.
  ///
  /// Never throws: a failure is recorded as a breadcrumb and the next call
  /// sends the settings again.
  ///
  /// Calls run one at a time, in call order: an earlier read that finished
  /// last would otherwise leave the watch on the settings it replaced, such
  /// as the account a sign-out removed.
  Future<void> publishSettings() => _publishWork.run(_publishSettingsNow);

  Future<void> _publishSettingsNow() async {
    if (_disposed) {
      return;
    }
    try {
      await _transport.publishSettings(await _readSettings());
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.watchSettingsFailed,
        details: {'type': error.runtimeType.toString()},
      );
    }
  }

  void _publishChangedSettings() => unawaited(publishSettings());

  /// Returns `null` when the transport could not be read, so the caller can
  /// leave every handoff queued for the next pass.
  Future<List<String>?> _pendingHandoffs() async {
    try {
      return await _transport.pendingHandoffs();
    } catch (error) {
      _recordFailure(error);
      return null;
    }
  }

  /// Records a sanitized breadcrumb for a contained failure: the error type
  /// only, never coordinates or device identifiers.
  void _recordFailure(Object error) {
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.watchSyncFailed,
      details: {'type': error.runtimeType.toString()},
    );
  }

  void _handleEvent(WatchTransportEvent event) {
    switch (event.type) {
      case WatchTransportEventType.linkStatusChanged:
        final status = event.linkStatus;
        if (status != null) {
          if (status.isReachable) {
            unawaited(syncPendingSessions());
          }
        }
      case WatchTransportEventType.handoffAvailable:
        unawaited(syncPendingSessions());
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    _settingsChanges?.removeListener(_publishChangedSettings);
    await _eventSubscription?.cancel();
    _eventSubscription = null;
    await _transport.dispose();
  }
}
