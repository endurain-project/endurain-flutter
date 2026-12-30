import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';

/// Thrown where an import that was stopped was waiting for the server.
class HealthMetricImportCancelled implements Exception {
  const HealthMetricImportCancelled();
}

/// Tells whoever works for an import that it was stopped.
class HealthMetricCancellation {
  final Completer<void> _cancelled = Completer<void>();

  bool get isCancelled => _cancelled.isCompleted;

  void cancel() {
    if (!isCancelled) _cancelled.complete();
  }

  /// Waits for [wait], or throws [HealthMetricImportCancelled] as soon as the
  /// import is stopped.
  Future<void> during(Future<void> wait) async {
    await Future.any([wait, _cancelled.future]);
    if (isCancelled) throw const HealthMetricImportCancelled();
  }
}

/// An import in progress, for the profile it started with, and how it went so
/// far.
class HealthMetricImportRun {
  HealthMetricImportRun(this.profile, this.kinds);

  final ConnectionProfile profile;
  final Set<HealthMetricKind> kinds;
  final HealthMetricCancellation cancellation = HealthMetricCancellation();
  int sent = 0;
  int refused = 0;
  bool changedServer = false;
  DateTime? finishedAt;
  AppException? error;

  bool get isCancelled => cancellation.isCancelled;

  /// Counts and the failure, never values.
  Map<String, Object?> get diagnosticDetails => {
    'sent': sent,
    'refused': refused,
    'cancelled': isCancelled,
    if (error case final error?) ...diagnosticErrorDetails(error),
  };
}
