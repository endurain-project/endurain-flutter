import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/models/health_chart_series.dart';
import 'package:endurain/features/health_records/models/health_data_source.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_page.dart';
import 'package:endurain/features/health_records/models/health_range.dart';
import 'package:endurain/features/health_records/models/health_targets.dart';
import 'package:endurain/features/health_records/repositories/health_records_repository.dart';
import 'package:endurain/features/health_records/repositories/health_sources_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// Reads one page of what a metric's list shows, from the day `from` on.
typedef HealthPageReader<T> = Future<HealthPage<T>> Function({
  CalendarDay? from,
  int page,
});

/// One metric over a range the user picks: its chart and its list, whose
/// entries are [T] (days, or bowel movements).
class HealthMetricController<T> extends SafeNotifier {
  HealthMetricController({
    required this.metric,
    required this._repository,
    required this._sources,
    required this._readPage,
    this._now = DateTime.now,
  }) : _range = metric == HealthMetric.weight
           ? HealthRange.month
           : HealthRange.week;

  final HealthMetric metric;
  final HealthRecordsRepository _repository;
  final HealthSourcesRepository _sources;
  final HealthPageReader<T> _readPage;
  final DateTime Function() _now;

  HealthRange _range;
  HealthChartSeries? _series;
  HealthTargets? _targets;
  List<T> _entries = const [];
  int? _nextPage;
  Map<String, HealthDataSource> _sourcesById = const {};
  int? _detailDays;
  AppException? _error;
  bool _isLoading = false;
  bool _isLoadingMore = false;

  /// Counts the loads, so only the latest one says what is shown.
  int _generation = 0;

  HealthRange get range => _range;

  /// Today, where the phone is.
  CalendarDay get today => CalendarDay.ofLocal(_now());

  /// The first day of the range, or `null` when it has none.
  CalendarDay? get firstDay => _range.startFrom(today);

  /// The chart of the range, or `null` before it was read.
  HealthChartSeries? get series => _series;

  /// The user's targets, or `null` before they were read.
  HealthTargets? get targets => _targets;

  /// The list of the range so far, newest first.
  List<T> get entries => _entries;
  bool get hasMore => _nextPage != null;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;

  /// Why the last load failed. What was read before it is still there.
  AppException? get error => _error;

  /// The source with [id], or `null` when it is not known.
  HealthDataSource? source(String id) => _sourcesById[id];

  /// How many days before today the server shows, when that cuts the range
  /// short; otherwise `null`.
  int? get limitedToDays {
    final served = _detailDays;
    final asked = _range.days;
    return served != null && (asked == null || asked > served + 1)
        ? served
        : null;
  }

  /// Shows [range] instead.
  Future<void> setRange(HealthRange range) async {
    if (range == _range) return;
    _range = range;
    // Another range's values under this one's label would be wrong.
    _series = null;
    _entries = const [];
    _nextPage = null;
    await load();
  }

  /// Reads everything again. Never throws: a failure is told by [error].
  Future<void> load() async {
    if (isDisposed) return;
    final generation = ++_generation;
    _isLoading = true;
    _isLoadingMore = false;
    notify();
    final from = firstDay;
    AppException? error;
    try {
      late final HealthChartSeries series;
      late final HealthTargets targets;
      late final HealthPage<T> page;
      late final List<HealthDataSource> sources;
      late final int? detailDays;
      await Future.wait([
        _repository.chart(metric, from: from).then((read) => series = read),
        _repository.targets().then((read) => targets = read),
        _readPage(from: from, page: 1).then((read) => page = read),
        _sources.sources().then((read) => sources = read),
        _repository.detailDays().then((read) => detailDays = read),
      ]);
      if (isDisposed || generation != _generation) return;
      _series = series;
      _targets = targets;
      _entries = page.items;
      _nextPage = page.next;
      _sourcesById = {for (final source in sources) source.id: source};
      _detailDays = detailDays;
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

  /// Adds the next page to [entries]. Throws when it cannot be read.
  Future<void> loadMore() async {
    final page = _nextPage;
    if (page == null || _isLoading || _isLoadingMore) return;
    final generation = _generation;
    _isLoadingMore = true;
    notify();
    try {
      final result = await _readPage(from: firstDay, page: page);
      if (isDisposed || generation != _generation) return;
      _entries = [..._entries, ...result.items];
      _nextPage = result.next;
    } finally {
      if (!isDisposed && generation == _generation) {
        _isLoadingMore = false;
        notify();
      }
    }
  }
}
