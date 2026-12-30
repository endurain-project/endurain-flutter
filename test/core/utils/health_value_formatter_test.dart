import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/core/utils/health_value_formatter.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  HealthValueFormatter formatter(
    MeasurementSystem system, [
    String language = 'en',
  ]) => HealthValueFormatter(lookupAppLocalizations(Locale(language)), system);

  final metric = formatter(MeasurementSystem.metric);
  final imperial = formatter(MeasurementSystem.imperial);

  test('a weight is shown in the chosen unit, to one decimal', () {
    expect(metric.weight(70.36), '70.4 kg');
    expect(metric.weight(70), '70.0 kg');
    expect(imperial.weight(70.4), '155.2 lb');
  });

  test('water is shown in millilitres or fluid ounces', () {
    expect(metric.water(1250), '1,250 ml');
    expect(imperial.water(1250), '42.3 fl oz');
  });

  test('steps are grouped as the language does', () {
    expect(metric.steps(11204), '11,204');
    expect(formatter(MeasurementSystem.metric, 'de').steps(11204), '11.204');
  });

  test('a duration leaves out an empty part and rounds to the minute', () {
    expect(metric.duration(26880), '7 h 28 min');
    expect(metric.duration(57600), '16 h');
    expect(metric.duration(45 * 60), '45 min');
    expect(metric.duration(0), '0 min');
    expect(metric.duration(-5), '0 min');
    // Never "7 h 60 min".
    expect(metric.duration(8 * 3600 - 10), '8 h');
  });

  test('units and separators follow the language', () {
    final german = formatter(MeasurementSystem.metric, 'de');
    expect(german.weight(70.4), '70,4 kg');
    expect(german.duration(26880), '7 Std. 28 Min.');
  });

  test('a change carries its sign, unless it shows as zero', () {
    expect(metric.weightChange(-1.7), '\u22121.7 kg');
    expect(imperial.weightChange(1), '+2.2 lb');
    expect(metric.weightChange(-0.04), '0.0 kg');
    expect(metric.temperatureDifference(0.2), '+0.2 °C');
    expect(imperial.temperatureDifference(-0.5), '\u22120.9 °F');
  });

  test('what is measured in the night', () {
    expect(metric.heartRate(51.6), '52 bpm');
    expect(metric.heartRateVariability(63.9), '64 ms');
    expect(metric.breathing(14.12), '14.1/min');
    expect(metric.temperature(36.4), '36.4 °C');
    expect(imperial.temperature(36.4), '97.5 °F');
    expect(metric.percent(78.4), '78%');
    expect(metric.percent(96.2, decimals: 1), '96.2%');
    expect(metric.percent(96, decimals: 1), '96%');
  });

  test('numbers are typed in the chosen unit and sent in metric', () {
    expect(metric.massNumber(70.4), 70.4);
    expect(imperial.kilograms(imperial.massNumber(70.4)), closeTo(70.4, 1e-9));
    expect(metric.milliliters(250), 250);
    expect(imperial.milliliters(8), closeTo(236.588, 0.001));
    expect(imperial.volumeNumber(236.588), closeTo(8, 0.001));
  });

  test('units stand alone beside a field', () {
    expect(metric.massUnit, 'kg');
    expect(imperial.massUnit, 'lb');
    expect(metric.volumeUnit, 'ml');
    expect(imperial.volumeUnit, 'fl oz');
    expect(metric.heartRateUnit, 'bpm');
  });

  test('a field shows a number as it is typed, without grouping', () {
    expect(metric.editable(1250), '1250');
    expect(metric.editable(155.2055), '155.21');
    expect(formatter(MeasurementSystem.metric, 'pt').editable(70.4), '70,4');
  });

  test('a typed number is read with either decimal separator', () {
    final german = formatter(MeasurementSystem.metric, 'de');
    final french = formatter(MeasurementSystem.metric, 'fr');
    for (final (values, typed, number) in [
      (metric, ' 70.4 ', 70.4),
      (metric, '70,4', 70.4),
      (metric, '0,125', 0.125),
      (metric, '70.125', 70.125),
      (metric, '1250', 1250),
      (metric, '5.', 5),
      (metric, '.5', 0.5),
      // Between thousands.
      (metric, '1,250', 1250),
      (metric, '1,250.5', 1250.5),
      (metric, '1.250,5', 1250.5),
      (metric, '1,250,000', 1250000),
      (german, '1.250', 1250),
      (german, '1,250', 1.25),
      // Neither a thousands separator nor the decimal one there.
      (french, '1.250', null),
      (metric, '1,25,0', null),
      (metric, '12,5.5', null),
      (metric, '1.2.3', null),
      (metric, ',', null),
      (metric, '', null),
    ]) {
      expect(values.parse(typed), number, reason: typed);
    }
  });
}
