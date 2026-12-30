import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/json_parsing.dart';

/// The span one point of a [HealthChartSeries] stands for. The server uses
/// the finest one that keeps a chart to 366 points.
enum HealthChartBucket {
  day,
  week,
  month;

  static HealthChartBucket fromJson(Object? value) =>
      values.where((bucket) => bucket.name == value).firstOrNull ??
      (throw const FormatException('Unknown chart bucket'));
}

/// One value of a chart: a day's, or the average day of a week or a month.
class HealthChartPoint {
  const HealthChartPoint({required this.day, required this.value});

  /// The day, or the first day of the week or month.
  final CalendarDay day;
  final double value;
}

/// A metric over time, oldest first. A day without data has no point.
class HealthChartSeries {
  const HealthChartSeries({required this.bucket, required this.points});

  factory HealthChartSeries.fromJson(Map<String, dynamic> json) {
    return HealthChartSeries(
      bucket: HealthChartBucket.fromJson(json['bucket']),
      points: [
        for (final point in jsonObjects(json['points'], 'points'))
          HealthChartPoint(
            day: jsonRequiredDay(point['date'], 'date'),
            value: jsonRequiredDouble(point['value'], 'value'),
          ),
      ],
    );
  }

  final HealthChartBucket bucket;
  final List<HealthChartPoint> points;

  /// The mean of the points, or `null` without any.
  double? get average => points.isEmpty
      ? null
      : points.fold<double>(0, (sum, point) => sum + point.value) /
            points.length;

  /// The point with the highest value, the latest of equals, or `null`.
  HealthChartPoint? get highest => _pick((a, b) => a.value >= b.value);

  /// The point with the lowest value, the latest of equals, or `null`.
  HealthChartPoint? get lowest => _pick((a, b) => a.value <= b.value);

  HealthChartPoint? _pick(
    bool Function(HealthChartPoint a, HealthChartPoint b) better,
  ) {
    HealthChartPoint? best;
    for (final point in points) {
      if (best == null || better(point, best)) best = point;
    }
    return best;
  }
}
