import 'dart:math' as math;

/// The horizontal lines of a chart: round numbers around the values.
class HealthChartScale {
  const HealthChartScale._(this.min, this.max, this.step);

  /// Fits [values]. A chart of bars starts at zero, since a bar's length is
  /// its value; a line may start anywhere. No two lines are closer than
  /// [smallestStep].
  factory HealthChartScale.fit(
    Iterable<double> values, {
    required bool fromZero,
    double smallestStep = 1,
  }) {
    var low = fromZero ? 0.0 : double.infinity;
    var high = fromZero ? 0.0 : double.negativeInfinity;
    for (final value in values) {
      low = math.min(low, value);
      high = math.max(high, value);
    }
    if (!low.isFinite || !high.isFinite) {
      return const HealthChartScale._(0, 1, 1);
    }
    // One value, or several alike, need room around them.
    if (high - low < smallestStep) {
      high += smallestStep;
      if (!fromZero) low -= smallestStep;
    }
    final step = math.max(smallestStep, _roundStep((high - low) / _intervals));
    return HealthChartScale._(
      (low / step).floorToDouble() * step,
      (high / step).ceilToDouble() * step,
      step,
    );
  }

  /// About how many intervals the lines make.
  static const int _intervals = 4;

  final double min;
  final double max;
  final double step;

  /// The values of the lines, lowest first.
  List<double> get lines => [
    for (var i = 0; i <= ((max - min) / step).round(); i++)
      // Rounded, as 0.1 cannot be counted in steps without drifting.
      double.parse((min + i * step).toStringAsFixed(6)),
  ];

  /// Where [value] lies between [min] (0) and [max] (1).
  double fraction(double value) => (value - min) / (max - min);

  /// The next of 1, 2, 5 or 10, times a power of ten, from [rough] up.
  static double _roundStep(double rough) {
    final power = math.pow(10, (math.log(rough) / math.ln10).floor());
    final share = rough / power;
    final round = share <= 1
        ? 1
        : share <= 2
        ? 2
        : share <= 5
        ? 5
        : 10;
    return (round * power).toDouble();
  }
}
