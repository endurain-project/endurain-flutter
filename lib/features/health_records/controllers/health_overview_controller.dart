import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/models/health_overview.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:flutter/foundation.dart';

/// What the Health tab shows. Nothing is kept on the phone: the values live as
/// long as the tab.
class HealthOverviewController extends SafeNotifier {
  /// `loadOverview` reads everything once. `connectionChanges` fires when
  /// another account may be signed in.
  HealthOverviewController({
    required this._loadOverview,
    required this._connectionChanges,
  }) {
    _connectionChanges.addListener(_forget);
  }

  final Future<HealthOverview> Function() _loadOverview;
  final Listenable _connectionChanges;

  HealthOverview? _overview;
  AppException? _error;
  bool _isLoading = false;

  /// Counts the loads and the changes of account, so only the latest load
  /// says what is shown.
  int _generation = 0;

  /// The latest values read, or `null` before the first ones.
  HealthOverview? get overview => _overview;

  /// Why the last load failed. [overview] then still has the values before it.
  AppException? get error => _error;
  bool get isLoading => _isLoading;

  /// Reads everything again. Never throws: a failure is told by [error].
  Future<void> load() async {
    if (isDisposed) return;
    final generation = ++_generation;
    _isLoading = true;
    notify();
    HealthOverview? overview;
    AppException? error;
    try {
      overview = await _loadOverview();
    } catch (caught) {
      error = AppException.from(
        caught,
        fallback: AppErrorCode.healthRecordsLoadFailed,
      );
    }
    if (isDisposed || generation != _generation) return;
    _overview = overview ?? _overview;
    _error = error;
    _isLoading = false;
    notify();
  }

  /// Drops the values of the account that may be gone.
  void _forget() {
    _generation++;
    _overview = null;
    _error = null;
    _isLoading = false;
    notify();
  }

  @override
  void dispose() {
    _connectionChanges.removeListener(_forget);
    super.dispose();
  }
}
