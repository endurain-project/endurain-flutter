import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/models/bowel_movement.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_chart_series.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/repositories/health_records_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/signed_in_api_client.dart';
import '../health_records_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final requests = <Uri>[];
  setUp(requests.clear);

  Future<HealthRecordsRepository> answering(
    Object? body, {
    int status = 200,
  }) async => HealthRecordsRepository(
    apiClient: await signedInApiClient((http.Request request) async {
      requests.add(request.url);
      return jsonResponse(body, status: status);
    }),
  );

  String requested() => requests.single.toString().replaceFirst(
    'https://example.test/api/v1',
    '',
  );

  Matcher throwsCode(AppErrorCode code) =>
      throwsA(isA<AppException>().having((e) => e.code, 'code', code));

  test('dashboard reads today and the targets', () async {
    final repository = await answering(
      dashboardJson({
        'sleep': {
          'total_sleep_seconds': 21060,
          'resting_heart_rate': 57,
          'hrv_status': 'BALANCED',
          'overnight_hrv_ms': 48.8,
          'avg_skin_temp_deviation': 0.37,
        },
        'weight': {'date': '2026-12-28', 'weight_kg': 71.2, 'bmi': 22.47},
        'steps': {'steps': 7531},
        'water': {'amount_ml': 750.0},
        'poop': {'count': 1},
        'fasting': {
          'id': 'fast-1',
          'fast_start_time': '2026-12-29T13:19:44Z',
          'fast_end_time': null,
          'status': 'in_progress',
          'actual_duration_seconds': null,
        },
        'targets': targetsJson({'steps': 8000, 'water_ml': 2000.0}),
      }),
    );

    final dashboard = await repository.dashboard();

    expect(requested(), '/health/stats/daily');
    expect(dashboard.day, isNull);
    expect(dashboard.sleepSeconds, 21060);
    expect(dashboard.restingHeartRate, 57);
    expect(dashboard.overnightHrvMs, 48.8);
    expect(dashboard.hrvStatus, HrvStatus.balanced);
    expect(dashboard.skinTemperatureDeviation, 0.37);
    expect(dashboard.weightKg, 71.2);
    expect(dashboard.weightDay, CalendarDay(2026, 12, 28));
    expect(dashboard.bmi, 22.47);
    expect(dashboard.steps, 7531);
    expect(dashboard.waterMl, 750);
    expect(dashboard.bowelMovements, 1);
    expect(dashboard.fasting!.isInProgress, isTrue);
    expect(dashboard.targets!.steps, 8000);
    expect(dashboard.targets!.waterMl, 2000);
    expect(dashboard.targets!.version, 3);
    expect(dashboard.isEmpty, isFalse);
  });

  test('dashboard reads the day of a server that says it', () async {
    final repository = await answering(dashboardJson({'date': '2026-12-29'}));

    final dashboard = await repository.dashboard();

    expect(dashboard.day, CalendarDay(2026, 12, 29));
    expect(dashboard.isEmpty, isTrue);
  });

  test('every metric with a chart has its own path', () async {
    final paths = {
      HealthMetric.sleep: '/health/sleep/chart',
      HealthMetric.restingHeartRate: '/health/sleep/chart/resting-heart-rate',
      HealthMetric.overnightHrv: '/health/sleep/chart/overnight-hrv',
      HealthMetric.weight: '/health/weight/chart',
      HealthMetric.steps: '/health/steps/chart',
      HealthMetric.water: '/health/water/chart',
      HealthMetric.bowelMovements: '/health/poop/chart',
    };
    for (final MapEntry(key: metric, value: path) in paths.entries) {
      requests.clear();
      final repository = await answering(chartJson({'2026-12-28': 4683}));

      final series = await repository.chart(
        metric,
        from: CalendarDay(2026, 12, 23),
      );

      expect(requested(), '$path?start_date=2026-12-23');
      expect(series.bucket, HealthChartBucket.day);
      expect(series.points.single.day, CalendarDay(2026, 12, 28));
      expect(series.points.single.value, 4683);
    }
  });

  test('a chart without a start asks for everything', () async {
    final repository = await answering(chartJson({}, bucket: 'month'));

    final series = await repository.chart(HealthMetric.weight);

    expect(requested(), '/health/weight/chart?interval=all_time');
    expect(series.bucket, HealthChartBucket.month);
    expect(series.points, isEmpty);
  });

  test('days holds every record of a day, the used one first', () async {
    final repository = await answering(
      pageJson(
        [
          dayJson('2026-12-29', [
            recordJson({'steps': 7531}, id: 'a'),
            recordJson({'steps': 7400}, id: 'b', source: 'manual', version: 4),
          ]),
        ],
        total: 58,
        next: 2,
      ),
    );

    final page = await repository.days(
      HealthMetric.steps,
      from: CalendarDay(2026, 12, 23),
    );

    expect(
      requested(),
      '/health/steps/days?start_date=2026-12-23&page_number=1&num_records=30',
    );
    expect(page.total, 58);
    expect(page.next, 2);
    final day = page.items.single;
    expect(day.day, CalendarDay(2026, 12, 29));
    expect((day.used as StepsRecord).steps, 7531);
    expect(day.used.isOwnEntry, isFalse);
    expect(day.records.last.isOwnEntry, isTrue);
    expect(day.records.last.version, 4);
  });

  test(
    'resting heart rate and HRV list only the nights that have it',
    () async {
      final filters = {
        HealthMetric.sleep: '',
        HealthMetric.restingHeartRate: '&has_resting_heart_rate=true',
        HealthMetric.overnightHrv: '&has_overnight_hrv=true',
      };
      for (final MapEntry(key: metric, value: filter) in filters.entries) {
        requests.clear();
        final repository = await answering(pageJson([]));

        await repository.days(metric, page: 2);

        expect(
          requested(),
          '/health/sleep/days?interval=all_time&page_number=2&num_records=30'
          '$filter',
        );
      }
    },
  );

  test('days reads weights and water', () async {
    var repository = await answering(
      pageJson([
        dayJson('2026-12-29', [
          recordJson({'weight_kg': 71.2, 'bmi': 22.47, 'body_fat_percent': 18}),
        ]),
      ]),
    );
    final weight =
        (await repository.days(HealthMetric.weight)).items.single.used
            as WeightRecord;
    expect(weight.kilograms, 71.2);
    expect(weight.bmi, 22.47);
    expect(weight.bodyFatPercent, 18);

    repository = await answering(
      pageJson([
        dayJson('2026-12-29', [
          recordJson({'amount_ml': 2500.0}),
        ]),
      ]),
    );
    final water =
        (await repository.days(HealthMetric.water)).items.single.used
            as WaterRecord;
    expect(water.milliliters, 2500);
  });

  test(
    'night reads the measurements, the clock there and the stages',
    () async {
      final repository = await answering(
        nightJson(
          values: {
            'sleep_stages': [
              {
                'stage_type': 'deep',
                'start_time_gmt': '2026-12-29T01:00:00Z',
                'end_time_gmt': '2026-12-29T02:25:00Z',
                'duration_seconds': 5100,
              },
              {
                'stage_type': 'unmeasurable',
                'start_time_gmt': '2026-12-29T02:25:00Z',
                'end_time_gmt': '2026-12-29T02:30:00Z',
              },
              {
                'stage_type': 'rem',
                'start_time_gmt': null,
                'end_time_gmt': null,
                'duration_seconds': 60,
              },
            ],
          },
        ),
      );

      final night = await repository.night('night-1');

      expect(requested(), '/health/sleep/night-1');
      expect(night.totalSeconds, 21060);
      expect(night.stageSeconds, {
        SleepStageType.deep: 5100,
        SleepStageType.light: 11340,
        SleepStageType.rem: 4620,
        SleepStageType.awake: 660,
      });
      expect(night.localStart, DateTime.utc(2026, 12, 29, 8, 32));
      expect(night.startedAt, DateTime.utc(2026, 12, 28, 23, 32));
      expect(night.score, 72);
      expect(night.isScoredByEndurain, isTrue);
      expect(night.hrvStatus, HrvStatus.balanced);
      expect(night.hasStages, isTrue);
      expect(night.stages.single.type, SleepStageType.deep);
    },
  );

  test('a list says a night has stages without bringing them', () async {
    final json = nightJson()..remove('sleep_stages');
    final repository = await answering(
      pageJson([
        dayJson('2026-12-29', [
          {...json, 'has_sleep_stages': true},
        ]),
      ]),
    );

    final night =
        (await repository.days(HealthMetric.sleep)).items.single.used
            as SleepRecord;

    expect(night.hasStages, isTrue);
    expect(night.stages, isEmpty);
  });

  test('fasts, the active fast and the stats', () async {
    var repository = await answering(
      pageJson([
        fastJson(
          end: '2026-12-29T21:19:44Z',
          status: 'broken',
          duration: 28800,
        ),
      ]),
    );
    final fast = (await repository.fasts()).items.single;
    expect(
      requested(),
      '/health/fasting?interval=all_time&page_number=1&num_records=30',
    );
    expect(fast.status, FastingStatus.broken);
    expect(fast.type, FastingType.sixteenEight);
    expect(fast.targetSeconds, 57600);
    expect(fast.secondsAt(DateTime.utc(2027)), 28800);

    requests.clear();
    repository = await answering(fastJson());
    final active = await repository.activeFast();
    expect(requested(), '/health/fasting/active');
    expect(active!.secondsAt(DateTime.utc(2026, 12, 29, 14, 19, 44)), 3600);

    repository = await answering(null);
    expect(await repository.activeFast(), isNull);

    requests.clear();
    repository = await answering({
      'total_fasts': 7,
      'current_streak': 0,
      'longest_streak': 3,
      'avg_duration_seconds': 63282,
      'total_fasting_seconds': 442980,
      'completion_rate': 70.0,
    });
    final stats = await repository.fastingStats();
    expect(requested(), '/health/fasting/stats');
    expect(stats.totalFasts, 7);
    expect(stats.longestStreakDays, 3);
    expect(stats.averageSeconds, 63282);
    expect(stats.completionPercent, 70);
  });

  test('bowel movements', () async {
    final repository = await answering(pageJson([bowelMovementJson()]));

    final entry = (await repository.bowelMovements()).items.single;

    expect(
      requested(),
      '/health/poop?interval=all_time&page_number=1&num_records=30',
    );
    expect(entry.bristolType, 4);
    expect(entry.color, StoolColor.lightBrown);
    expect(entry.occurredAt, DateTime.utc(2026, 12, 29, 7, 37));
  });

  test('targets and the limit on details', () async {
    var repository = await answering(targetsJson({'weight_kg': 69.5}));
    expect((await repository.targets()).weightKg, 69.5);
    expect(requested(), '/health/targets');

    requests.clear();
    repository = await answering({'health_detail_days': 90});
    expect(await repository.detailDays(), 90);
    expect(requested(), '/profile/limits');
  });

  test('a refusal and an unreadable answer are told apart', () async {
    await expectLater(
      (await answering({'detail': 'no'}, status: 500)).dashboard(),
      throwsCode(AppErrorCode.healthRecordsLoadFailed),
    );
    await expectLater(
      (await answering({'bucket': 'decade', 'points': <Object>[]}))
          .chart(HealthMetric.steps),
      throwsCode(AppErrorCode.unexpectedResponseFormat),
    );
    await expectLater(
      (await answering(pageJson([dayJson('2026-12-29', [])])))
          .days(HealthMetric.steps),
      throwsCode(AppErrorCode.unexpectedResponseFormat),
    );
  });

  test('day reads the records of one day', () async {
    final repository = await answering(
      pageJson([
        dayJson('2026-12-28', [
          recordJson({'steps': 4683}, day: '2026-12-28'),
        ]),
      ]),
    );

    final day = await repository.day(
      HealthMetric.steps,
      CalendarDay(2026, 12, 28),
    );

    expect(requests.single.path, '/api/v1/health/steps/days');
    expect(requests.single.queryParameters, {
      'start_date': '2026-12-28',
      'end_date': '2026-12-28',
      'page_number': '1',
      'num_records': '1',
    });
    expect((day!.used as StepsRecord).steps, 4683);
  });

  test('day is null when no source has it', () async {
    final repository = await answering(pageJson([]));

    expect(
      await repository.day(HealthMetric.weight, CalendarDay(2026, 12, 28)),
      isNull,
    );
  });

  test('fast and bowelMovement read one by its id', () async {
    final fasts = await answering(fastJson());
    expect((await fasts.fast('fast-1')).type, FastingType.sixteenEight);
    expect(requested(), '/health/fasting/fast-1');

    requests.clear();
    final movements = await answering(bowelMovementJson());
    expect((await movements.bowelMovement('poop-1')).bristolType, 4);
    expect(requested(), '/health/poop/poop-1');
  });
}
