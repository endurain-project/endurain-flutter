import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_import_status.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/models/health_metric_span.dart';
import 'package:endurain/features/health/services/health_metric_import_service.dart';
import 'package:flutter/foundation.dart';

/// Stands in for the import in controller and screen tests, which set what it
/// finds and how it goes.
class FakeHealthMetricImportService implements HealthMetricImportService {
  @override
  final ValueNotifier<HealthMetricImportStatus> status = ValueNotifier(
    const HealthMetricImportStatus(isSupported: true, isSetUp: true),
  );

  @override
  String get storeName => 'Apple Health';

  final CalendarDay today = CalendarDay.ofLocal(DateTime.now());

  /// What the server does not have yet, newest day first.
  List<HealthMetricRecord> available = [];
  HealthMetricLimit limit = HealthMetricLimit.none;

  /// How many days one [preview] reads.
  int previewDays = 30;

  /// Thrown by [preview] when set.
  AppException? previewError;

  /// Awaited by every [preview] before it answers.
  Future<void> Function()? beforePreview;

  /// Thrown by [setUp] when set.
  AppException? setUpError;

  /// Runs while [setUp] asks for access.
  void Function()? duringSetUp;

  final previewedKinds = <Set<HealthMetricKind>>[];
  final previewedRanges = <HealthMetricRange>[];
  final retried = <HealthMetricKey>[];
  int setUpCount = 0;
  int importCount = 0;
  int cancelCount = 0;

  @override
  Future<void> refreshStatus() async {}

  @override
  Future<void> setUp() async {
    setUpCount++;
    if (setUpError case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    duringSetUp?.call();
    set(isSetUp: true);
  }

  @override
  Future<HealthMetricSpan> span({
    required HealthMetricRange range,
    required Set<HealthMetricKind> kinds,
  }) async {
    previewedRanges.add(range);
    return (first: range.firstDay(today)!, last: today, limit: limit);
  }

  @override
  Future<HealthMetricPreview> preview(
    HealthMetricSpan span, {
    required Set<HealthMetricKind> kinds,
    HealthMetricPreview? previous,
  }) async {
    previewedKinds.add(kinds);
    await beforePreview?.call();
    if (previewError case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    final last = previous?.first.addDays(-1) ?? span.last;
    final first = last.addDays(1 - previewDays);
    return HealthMetricPreview(
      span: span,
      first: first,
      records: [
        for (final record in available)
          if (!record.day.isBefore(first) && kinds.contains(record.kind))
            record,
      ],
    );
  }

  @override
  Future<void> importRange() async {
    importCount++;
    progress(0, 30);
  }

  @override
  void cancelImport() => cancelCount++;

  @override
  Future<void> retry(HealthMetricKey key) async => retried.add(key);

  /// Lets an import run, [done] of [total] days in.
  void progress(int done, int total) => status.value = status.value.copyWith(
    progress: () => (done: done, total: total),
    error: () => null,
  );

  /// Ends the running import, with [error] when it failed.
  void finish({AppException? error, DateTime? at}) => status.value = status
      .value
      .copyWith(progress: () => null, lastImportAt: at, error: () => error);

  void set({
    bool isSetUp = true,
    AppException? error,
    DateTime? lastImportAt,
  }) => status.value = HealthMetricImportStatus(
    isSupported: true,
    isSetUp: isSetUp,
    error: error,
    lastImportAt: lastImportAt,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
