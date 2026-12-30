import 'package:endurain/core/models/app_exception.dart';

/// How many of its days a running import went through.
typedef HealthMetricImportProgress = ({int done, int total});

/// The import of daily health data of the active profile, for the screens that
/// show it.
class HealthMetricImportStatus {
  const HealthMetricImportStatus({
    this.isSupported = false,
    this.isSetUp = false,
    this.progress,
    this.lastImportAt,
    this.error,
  });

  /// Whether this phone has health data to import and somebody is signed in
  /// to import it for.
  final bool isSupported;

  /// Whether the user chose what to import and was asked for access.
  final bool isSetUp;

  /// How far the running import is, or `null` while none runs.
  final HealthMetricImportProgress? progress;

  /// When an import last finished, or `null` before the first one.
  final DateTime? lastImportAt;

  /// Why the last import did not finish, or `null` when it did.
  final AppException? error;

  bool get isRunning => progress != null;

  HealthMetricImportStatus copyWith({
    HealthMetricImportProgress? Function()? progress,
    DateTime? lastImportAt,
    AppException? Function()? error,
  }) => HealthMetricImportStatus(
    isSupported: isSupported,
    isSetUp: isSetUp,
    progress: progress == null ? this.progress : progress(),
    lastImportAt: lastImportAt ?? this.lastImportAt,
    error: error == null ? this.error : error(),
  );
}
