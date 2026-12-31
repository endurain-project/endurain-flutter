import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/models/health_targets.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// The user's targets while they change one.
class HealthTargetController extends SafeNotifier {
  HealthTargetController({required this._repositories});

  final HealthRepositories _repositories;

  HealthTargets? _targets;
  AppException? _error;

  /// The targets, or `null` before they were read.
  HealthTargets? get targets => _targets;

  /// Why the targets could not be read.
  AppException? get error => _error;

  /// Reads the targets. Never throws: a failure is told by [error].
  Future<void> load() async {
    if (isDisposed) return;
    _error = null;
    notify();
    HealthTargets? targets;
    AppException? error;
    try {
      targets = await _repositories.records.targets();
    } catch (caught) {
      error = AppException.from(
        caught,
        fallback: AppErrorCode.healthRecordsLoadFailed,
      );
    }
    if (isDisposed) return;
    _targets = targets ?? _targets;
    _error = error;
    notify();
  }

  /// Changes the [changes]; a `null` removes the target. Throws when the
  /// server refuses it, after reading the targets again when they were changed
  /// since.
  Future<void> save(Map<String, Object?> changes) async {
    final targets = _targets;
    if (targets == null) return;
    try {
      await _repositories.log.updateTargets(targets, changes);
    } on AppException catch (error) {
      if (error.code == AppErrorCode.healthEntryChanged) await load();
      rethrow;
    }
  }
}
