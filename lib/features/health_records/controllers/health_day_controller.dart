import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/models/health_data_source.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// Every source's record of one day, and the user's own entry among them,
/// which they can add, change and delete.
class HealthDayController extends SafeNotifier {
  /// `day` is the day to start with; today without one.
  HealthDayController({
    required this.metric,
    required this._repositories,
    CalendarDay? day,
    this._now = DateTime.now,
  }) : _day = day ?? CalendarDay.ofLocal(_now());

  final HealthMetric metric;
  final HealthRepositories _repositories;
  final DateTime Function() _now;

  CalendarDay _day;
  List<HealthRecord> _records = const [];
  Map<String, HealthDataSource> _sourcesById = const {};
  int? _detailDays;
  bool _isLoaded = false;
  AppException? _error;

  /// Counts the loads, so only the latest one says what is shown.
  int _generation = 0;

  CalendarDay get day => _day;

  /// Today, where the phone is.
  CalendarDay get today => CalendarDay.ofLocal(_now());

  /// The first day the server shows, or `null` when it shows them all.
  CalendarDay? get firstDay => switch (_detailDays) {
    final days? => today.addDays(-days),
    null => null,
  };

  /// The records of the day, the one Endurain uses first.
  List<HealthRecord> get records => _records;

  /// Whether [records] are those of [day].
  bool get isLoaded => _isLoaded;

  /// Why the day could not be read.
  AppException? get error => _error;

  /// The one the user entered, or `null`.
  HealthRecord? get ownEntry =>
      _records.where((record) => record.isOwnEntry).firstOrNull;

  /// The source with [id], or `null` when it is not known.
  HealthDataSource? source(String id) => _sourcesById[id];

  /// Shows [day] instead.
  Future<void> setDay(CalendarDay day) async {
    if (day == _day) return;
    _day = day;
    _records = const [];
    _isLoaded = false;
    await load();
  }

  /// Reads the day. Never throws: a failure is told by [error].
  Future<void> load() async {
    if (isDisposed) return;
    final generation = ++_generation;
    _error = null;
    notify();
    AppException? error;
    try {
      late final HealthDay<HealthRecord>? read;
      late final List<HealthDataSource> sources;
      late final int? detailDays;
      await Future.wait([
        _repositories.records.day(metric, _day).then((day) => read = day),
        _repositories.sources.sources().then((read) => sources = read),
        _repositories.records.detailDays().then((days) => detailDays = days),
      ]);
      if (isDisposed || generation != _generation) return;
      _records = read?.records ?? const [];
      _sourcesById = {for (final source in sources) source.id: source};
      _detailDays = detailDays;
      _isLoaded = true;
    } catch (caught) {
      error = AppException.from(
        caught,
        fallback: AppErrorCode.healthRecordsLoadFailed,
      );
    }
    if (isDisposed || generation != _generation) return;
    _error = error;
    notify();
  }

  /// Saves [values] as the user's own entry of the day: a new one, or a change
  /// of the one there is.
  ///
  /// Throws when the server refuses it. When that is because the day looks
  /// different there by now, the day is read again first, so that saving once
  /// more changes what is really there.
  Future<void> save(Map<String, Object?> values) => _reloadingWhenChanged(() {
    final own = ownEntry;
    return own == null
        ? _repositories.log.create(metric, {'date': '$_day', ...values})
        : _repositories.log.update(metric, own, values);
  });

  /// Deletes [record] and reads the day again. Throws like [save].
  Future<void> delete(HealthRecord record) async {
    await _reloadingWhenChanged(() => _repositories.log.delete(metric, record));
    await load();
  }

  Future<void> _reloadingWhenChanged(Future<void> Function() write) async {
    try {
      await write();
    } on AppException catch (error) {
      if (error.code == AppErrorCode.healthEntryChanged ||
          error.code == AppErrorCode.healthEntryExists) {
        await load();
      }
      rethrow;
    }
  }
}
