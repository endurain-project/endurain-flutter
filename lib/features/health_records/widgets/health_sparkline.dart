import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/models/health_chart_series.dart';
import 'package:endurain/features/health_records/widgets/health_chart_data.dart';
import 'package:endurain/features/health_records/widgets/health_chart_painter.dart';
import 'package:material_ui/material_ui.dart';

/// The small line on a card: where a metric is heading. A day without data
/// leaves a gap, unless [joinsGaps].
class HealthSparkline extends StatelessWidget {
  const HealthSparkline({
    super.key,
    required this.series,
    required this.first,
    required this.last,
    required this.label,
    this.joinsGaps = false,
  });

  static const double _height = 36;

  final HealthChartSeries series;
  final CalendarDay first;
  final CalendarDay last;

  /// What a screen reader says.
  final String label;
  final bool joinsGaps;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      image: true,
      child: CustomPaint(
        size: const Size(double.infinity, _height),
        painter: _SparklinePainter(
          points: series.points,
          slots: HealthChartSlots.of(series, first: first, last: last),
          joinsGaps: joinsGaps,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.points,
    required this.slots,
    required this.joinsGaps,
    required this.color,
  });

  static const double _lineWidth = 2;
  static const double _dotRadius = 3.5;

  final List<HealthChartPoint> points;
  final HealthChartSlots slots;
  final bool joinsGaps;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final values = [for (final point in points) point.value];
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    // The dot at the end stays inside.
    final area = (Offset.zero & size).deflate(_dotRadius);
    Offset offsetOf(HealthChartPoint point) => Offset(
      slots.count == 1
          ? area.center.dx
          : area.left +
                area.width * slots.indexOf(point.day) / (slots.count - 1),
      high == low
          ? area.center.dy
          : area.bottom - area.height * (point.value - low) / (high - low),
    );

    final fill = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..strokeWidth = _lineWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final run in healthChartRuns(points, slots, joinsGaps)) {
      final offsets = [for (final point in run) offsetOf(point)];
      if (offsets.length == 1) {
        canvas.drawCircle(offsets.single, _lineWidth / 2, fill);
      } else {
        canvas.drawPath(Path()..addPolygon(offsets, false), line);
      }
    }
    canvas.drawCircle(offsetOf(points.last), _dotRadius, fill);
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) =>
      !identical(oldDelegate.points, points) ||
      oldDelegate.color != color ||
      oldDelegate.slots.count != slots.count;
}
