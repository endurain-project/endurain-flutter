import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_page.dart';
import 'package:endurain/features/health_records/models/health_targets.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// The user's fasts: the one in progress, what they add up to, and the list.
class FastingController extends SafeNotifier {
  FastingController({required this._repositories, this._now = DateTime.now});

  final HealthRepositories _repositories;
  final DateTime Function() _now;

  FastingSession? _active;
  FastingStats? _stats;
  HealthTargets? _targets;
  List<FastingSession> _sessions = const [];
  int? _nextPage;
  AppException? _error;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isEnding = false;

  /// Counts the loads, so only the latest one says what is shown.
  int _generation = 0;

  /// The fast in progress, or `null`.
  FastingSession? get active => _active;

  /// What the fasts add up to, or `null` before it was read.
  FastingStats? get stats => _stats;

  /// The user's targets, or `null` before they were read.
  HealthTargets? get targets => _targets;

  /// The fasts so far, newest first, with the one in progress.
  List<FastingSession> get sessions => _sessions;
  bool get hasMore => _nextPage != null;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;

  /// Whether the fast in progress is being ended.
  bool get isEnding => _isEnding;

  /// Why the last load failed. What was read before it is still there.
  AppException? get error => _error;

  /// Reads everything again. Never throws: a failure is told by [error].
  Future<void> load() async {
    if (isDisposed) return;
    final generation = ++_generation;
    _isLoading = true;
    _isLoadingMore = false;
    notify();
    AppException? error;
    try {
      late final FastingSession? active;
      late final FastingStats stats;
      late final HealthTargets targets;
      late final HealthPage<FastingSession> page;
      await Future.wait([
        _repositories.records.activeFast().then((read) => active = read),
        _repositories.records.fastingStats().then((read) => stats = read),
        _repositories.records.targets().then((read) => targets = read),
        _repositories.records.fasts().then((read) => page = read),
      ]);
      if (isDisposed || generation != _generation) return;
      _active = active;
      _stats = stats;
      _targets = targets;
      _sessions = page.items;
      _nextPage = page.next;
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

  /// Ends [fast], which was in progress, now and with [status]. Throws when the
  /// server refuses it, after reading everything again when the fast was
  /// changed since.
  Future<void> end(FastingSession fast, FastingStatus status) async {
    if (_isEnding) return;
    _isEnding = true;
    notify();
    try {
      await _repositories.log.endFast(fast, status, endedAt: _now());
      // What it became is read again after every change.
      if (isDisposed) return;
      if (_active?.id == fast.id) _active = null;
      _sessions = [
        for (final session in _sessions)
          if (session.id != fast.id) session,
      ];
    } on AppException catch (error) {
      if (error.code == AppErrorCode.healthEntryChanged) await load();
      rethrow;
    } finally {
      _isEnding = false;
      notify();
    }
  }

  /// Adds the next page to [sessions]. Throws when it cannot be read.
  Future<void> loadMore() async {
    final page = _nextPage;
    if (page == null || _isLoading || _isLoadingMore) return;
    final generation = _generation;
    _isLoadingMore = true;
    notify();
    try {
      final result = await _repositories.records.fasts(page: page);
      if (isDisposed || generation != _generation) return;
      _sessions = [..._sessions, ...result.items];
      _nextPage = result.next;
    } finally {
      if (!isDisposed && generation == _generation) {
        _isLoadingMore = false;
        notify();
      }
    }
  }
}
