import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_chart_series.dart';
import 'package:endurain/features/health_records/models/health_dashboard.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_overview.dart';
import 'package:endurain/features/health_records/models/health_range.dart';
import 'package:endurain/features/health_records/repositories/health_records_repository.dart';

/// Puts together what the Health tab opens with.
class HealthOverviewService {
  const HealthOverviewService({
    required this._repository,
    this._now = DateTime.now,
  });

  final HealthRecordsRepository _repository;
  final DateTime Function() _now;

  /// The metrics a watch or a ring measures, which many people have no
  /// device for.
  static const List<HealthMetric> _recovery = [
    HealthMetric.sleep,
    HealthMetric.restingHeartRate,
    HealthMetric.overnightHrv,
  ];

  /// Reads today's values, then the short trends the cards draw.
  ///
  /// Throws when today's values cannot be read. A trend that cannot be read
  /// is only left out, since its card is complete without it.
  Future<HealthOverview> load() async {
    final dashboard = await _repository.dashboard();
    final today = dashboard.day ?? CalendarDay.ofLocal(_now());
    final targets = dashboard.targets;

    final (trendList, activeFast) = await (
      Future.wait([
        for (final metric in _recovery) _trend(metric, HealthRange.week, today),
        // Few people weigh themselves every day.
        _trend(HealthMetric.weight, HealthRange.month, today),
        // With a target these cards show the progress towards it instead.
        if (targets?.steps == null)
          _trend(HealthMetric.steps, HealthRange.week, today),
        if (targets?.waterMl == null)
          _trend(HealthMetric.water, HealthRange.week, today),
      ]),
      dashboard.fasting?.isInProgress ?? false
          ? _orNull(_repository.activeFast)
          : Future<FastingSession?>.value(),
    ).wait;
    final trends = {for (final (metric, series) in trendList) metric: ?series};

    final history = await _history(dashboard, trends);
    return HealthOverview(
      dashboard: dashboard,
      today: today,
      trends: trends,
      activeFast: activeFast,
      recoveryMetrics: [
        for (final metric in _recovery)
          if (history.contains(metric)) metric,
      ],
      isEmpty: dashboard.isEmpty && history.isEmpty,
    );
  }

  Future<(HealthMetric, HealthChartSeries?)> _trend(
    HealthMetric metric,
    HealthRange range,
    CalendarDay today,
  ) async => (
    metric,
    await _orNull(
      () => _repository.chart(metric, from: range.startFrom(today)),
    ),
  );

  /// The metrics that have ever had a value. The recovery ones are always
  /// told; the others only while nothing else has a value, which is when it
  /// matters whether the user is new. Whatever cannot be read counts as
  /// having data, so a passing failure never hides a card.
  Future<Set<HealthMetric>> _history(
    HealthDashboard dashboard,
    Map<HealthMetric, HealthChartSeries> trends,
  ) async {
    bool hasRecentData(HealthMetric metric) =>
        (trends[metric]?.points.isNotEmpty ?? false) ||
        switch (metric) {
          HealthMetric.sleep => dashboard.sleepSeconds != null,
          HealthMetric.restingHeartRate => dashboard.restingHeartRate != null,
          HealthMetric.overnightHrv => dashboard.overnightHrvMs != null,
          _ => false,
        };

    final found = {
      for (final metric in trends.keys)
        if (hasRecentData(metric)) metric,
      for (final metric in _recovery)
        if (hasRecentData(metric)) metric,
    };
    final unsure = [
      for (final metric in _recovery)
        if (!found.contains(metric)) metric,
      if (dashboard.isEmpty && found.isEmpty) ...[
        HealthMetric.weight,
        HealthMetric.steps,
        HealthMetric.water,
        HealthMetric.bowelMovements,
      ],
    ];
    final answers = await Future.wait([
      for (final metric in unsure) _orNull(() => _count(metric)),
    ]);
    return {
      ...found,
      for (final (index, metric) in unsure.indexed)
        if (answers[index] != 0) metric,
    };
  }

  Future<int> _count(HealthMetric metric) async =>
      metric == HealthMetric.bowelMovements
      ? (await _repository.bowelMovements(pageSize: 1)).total
      : (await _repository.days(metric, pageSize: 1)).total;

  static Future<T?> _orNull<T>(Future<T?> Function() read) async {
    try {
      return await read();
    } on AppException {
      return null;
    }
  }
}
