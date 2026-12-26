import 'dart:ui';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/serial_task_queue.dart';

/// One stored setting that a settings screen shows and changes.
///
/// A change shows at once and is saved behind the changes before it. When the
/// last change cannot be saved, [value] goes back to the last one that was, so
/// a screen never keeps showing a choice that is gone after a restart.
class SavedSetting<T> {
  /// Starts at [initial] until [load] has read the stored value. [onChanged]
  /// runs each time [save] changes [value].
  SavedSetting({
    required T initial,
    required Future<T> Function() read,
    required Future<void> Function(T value) write,
    required VoidCallback onChanged,
  }) : _value = initial,
       _stored = initial,
       _read = read,
       _write = write,
       _onChanged = onChanged;

  final Future<T> Function() _read;
  final Future<void> Function(T value) _write;
  final VoidCallback _onChanged;
  final SerialTaskQueue _writes = SerialTaskQueue();

  T _value;

  /// The last value known to be stored.
  T _stored;

  /// Counts the changes, so an earlier read or save can tell that a newer
  /// change decides the value.
  int _changes = 0;

  /// The value to show.
  T get value => _value;

  /// Reads the stored value, after any save in progress.
  ///
  /// Keeps the current value when the read fails, or when the user made a
  /// change meanwhile. Does not run `onChanged`, so a controller with several
  /// settings can notify once for all of them.
  Future<void> load() async {
    final changes = _changes;
    await _writes.run(() async {});
    final T stored;
    try {
      stored = await _read();
    } catch (_) {
      return;
    }
    if (changes == _changes) {
      _value = stored;
      _stored = stored;
    }
  }

  /// Shows [value] and stores it.
  ///
  /// Returns whether it was stored: `false` when it was already shown, or
  /// when it could not be stored but nothing the user chose is lost, because a
  /// newer change replaced it or the stored value is the same. Otherwise a
  /// failure throws [AppErrorCode.settingSaveFailed].
  Future<bool> save(T value) async {
    if (_value == value) {
      return false;
    }
    _value = value;
    final change = ++_changes;
    _onChanged();
    try {
      await _writes.run(() async {
        await _write(value);
        _stored = value;
      });
      return true;
    } catch (error, stackTrace) {
      if (change != _changes || _value == _stored) {
        return false;
      }
      _value = _stored;
      _onChanged();
      Error.throwWithStackTrace(
        AppException(AppErrorCode.settingSaveFailed, cause: error),
        stackTrace,
      );
    }
  }
}
