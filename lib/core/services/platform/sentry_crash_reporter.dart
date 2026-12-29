import 'dart:async';

import 'package:endurain/core/diagnostics/crash_reporter.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/utils/diagnostics_redaction.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:sentry/sentry.dart';

/// [CrashReporter] backed by the pure-Dart Sentry SDK.
///
/// Speaks the Sentry protocol, so it can target the managed Endurain
/// diagnostics endpoint or any self-hosted Sentry-compatible backend such as
/// GlitchTip. It lives under `platform/` because it drives the process-global
/// Sentry hub through static calls; the rest of the app depends only on the
/// [CrashReporter] interface, which keeps this untestable seam thin and lets
/// tests inject a fake.
///
/// Privacy: reporting only ever transmits errors the app explicitly forwards.
/// `beforeSend` replaces the text of each error with its codes (see
/// [diagnosticErrorDetails]), PII collection is disabled, and breadcrumbs are
/// dropped, so nothing sensitive leaves the device even though the transport
/// is remote.
class SentryCrashReporter implements CrashReporter {
  SentryCrashReporter();

  String? _activeDsn;

  @override
  bool get isActive => _activeDsn != null && Sentry.isEnabled;

  @override
  Future<bool> start({
    required String dsn,
    String? release,
    String? environment,
  }) async {
    if (!isUsableCrashReportingDsn(dsn)) {
      return false;
    }
    if (_activeDsn == dsn && Sentry.isEnabled) {
      return true;
    }
    if (Sentry.isEnabled) {
      await Sentry.close();
    }
    try {
      await Sentry.init((options) {
        options.dsn = dsn;
        options.release = release;
        options.environment = environment;
        options.attachStacktrace = true;
        // Belt-and-suspenders: we forward only our own errors and scrub them,
        // but make sure the SDK never enriches events with PII on its own.
        options.sendDefaultPii = false;
        options.beforeSend = scrubEvent;
        // Drop SDK-generated breadcrumbs entirely; the local diagnostics
        // recorder is the breadcrumb trail, and remote reporting is limited to
        // scrubbed error events by design.
        options.beforeBreadcrumb = (breadcrumb, hint) => null;
      });
      _activeDsn = dsn;
      return true;
    } catch (_) {
      _activeDsn = null;
      return false;
    }
  }

  @override
  Future<void> stop() async {
    _activeDsn = null;
    if (Sentry.isEnabled) {
      await Sentry.close();
    }
  }

  @override
  Future<void> capture(
    Object error,
    StackTrace stackTrace, {
    String? source,
  }) async {
    if (!isActive) {
      return;
    }
    try {
      await Sentry.captureException(
        error,
        stackTrace: stackTrace,
        withScope: (scope) async {
          if (source != null) {
            await scope.setTag('source', source);
          }
        },
      );
    } catch (_) {
      // Reporting must never surface its own transport failures to the app.
    }
  }

  /// Leaves in the event only what the local diagnostics report would store.
  ///
  /// An exception keeps its type and stack trace, and its value, which the SDK
  /// fills with the error's text, becomes the error's codes. Messages, request
  /// data, user, extras and non-allow-listed contexts are dropped outright;
  /// tags are redacted.
  @visibleForTesting
  FutureOr<SentryEvent?> scrubEvent(SentryEvent event, Hint hint) {
    for (final exception in event.exceptions ?? const <SentryException>[]) {
      final error = exception.throwable as Object?;
      exception.value = error == null ? null : _errorCodes(error);
    }
    event.message = null;
    event.request = null;
    event.user = null;
    // ignore: deprecated_member_use
    event.extra = null;
    event.breadcrumbs = null;
    event.contexts.removeWhere((key, _) => !_allowedContexts.contains(key));
    event.tags = {
      for (final entry in (event.tags ?? const <String, String>{}).entries)
        entry.key: redactDiagnosticText(entry.value, maxLength: 200),
    };
    return event;
  }

  /// The codes of [error] as `code: x, status: 403`, or null when it has none.
  /// The type is left out: the event carries it separately.
  static String? _errorCodes(Object error) {
    final codes = diagnosticErrorDetails(error)..remove('type');
    if (codes.isEmpty) {
      return null;
    }
    return redactDiagnosticText(
      codes.entries.map((entry) => '${entry.key}: ${entry.value}').join(', '),
    );
  }

  static const _allowedContexts = {'device', 'os', 'app', 'runtimes'};
}
