import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/models/health_data_source.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_source_order.dart';
import 'package:endurain/features/health_records/repositories/health_sources_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// The user's sources, and their order for one metric at a time.
class HealthSourcesController extends SafeNotifier {
  HealthSourcesController({
    required this._repository,
    this._metric = HealthMetric.steps,
  });

  /// The metrics that have an order.
  static const List<HealthMetric> metrics = [
    HealthMetric.steps,
    HealthMetric.weight,
    HealthMetric.water,
    HealthMetric.sleep,
  ];

  final HealthSourcesRepository _repository;

  HealthMetric _metric;
  List<HealthDataSource>? _sources;
  HealthSourceOrder? _order;
  List<HealthDataSource> _ordered = const [];
  bool _hasUnsavedOrder = false;
  AppException? _error;

  /// Counts the loads, so only the latest one says what is shown.
  int _generation = 0;

  HealthMetric get metric => _metric;

  /// The sources, oldest first, or `null` before they were read.
  List<HealthDataSource>? get sources => _sources;

  /// The sources as the user has put them in order for [metric], saved or not.
  /// Empty before they were read.
  List<HealthDataSource> get ordered => _ordered;

  /// Whether [ordered] differs from what the server has.
  bool get hasUnsavedOrder => _hasUnsavedOrder;

  /// Why the last load failed.
  AppException? get error => _error;

  /// Shows the order of [metric] instead.
  Future<void> setMetric(HealthMetric metric) async {
    if (metric == _metric) return;
    _metric = metric;
    _order = null;
    _ordered = const [];
    _hasUnsavedOrder = false;
    await load();
  }

  /// Reads everything again. An order that is not saved stays unless the
  /// server has another one by now. Never throws: a failure is told by [error].
  Future<void> load() async {
    if (isDisposed) return;
    final generation = ++_generation;
    _error = null;
    notify();
    AppException? error;
    try {
      late final List<HealthDataSource> sources;
      late final HealthSourceOrder order;
      await Future.wait([
        _repository.sources().then((read) => sources = read),
        _repository.order(_metric).then((read) => order = read),
      ]);
      if (isDisposed || generation != _generation) return;
      final previous = _order;
      _sources = sources;
      _order = order;
      _hasUnsavedOrder &= order.version == previous?.version;
      _ordered = _hasUnsavedOrder
          ? HealthSourceOrder(
              version: order.version,
              sourceIds: [for (final source in _ordered) source.id],
            ).applyTo(sources)
          : order.applyTo(sources);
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

  /// Moves the source at [from] to the place [to] of the list without it.
  void move(int from, int to) {
    if (from == to) return;
    final ordered = [..._ordered];
    ordered.insert(to, ordered.removeAt(from));
    _ordered = ordered;
    _hasUnsavedOrder = true;
    notify();
  }

  /// Saves [ordered]. Throws when the server refuses it, after reading the
  /// order again when it was changed since.
  Future<void> saveOrder() async {
    final order = _order;
    if (order == null) return;
    await _reloadingWhenChanged(
      () => _repository.saveOrder(_metric, order, _ordered),
    );
    if (isDisposed) return;
    _hasUnsavedOrder = false;
    await load();
  }

  /// Gives the source with [id] a [name], or its own one back when that is
  /// empty. Throws like [saveOrder].
  Future<void> rename(String id, String name) async {
    final source = _sources?.where((source) => source.id == id).firstOrNull;
    if (source == null) return;
    final trimmed = name.trim();
    await _reloadingWhenChanged(
      () => _repository.rename(source, trimmed.isEmpty ? null : trimmed),
    );
    if (isDisposed) return;
    try {
      final sources = await _repository.sources();
      if (isDisposed) return;
      final byId = {for (final source in sources) source.id: source};
      _sources = sources;
      // An order the user has not saved yet stays.
      _ordered = [for (final source in _ordered) ?byId[source.id]];
    } on AppException catch (error) {
      if (isDisposed) return;
      _error = error;
    }
    notify();
  }

  Future<void> _reloadingWhenChanged(Future<void> Function() write) async {
    try {
      await write();
    } on AppException catch (error) {
      if (error.code == AppErrorCode.healthEntryChanged) await load();
      rethrow;
    }
  }
}
