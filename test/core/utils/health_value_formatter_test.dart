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
}
