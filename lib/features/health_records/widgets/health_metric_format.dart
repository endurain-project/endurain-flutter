import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/core/utils/health_value_formatter.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/models/health_targets.dart';

/// How the values of one metric are written and drawn.
///
/// Values come as the server has them: seconds of sleep, kilograms,
/// millilitres.
class HealthMetricFormat {
  const HealthMetricFormat(this.metric, this._values);

  final HealthMetric metric;
  final HealthValueFormatter _values;

  bool get _isImperial => _values.system == MeasurementSystem.imperial;

  /// Whether the metric adds up over a day. Such a metric is drawn as bars
  /// from zero and averaged per day; a measurement is drawn as a line.
  bool get isDailyTotal => switch (metric) {
    HealthMetric.sleep ||
    HealthMetric.steps ||
    HealthMetric.water ||
    HealthMetric.bowelMovements ||
    HealthMetric.fasting => true,
    HealthMetric.restingHeartRate ||
    HealthMetric.overnightHrv ||
    HealthMetric.weight => false,
  };

  /// [value] with its unit.
  String value(double value) => switch (metric) {
    HealthMetric.sleep ||
    HealthMetric.fasting => _values.duration(value.round()),
    HealthMetric.restingHeartRate => _values.heartRate(value),
    HealthMetric.overnightHrv => _values.heartRateVariability(value),
    HealthMetric.weight => _values.weight(value),
    HealthMetric.steps => _values.steps(value.round()),
    HealthMetric.water => _values.water(value),
    HealthMetric.bowelMovements =>
      value == value.roundToDouble()
          ? _values.integer(value.round())
          : _values.decimal(value),
  };

  /// [value] in the unit the axis of a chart counts in, so that its lines
  /// fall on round numbers of what the user reads.
  double toAxis(double value) => switch (metric) {
    HealthMetric.sleep ||
    HealthMetric.fasting => value / Duration.secondsPerHour,
    HealthMetric.weight =>
      _isImperial ? UnitConversions.kilogramsToPounds(value) : value,
    HealthMetric.water =>
      _isImperial ? UnitConversions.millilitersToFluidOunces(value) : value,
    _ => value,
  };

  /// The label of an axis line at [value], in the unit of [toAxis].
  String axisLabel(double value) => switch (metric) {
    HealthMetric.sleep || HealthMetric.fasting => _values.duration(
      (value * Duration.secondsPerHour).round(),
    ),
    _ =>
      value == value.roundToDouble()
          ? _values.integer(value.round())
          : _values.decimal(value),
  };

  /// The smallest distance between two lines of the axis.
  double get smallestAxisStep => metric == HealthMetric.weight ? 0.1 : 1;

  /// The user's target for the metric, or `null`.
  double? target(HealthTargets? targets) => switch (metric) {
    HealthMetric.sleep => targets?.sleepSeconds?.toDouble(),
    HealthMetric.weight => targets?.weightKg,
    HealthMetric.steps => targets?.steps?.toDouble(),
    HealthMetric.water => targets?.waterMl,
    HealthMetric.fasting => targets?.fastingSeconds?.toDouble(),
    HealthMetric.bowelMovements => targets?.bowelMovements?.toDouble(),
    HealthMetric.restingHeartRate || HealthMetric.overnightHrv => null,
  };

  /// What [record] says of the metric, or `null`.
  double? of(HealthRecord record) => switch (record) {
    StepsRecord() => record.steps?.toDouble(),
    WaterRecord() => record.milliliters,
    WeightRecord() => record.kilograms,
    SleepRecord() => switch (metric) {
      HealthMetric.restingHeartRate => record.restingHeartRate?.toDouble(),
      HealthMetric.overnightHrv => record.hrvMs,
      _ => record.totalSeconds?.toDouble(),
    },
  };
}
