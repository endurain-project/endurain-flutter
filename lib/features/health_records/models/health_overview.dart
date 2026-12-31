import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_chart_series.dart';
import 'package:endurain/features/health_records/models/health_dashboard.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';

/// What the Health tab opens with: today and where each metric is heading.
class HealthOverview {
  const HealthOverview({
    required this.dashboard,
    required this.today,
    required this.trends,
    required this.recoveryMetrics,
    required this.isEmpty,
    this.latestFast,
  });

  final HealthDashboard dashboard;

  /// The day the values belong to.
  final CalendarDay today;

  /// The last days of a metric, for those with a line on their card.
  final Map<HealthMetric, HealthChartSeries> trends;

  /// The recovery metrics that ever had a value, in the order to show them.
  final List<HealthMetric> recoveryMetrics;

  /// Whether the user has no health data at all.
  final bool isEmpty;

  /// The fast in progress, or else the one before it. A [FastingSession],
  /// which has a target of its own, unless the fasts could not be read.
  final FastingSummary? latestFast;
}
