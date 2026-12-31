import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_sample.dart';
import 'package:endurain/features/health/models/health_night.dart';
import 'package:endurain/features/health/services/health_metric_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const mapper = HealthMetricMapper(
    stepsOrigin: (app: 'com.apple.health', name: 'Apple Health'),
  );
  final day = CalendarDay(2026, 12, 29);

  HealthMetricSample sample(
    HealthMetricSampleType type,
    double value, {
    DateTime? at,
    DateTime? end,
    String app = 'com.example.scale',
  }) {
    final start = at ?? DateTime(2026, 12, 29, 8);
    return HealthMetricSample(
      type: type,
      start: start,
      end: end ?? start,
      value: value,
      originApp: app,
      originName: 'Scale',
    );
  }

  group('steps', () {
    test('are one record per day, from the health store itself', () {
      final record = mapper.steps({day: 6238}).single;

      expect(record.kind, HealthMetricKind.steps);
      expect(record.day, day);
      expect(record.originApp, 'com.apple.health');
      expect(record.originName, 'Apple Health');
      expect(record.value, 6238);
      expect(record.payload, {'date': '2026-12-29', 'steps': 6238});
    });

    test('a day without steps has no record', () {
      expect(mapper.steps({day: 0}), isEmpty);
    });
  });

  group('weight', () {
    test('is the last of the day, with the body fat of the same app', () {
      final record = mapper.weights([
        sample(HealthMetricSampleType.weight, 70.9),
        sample(
          HealthMetricSampleType.weight,
          70.43999,
          at: DateTime(2026, 12, 29, 21),
        ),
        sample(HealthMetricSampleType.bodyFat, 18.26),
        sample(HealthMetricSampleType.bodyFat, 30, app: 'com.example.other'),
      ]).single;

      expect(record.payload, {
        'date': '2026-12-29',
        'weight_kg': 70.44,
        'body_fat_percent': 18.3,
      });
      expect(record.value, 70.44);
      expect(record.originApp, 'com.example.scale');
      expect(record.originName, 'Scale');
    });

    test('turns kilograms of body water into a share of the weight', () {
      final record = mapper.weights([
        sample(HealthMetricSampleType.weight, 80),
        sample(HealthMetricSampleType.bodyWaterMass, 44),
      ]).single;

      expect(record.payload['body_water_percent'], 55);
    });

    test('keeps a record of each app and day', () {
      final records = mapper.weights([
        sample(HealthMetricSampleType.weight, 70),
        sample(HealthMetricSampleType.weight, 71, app: 'com.example.other'),
        sample(
          HealthMetricSampleType.weight,
          72,
          at: DateTime(2026, 12, 28, 23, 59),
        ),
      ]);

      expect(records.map((record) => '${record.day} ${record.originApp}'), [
        '2026-12-29 com.example.scale',
        '2026-12-29 com.example.other',
        '2026-12-28 com.example.scale',
      ]);
    });

    test('leaves out what the server refuses', () {
      expect(
        mapper.weights([sample(HealthMetricSampleType.weight, 501)]),
        isEmpty,
      );
      expect(
        mapper.weights([sample(HealthMetricSampleType.weight, 0)]),
        isEmpty,
      );
      expect(
        mapper
            .weights([
              sample(HealthMetricSampleType.weight, 70),
              sample(HealthMetricSampleType.bodyFat, 101),
              sample(HealthMetricSampleType.bodyWaterMass, 90),
            ])
            .single
            .payload
            .keys,
        ['date', 'weight_kg'],
      );
    });

    test('body fat without a weight is not sent', () {
      expect(
        mapper.weights([sample(HealthMetricSampleType.bodyFat, 18)]),
        isEmpty,
      );
    });
  });

  group('water', () {
    test('is added up per day and app', () {
      final records = mapper.water([
        sample(HealthMetricSampleType.water, 250.2),
        sample(HealthMetricSampleType.water, 500),
        sample(HealthMetricSampleType.water, 330, app: 'com.example.other'),
      ]);

      expect(records.first.payload, {'date': '2026-12-29', 'amount_ml': 750});
      expect(records.last.payload['amount_ml'], 330);
      expect(records.first.payload['amount_ml'], isA<int>());
    });

    test('more than the server takes is left out', () {
      expect(
        mapper.water([sample(HealthMetricSampleType.water, 20001)]),
        isEmpty,
      );
    });
  });

  group('sleep', () {
    final start = DateTime(2026, 12, 28, 23, 30);
    DateTime at(int minutes) => start.add(Duration(minutes: minutes));

    HealthNight night(List<(HealthSleepPhase, int, int)> stages) => HealthNight(
      originApp: 'com.example.ring',
      originName: 'Ring',
      sourceId: 'com.example.ring',
      stages: [
        for (final (phase, from, to) in stages)
          (phase: phase, start: at(from).toUtc(), end: at(to).toUtc()),
      ],
    );
    final stagedNight = night([
      (HealthSleepPhase.light, 0, 100),
      (HealthSleepPhase.awake, 100, 110),
      (HealthSleepPhase.deep, 110, 200),
      (HealthSleepPhase.rem, 200, 240),
    ]);

    HealthMetricSample vital(
      HealthMetricSampleType type,
      double value, {
      int minute = 60,
      String app = 'com.example.ring',
    }) => sample(type, value, at: at(minute), app: app);

    test('has its times in both forms, the time in each stage and them', () {
      final record = mapper.sleep(stagedNight);
      final payload = record.payload;

      expect(record.day, day);
      expect(record.value, 230 * 60);
      expect(payload['date'], '2026-12-29');
      expect(payload['sleep_start_time_local'], '2026-12-28T23:30:00.000');
      expect(payload['sleep_end_time_local'], '2026-12-29T03:30:00.000');
      expect(payload['sleep_start_time_gmt'], start.toUtc().toIso8601String());
      expect(payload['sleep_end_time_gmt'], endsWith('Z'));
      expect(payload['total_sleep_seconds'], 230 * 60);
      expect(payload['awake_sleep_seconds'], 10 * 60);
      expect(payload['awake_count'], 1);
      expect(payload['light_sleep_seconds'], 100 * 60);
      expect(payload['deep_sleep_seconds'], 90 * 60);
      expect(payload['rem_sleep_seconds'], 40 * 60);
      final stages = payload['sleep_stages']! as List;
      expect(stages.map((stage) => (stage as Map)['stage_type']), [
        'light',
        'awake',
        'deep',
        'rem',
      ]);
      expect(stages.first, {
        'stage_type': 'light',
        'start_time_gmt': at(0).toUtc().toIso8601String(),
        'end_time_gmt': at(100).toUtc().toIso8601String(),
        'duration_seconds': 100 * 60,
      });
    });

    test('without stages it only has totals', () {
      final payload = mapper
          .sleep(night([(HealthSleepPhase.asleep, 0, 400)]))
          .payload;

      expect(payload['total_sleep_seconds'], 400 * 60);
      expect(payload, isNot(contains('sleep_stages')));
      expect(payload, isNot(contains('deep_sleep_seconds')));
    });

    test('more stages than the server takes are left out, not the totals', () {
      final payload = mapper
          .sleep(
            night([
              for (var minute = 0; minute < 1441; minute++)
                (
                  minute.isEven ? HealthSleepPhase.light : HealthSleepPhase.rem,
                  minute,
                  minute + 1,
                ),
            ]),
          )
          .payload;

      expect(payload, isNot(contains('sleep_stages')));
      expect(payload['total_sleep_seconds'], 1441 * 60);
      expect(payload['light_sleep_seconds'], 721 * 60);
    });

    test('has what the same app measured during it', () {
      final payload = mapper
          .sleep(
            stagedNight,
            heartRate: (average: 52.4, lowest: 44, highest: 71),
            measurements: [
              vital(HealthMetricSampleType.hrvRmssd, 40),
              vital(HealthMetricSampleType.hrvRmssd, 45.5),
              vital(HealthMetricSampleType.hrvRmssd, 200, minute: -10),
              vital(HealthMetricSampleType.hrvRmssd, 200, minute: 241),
              vital(HealthMetricSampleType.hrvRmssd, 200, app: 'com.other.app'),
              vital(HealthMetricSampleType.hrvSdnn, 61),
              vital(HealthMetricSampleType.bloodOxygen, 97),
              vital(HealthMetricSampleType.bloodOxygen, 92),
              vital(HealthMetricSampleType.respiratoryRate, 14.26),
              vital(HealthMetricSampleType.skinTemperature, 34.567),
              vital(HealthMetricSampleType.skinTemperatureDeviation, -0.234),
              vital(
                HealthMetricSampleType.restingHeartRate,
                48,
                minute: 14 * 60,
              ),
            ],
          )
          .payload;

      expect(payload['avg_heart_rate'], 52);
      expect(payload['min_heart_rate'], 44);
      expect(payload['max_heart_rate'], 71);
      expect(payload['overnight_hrv_ms'], 42.8);
      expect(payload['overnight_hrv_sdnn_ms'], 61);
      expect(payload['avg_spo2_percent'], 94.5);
      expect(payload['lowest_spo2_percent'], 92);
      expect(payload['lowest_spo2_percent'], isA<int>());
      expect(payload['avg_respiration'], 14.3);
      expect(payload['avg_skin_temp_celsius'], 34.57);
      expect(payload['avg_skin_temp_deviation'], -0.23);
      expect(payload['resting_heart_rate'], 48);
    });

    test('leaves out the vital signs the server refuses', () {
      final payload = mapper
          .sleep(
            stagedNight,
            heartRate: (average: 52, lowest: 12, highest: 240),
            measurements: [
              vital(HealthMetricSampleType.bloodOxygen, 95),
              vital(HealthMetricSampleType.bloodOxygen, 55),
              vital(HealthMetricSampleType.hrvRmssd, 0.2),
              vital(HealthMetricSampleType.skinTemperature, 12),
            ],
          )
          .payload;

      expect(payload['avg_heart_rate'], 52);
      expect(payload['avg_spo2_percent'], 75);
      for (final field in [
        'min_heart_rate',
        'max_heart_rate',
        'lowest_spo2_percent',
        'overnight_hrv_ms',
        'avg_skin_temp_celsius',
      ]) {
        expect(payload, isNot(contains(field)));
      }
    });
  });

  test('the hash tells a changed record from the same one', () {
    final record = mapper.steps({day: 100}).single;

    expect(mapper.steps({day: 100}).single.hash, record.hash);
    expect(mapper.steps({day: 101}).single.hash, isNot(record.hash));
  });
}
