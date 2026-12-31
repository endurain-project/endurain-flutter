import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/repositories/health_records_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// One night with its stages, which the lists leave out.
class HealthNightController extends SafeNotifier {
  /// `night` and `otherSources` are as a list gave them, shown until the night
  /// has been read whole.
  HealthNightController({
    required this._night,
    required this._otherSources,
    required this._repository,
  });

  final HealthRecordsRepository _repository;

  static const int _notFound = 404;

  SleepRecord _night;
  int _otherSources;
  AppException? _error;
  bool _isLoading = false;

  /// Counts the loads, so only the latest one says what is shown.
  int _generation = 0;

  SleepRecord get night => _night;

  /// How many other sources have a record of the night.
  int get otherSources => _otherSources;

  /// Why the night could not be read whole.
  AppException? get error => _error;
  bool get isLoading => _isLoading;

  /// Whether the night has been deleted.
  bool get isGone => _error?.statusCode == _notFound;

  /// Reads the night whole. Never throws: a failure is told by [error].
  Future<void> load() async {
    if (isDisposed) return;
    final generation = ++_generation;
    _isLoading = true;
    _error = null;
    notify();
    AppException? error;
    try {
      late final SleepRecord night;
      late final HealthDay<HealthRecord>? day;
      await Future.wait([
        _repository.night(_night.id).then((read) => night = read),
        _repository
            .day(HealthMetric.sleep, _night.day)
            .then((read) => day = read),
      ]);
      if (isDisposed || generation != _generation) return;
      _night = night;
      _otherSources = (day?.records ?? const [])
          .where((record) => record.id != night.id)
          .length;
    } catch (caught) {
      error = AppException.from(
        caught,
        fallback: AppErrorCode.healthRecordsLoadFailed,
      );
    }
    if (isDisposed || generation != _generation) return;
    _error = error;
    _isLoading = false;
    notify();
  }
}
