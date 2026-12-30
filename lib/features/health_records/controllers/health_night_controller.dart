import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// One night with its stages, which the lists leave out.
class HealthNightController extends SafeNotifier {
  /// `night` is the night as a list gave it, shown until `readNight` has read
  /// it whole.
  HealthNightController({required this._night, required this._readNight});

  final Future<SleepRecord> Function(String id) _readNight;

  static const int _notFound = 404;

  SleepRecord _night;
  AppException? _error;
  bool _isLoading = false;

  SleepRecord get night => _night;

  /// Why the night could not be read whole.
  AppException? get error => _error;
  bool get isLoading => _isLoading;

  /// Whether the night has been deleted.
  bool get isGone => _error?.statusCode == _notFound;

  /// Reads the night whole. Never throws: a failure is told by [error].
  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notify();
    try {
      _night = await _readNight(_night.id);
    } catch (caught) {
      _error = AppException.from(
        caught,
        fallback: AppErrorCode.healthRecordsLoadFailed,
      );
    }
    _isLoading = false;
    notify();
  }
}
