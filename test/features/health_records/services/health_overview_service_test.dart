import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/services/health_overview_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/signed_in_api_client.dart';
import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHealthServer server;
  late HealthOverviewService service;

  setUp(() async {
    server = await FakeHealthServer.start();
    service = HealthOverviewService(
      repository: server.records,
      now: () => DateTime(2026, 12, 29, 9, 41),
    );
  });

  const night = {
    'total_sleep_seconds': 21060,
    'resting_heart_rate': 57,
    'hrv_status': null,
    'overnight_hrv_ms': null,
    'avg_skin_temp_deviation': null,
  };

  test('reads the week of every card with a line, a month of weight', () async {
    server.answers['GET /health/stats/daily'] = dashboardJson({'sleep': night});
    server.answers['GET /health/sleep/chart'] = chartJson({
      '2026-12-29': 21060,
    });

    final overview = await service.load();

    expect(
      server.log,
      containsAll([
        'GET /health/sleep/chart?start_date=2026-12-23',
        'GET /health/sleep/chart/resting-heart-rate?start_date=2026-12-23',
        'GET /health/sleep/chart/overnight-hrv?start_date=2026-12-23',
        'GET /health/weight/chart?start_date=2026-11-30',
        'GET /health/steps/chart?start_date=2026-12-23',
        'GET /health/water/chart?start_date=2026-12-23',
      ]),
    );
    expect(overview.today, CalendarDay(2026, 12, 29));
    expect(overview.trends[HealthMetric.sleep]!.points.single.value, 21060);
    expect(overview.isEmpty, isFalse);
  });

  test('goes by the day of a server that says it', () async {
    server.answers['GET /health/stats/daily'] = dashboardJson({
      'date': '2026-12-30',
      'steps': {'steps': 12},
    });

    final overview = await service.load();

    expect(overview.today, CalendarDay(2026, 12, 30));
    expect(
      server.log,
      contains('GET /health/steps/chart?start_date=2026-12-24'),
    );
  });

  test('leaves out the trends a target makes needless', () async {
    server.answers['GET /health/stats/daily'] = dashboardJson({
      'steps': {'steps': 12},
      'targets': targetsJson({'steps': 8000, 'water_ml': 2000}),
    });

    final overview = await service.load();

    expect(overview.trends.keys, isNot(contains(HealthMetric.steps)));
    expect(server.log.join(' '), isNot(contains('/steps/chart')));
    expect(server.log.join(' '), isNot(contains('/water/chart')));
  });

  test('shows a recovery metric that had a value once, however long ago, and '
      'not one that never had', () async {
    server.answers['GET /health/stats/daily'] = dashboardJson({'sleep': night});
    server.answers['GET /health/sleep/days'] = pageJson([], total: 0);

    var overview = await service.load();
    expect(overview.recoveryMetrics, [
      HealthMetric.sleep,
      HealthMetric.restingHeartRate,
    ]);
    expect(
      server.log,
      contains(
        'GET /health/sleep/days?interval=all_time&page_number=1&num_records=1'
        '&has_overnight_hrv=true',
      ),
    );

    server.answers['GET /health/sleep/days'] = pageJson([
      dayJson('2025-01-01', [nightJson()]),
    ], total: 1);
    overview = await service.load();
    expect(overview.recoveryMetrics, [
      HealthMetric.sleep,
      HealthMetric.restingHeartRate,
      HealthMetric.overnightHrv,
    ]);
  });

  test('is empty only when nothing was ever recorded', () async {
    expect((await service.load()).isEmpty, isTrue);

    server.answers['GET /health/water/days'] = pageJson([
      dayJson('2025-01-01', [
        recordJson({'amount_ml': 250.0}),
      ]),
    ], total: 1);
    expect((await service.load()).isEmpty, isFalse);
  });

  test('has the latest fast, though today says nothing of one that ended, and '
      'is not empty with only that', () async {
    server.answers['GET /health/fasting'] = pageJson([
      fastJson(status: 'completed', duration: 57600),
    ], total: 9);

    final overview = await service.load();

    expect(
      server.log,
      contains(
        'GET /health/fasting?interval=all_time&page_number=1&num_records=1',
      ),
    );
    expect(overview.latestFast!.durationSeconds, 57600);
    expect(overview.isEmpty, isFalse);
  });

  test('has the target of the fast in progress', () async {
    server.answers['GET /health/fasting'] = pageJson([
      fastJson(values: {'target_duration_seconds': 72000}),
    ]);

    final overview = await service.load();

    expect(
      overview.latestFast,
      isA<FastingSession>().having((f) => f.targetSeconds, 'target', 72000),
    );
  });

  test('keeps to what today says of a fast when the fasts fail', () async {
    server.answers['GET /health/stats/daily'] = dashboardJson({
      'fasting': fastJson(),
    });
    server.answers['GET /health/fasting'] = jsonResponse({}, status: 500);

    final overview = await service.load();

    expect(overview.latestFast!.isInProgress, isTrue);
  });

  test('a trend that fails is left out and hides nothing', () async {
    server.answers['GET /health/sleep/chart'] = jsonResponse({}, status: 500);
    server.answers['GET /health/sleep/days'] = jsonResponse({}, status: 500);

    final overview = await service.load();

    expect(overview.trends.keys, isNot(contains(HealthMetric.sleep)));
    expect(overview.recoveryMetrics, contains(HealthMetric.sleep));
    expect(overview.isEmpty, isFalse);
  });

  test('fails when today cannot be read', () {
    server.failingWith = 500;

    expect(
      service.load(),
      throwsA(
        isA<AppException>().having(
          (e) => e.code,
          'code',
          AppErrorCode.healthRecordsLoadFailed,
        ),
      ),
    );
  });
}
