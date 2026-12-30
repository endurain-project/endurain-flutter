import 'package:endurain/features/health_records/widgets/health_chart_scale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bars start at zero and end on a round number', () {
    final scale = HealthChartScale.fit([3214, 11204, 8000], fromZero: true);

    expect(scale.lines, [0, 5000, 10000, 15000]);
    expect(scale.fraction(7500), 0.5);
  });

  test('a line starts near its lowest value', () {
    final scale = HealthChartScale.fit(
      [72.1, 70.4, 69.5],
      fromZero: false,
      smallestStep: 0.1,
    );

    expect(scale.lines, [69, 70, 71, 72, 73]);
  });

  test('small steps do not drift', () {
    final scale = HealthChartScale.fit(
      [70.1, 70.6],
      fromZero: false,
      smallestStep: 0.1,
    );

    expect(scale.lines, [70, 70.2, 70.4, 70.6]);
  });

  test('one value has room around it', () {
    final scale = HealthChartScale.fit([52], fromZero: false);

    expect(scale.min, lessThan(52));
    expect(scale.max, greaterThan(52));
  });

  test('counts keep whole steps', () {
    final scale = HealthChartScale.fit([1, 2], fromZero: true);

    expect(scale.lines, [0, 1, 2]);
  });

  test('only zeros, or nothing, still make a chart', () {
    expect(HealthChartScale.fit([0], fromZero: true).lines, [0, 1]);
    expect(HealthChartScale.fit([], fromZero: false).lines, [0, 1]);
  });
}
