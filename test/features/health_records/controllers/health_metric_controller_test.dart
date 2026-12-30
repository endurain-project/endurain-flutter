import 'dart:async';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/controllers/health_metric_controller.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_range.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHealthServer server;
  setUp(() async => server = await FakeHealthServer.start());

  HealthMetricController<HealthDay<HealthRecord>> create([
    HealthMetric metric = HealthMetric.steps,
  ]) {
    final records = server.records;
    return HealthMetricController(
      metric: metric,
      repository: records,
      sources: server.sources,
      readPage: ({from, page = 1}) =>
          records.days(metric, from: from, page: page),
      now: () => DateTime(2026, 12, 29, 9, 41),
    );
  }

  Map<String, dynamic> stepsDay(String day, int steps) => dayJson(day, [
    recordJson({'steps': steps}, day: day),
  ]);

  test('reads the chart, the days, the targets and the sources', () async {
    server.answers['GET /health/steps/chart'] = chartJson({'2026-12-28': 4683});
    server.answers['GET /health/steps/days'] = pageJson([
      stepsDay('2026-12-28', 4683),
    ]);
    server.answers['GET /health/targets'] = targetsJson({'steps': 8000});
    final controller = create();

    await controller.load();

    expect(controller.range, HealthRange.week);
    expect(controller.firstDay, CalendarDay(2026, 12, 23));
    expect(controller.series!.points.single.value, 4683);
    expect(controller.entries.single.day, CalendarDay(2026, 12, 28));
    expect(controller.targets!.steps, 8000);
    expect(controller.source('source-phone')!.appId, 'com.endurain.endurain');
    expect(controller.source('gone'), isNull);
    expect(controller.hasMore, isFalse);
    expect(controller.error, isNull);
  });

  test('weight opens on a month', () {
    expect(create(HealthMetric.weight).range, HealthRange.month);
  });

  test('another range drops the values of the one before at once', () async {
    server.answers['GET /health/steps/days'] = pageJson([
      stepsDay('2026-12-28', 4683),
    ]);
    final controller = create();
    await controller.load();

    final change = controller.setRange(HealthRange.all);
    expect(controller.entries, isEmpty);
    expect(controller.series, isNull);
    await change;

    expect(controller.firstDay, isNull);
    expect(server.log, contains('GET /health/steps/chart?interval=all_time'));
    expect(controller.entries, hasLength(1));
  });

  test('loads further pages one at a time', () async {
    server.answers['GET /health/steps/days'] = pageJson([
      stepsDay('2026-12-28', 1),
    ], next: 2);
    final controller = create();
    await controller.load();
    expect(controller.hasMore, isTrue);

    server.answers['GET /health/steps/days'] = pageJson([
      stepsDay('2026-12-27', 2),
    ]);
    await Future.wait([controller.loadMore(), controller.loadMore()]);

    expect(controller.entries, hasLength(2));
    expect(controller.hasMore, isFalse);
    expect(
      server.log.where((line) => line.contains('page_number=2')),
      hasLength(1),
    );
  });

  test('a further page that fails throws and can be tried again', () async {
    server.answers['GET /health/steps/days'] = pageJson([
      stepsDay('2026-12-28', 1),
    ], next: 2);
    final controller = create();
    await controller.load();
    server.isOffline = true;

    await expectLater(controller.loadMore(), throwsA(isA<AppException>()));

    expect(controller.isLoadingMore, isFalse);
    expect(controller.hasMore, isTrue);
  });

  test('a page of the range before is not added to the new one', () async {
    server.answers['GET /health/steps/days'] = pageJson([
      stepsDay('2026-12-28', 1),
    ], next: 2);
    final controller = create();
    await controller.load();
    final asked = Completer<void>();
    final answer = Completer<void>();
    server.answers['GET /health/steps/days'] = (http.Request request) async {
      if (request.url.queryParameters['page_number'] == '2') {
        asked.complete();
        await answer.future;
      }
      return pageJson([stepsDay('2026-12-28', 1)]);
    };
    final more = controller.loadMore();
    await asked.future;
    await controller.setRange(HealthRange.month);
    answer.complete();
    await more;

    expect(controller.entries, hasLength(1));
    expect(controller.isLoadingMore, isFalse);
  });

  test('keeps what it has when a refresh fails', () async {
    server.answers['GET /health/steps/days'] = pageJson([
      stepsDay('2026-12-28', 1),
    ]);
    final controller = create();
    await controller.load();
    server.isOffline = true;
    await controller.load();

    expect(controller.entries, hasLength(1));
    expect(controller.error!.code, AppErrorCode.networkUnavailable);
    expect(controller.isLoading, isFalse);
  });

  test('the days the server shows come before today', () async {
    // A week is today and the six days before it.
    server.answers['GET /profile/limits'] = {'health_detail_days': 6};
    final controller = create();
    await controller.load();
    expect(controller.limitedToDays, isNull);

    server.answers['GET /profile/limits'] = {'health_detail_days': 5};
    await controller.load();
    expect(controller.limitedToDays, 5);
  });

  test('tells when the server shows fewer days than asked', () async {
    server.answers['GET /profile/limits'] = {'health_detail_days': 30};
    final controller = create();
    await controller.load();
    expect(controller.limitedToDays, isNull);
    await controller.setRange(HealthRange.month);
    expect(controller.limitedToDays, isNull);
    await controller.setRange(HealthRange.quarter);
    expect(controller.limitedToDays, 30);
    await controller.setRange(HealthRange.all);
    expect(controller.limitedToDays, 30);
  });
}
