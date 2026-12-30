import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/models/health_entry.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/repositories/health_log_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// One entry of those a day may have several of, a fast or a bowel movement,
/// while the user logs or changes it.
class HealthEntryController<T extends HealthEntry> extends SafeNotifier {
  /// `entry` is the one to change, or `null` for a new one. `read` reads it
  /// again by its id.
  HealthEntryController({
    required this._metric,
    required this._log,
    required this._entry,
    required this._read,
  });

  final HealthMetric _metric;
  final HealthLogRepository _log;
  final Future<T> Function(String id) _read;

  T? _entry;

  /// The entry as the server had it last, or `null` for a new one.
  T? get entry => _entry;

  /// Logs [values], or changes them in the entry there is.
  ///
  /// Throws when the server refuses it. When that is because the entry was
  /// changed since, it is read again first, so that saving once more changes
  /// the newest version.
  Future<void> save(Map<String, Object?> values) {
    final entry = _entry;
    return entry == null
        ? _log.create(_metric, values)
        : _rereadingWhenChanged(
            entry,
            () => _log.update(_metric, entry, values),
          );
  }

  /// Deletes the entry. Throws like [save].
  Future<void> delete() async {
    final entry = _entry;
    if (entry == null) return;
    await _rereadingWhenChanged(entry, () => _log.delete(_metric, entry));
  }

  Future<void> _rereadingWhenChanged(
    T entry,
    Future<void> Function() write,
  ) async {
    try {
      await write();
    } on AppException catch (error) {
      if (error.code != AppErrorCode.healthEntryChanged) rethrow;
      if (isDisposed) rethrow;
      try {
        final read = await _read(entry.id);
        if (!isDisposed) _entry = read;
        notify();
      } on AppException {
        // It is gone, or cannot be read. The refusal says what matters.
      }
      rethrow;
    }
  }
}
