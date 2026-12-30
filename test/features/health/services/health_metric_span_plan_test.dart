import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/features/health/models/health_metric_span.dart';
import 'package:endurain/features/health/services/health_metric_span_plan.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_health_metric_adapter.dart';

void main() {
  final today = CalendarDay(2026, 12, 29);
  final allHistory = CalendarDay(2000, 1, 1);

  late FakeHealthMetricAdapter phone;

  setUp(() => phone = FakeHealthMetricAdapter());

  Future<HealthMetricSpan> plan(
    HealthMetricRange range, {
    CalendarDay? serverFirst,
    Set<HealthMetricKind> kinds = const {HealthMetricKind.steps},
  }) => planHealthMetricSpan(
    range: range,
    kinds: kinds,
    adapter: phone,
    server: (first: serverFirst ?? allHistory, today: null),
    today: today,
  );

  test('everything begins with the first data of the phone', () async {
    phone.steps = {today.addDays(-700): 1, today: 2};
    expect(await plan(HealthMetricRange.all), (
      first: today.addDays(-700),
      last: today,
      limit: HealthMetricLimit.none,
    ));
  });

  test('a phone without data has only today', () async {
    expect((await plan(HealthMetricRange.all)).first, today);
  });

  test('data older than the server takes is cut off there', () async {
    phone.steps = {CalendarDay(1999, 5, 1): 1};
    expect(await plan(HealthMetricRange.all), (
      first: allHistory,
      last: today,
      limit: HealthMetricLimit.server,
    ));
  });

  test('of two limits, the one that cuts off more is told', () async {
    phone.readableFrom[HealthMetricKind.steps] = today.addDays(-29);
    final readable = await plan(
      HealthMetricRange.lastYear,
      serverFirst: today.addDays(-60),
    );
    expect(readable.first, today.addDays(-29));
    expect(readable.limit, HealthMetricLimit.readableHistory);

    final server = await plan(
      HealthMetricRange.lastYear,
      serverFirst: today.addDays(-10),
    );
    expect(server.first, today.addDays(-10));
    expect(server.limit, HealthMetricLimit.server);
  });

  test('a first night cut off is not told as a limit', () async {
    phone.readableFrom[HealthMetricKind.steps] = today.addDays(-28);
    final span = await plan(HealthMetricRange.last30Days);
    expect(span.first, today.addDays(-28));
    expect(span.limit, HealthMetricLimit.none);
  });

  test('goes back as far as the kind that goes back furthest', () async {
    phone.steps = {today.addDays(-700): 1};
    phone.readableFrom[HealthMetricKind.sleep] = today.addDays(-10);

    expect(await plan(HealthMetricRange.all), (
      first: today.addDays(-700),
      last: today,
      limit: HealthMetricLimit.none,
    ));
    const both = {HealthMetricKind.steps, HealthMetricKind.sleep};
    expect(await plan(HealthMetricRange.all, kinds: both), (
      first: today.addDays(-700),
      last: today,
      limit: HealthMetricLimit.readableHistory,
    ));
  });

  test('a window holds 31 days and stays within the span', () {
    expect(
      healthMetricWindowStart(today, allHistory),
      CalendarDay(2026, 11, 29),
    );
    expect(
      healthMetricWindowStart(today, today.addDays(-3)),
      today.addDays(-3),
    );
  });
}
