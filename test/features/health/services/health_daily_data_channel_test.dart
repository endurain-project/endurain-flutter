import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_sample.dart';
import 'package:endurain/features/health/models/health_night.dart';
import 'package:endurain/features/health/services/health_daily_data_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(HealthDailyDataChannelContract.channelName);
  const dailyData = HealthDailyDataChannel();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void reply(Object? Function() answer) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return answer();
    });
  }

  setUp(calls.clear);
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('the contract matches test/fixtures/health_daily_data.json', () {
    final fixture = jsonDecode(
      File('test/fixtures/health_daily_data.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    expect(fixture['channel'], HealthDailyDataChannelContract.channelName);
    expect(fixture['methods'], {
      'stepTotals': HealthDailyDataChannelContract.stepTotals,
      'heartRates': HealthDailyDataChannelContract.heartRates,
      'earliestSampleStart': HealthDailyDataChannelContract.earliestSampleStart,
      'readableHistoryStarts':
          HealthDailyDataChannelContract.readableHistoryStarts,
    });
    expect(fixture['keys'], {
      'startDay': HealthDailyDataChannelContract.keyStartDay,
      'endDay': HealthDailyDataChannelContract.keyEndDay,
      'nights': HealthDailyDataChannelContract.keyNights,
      'sources': HealthDailyDataChannelContract.keySources,
      'startMs': HealthDailyDataChannelContract.keyStartMs,
      'endMs': HealthDailyDataChannelContract.keyEndMs,
      'average': HealthDailyDataChannelContract.keyAverage,
      'lowest': HealthDailyDataChannelContract.keyLowest,
      'highest': HealthDailyDataChannelContract.keyHighest,
      'kinds': HealthDailyDataChannelContract.keyKinds,
    });
    expect(fixture['kinds'], [
      for (final kind in HealthMetricKind.values) kind.name,
    ]);
  });

  test('reads the steps of each day', () async {
    reply(() => {'2026-12-28': 8431, '2026-12-29': 6238});

    final totals = await dailyData.stepTotals(
      CalendarDay(2026, 12, 23),
      CalendarDay(2026, 12, 29),
    );

    expect(totals, {
      CalendarDay(2026, 12, 28): 8431,
      CalendarDay(2026, 12, 29): 6238,
    });
    expect(calls.single.arguments, {
      'startDay': '2026-12-23',
      'endDay': '2026-12-29',
    });
  });

  test('reads the heart rate of each night from its own source', () async {
    reply(
      () => [
        {'average': 52, 'lowest': 44.0, 'highest': 71},
        null,
      ],
    );
    final start = DateTime.utc(2026, 12, 28, 23);
    HealthNight night(String sourceId) => HealthNight(
      originApp: 'com.example.ring',
      originName: null,
      sourceId: sourceId,
      stages: [
        (
          phase: HealthSleepPhase.asleep,
          start: start,
          end: start.add(const Duration(hours: 7)),
        ),
      ],
    );

    final heartRates = await dailyData.heartRates([night('ring'), night('b')]);

    expect(heartRates, [(average: 52.0, lowest: 44.0, highest: 71.0), null]);
    expect((calls.single.arguments as Map)['nights'], [
      for (final source in ['ring', 'b'])
        {
          'sources': [source],
          'startMs': start.millisecondsSinceEpoch,
          'endMs': start.millisecondsSinceEpoch + 7 * 3600 * 1000,
        },
    ]);
  });

  test('asks nothing without nights', () async {
    expect(await dailyData.heartRates(const []), isEmpty);
    expect(calls, isEmpty);
  });

  test('reads where the data begins', () async {
    final start = DateTime.utc(2024, 2, 1);
    reply(() => start.millisecondsSinceEpoch);

    expect(
      await dailyData.earliestSampleStart({
        HealthMetricKind.steps,
        HealthMetricKind.sleep,
      }),
      start,
    );
    expect(calls.first.arguments, {
      'kinds': ['steps', 'sleep'],
    });

    reply(() => null);
    expect(
      await dailyData.earliestSampleStart({HealthMetricKind.steps}),
      isNull,
    );
  });

  test('reads where the readable history of each kind begins', () async {
    final start = DateTime.utc(2024, 2, 1);
    reply(() => {'sleep': start.millisecondsSinceEpoch});
    expect(await dailyData.readableHistoryStarts(), {
      HealthMetricKind.sleep: start,
    });

    reply(() => const <String, int>{});
    expect(await dailyData.readableHistoryStarts(), isEmpty);
  });

  test('fails like the health plugin', () async {
    reply(() => throw PlatformException(code: 'RATE_LIMIT_EXCEEDED'));

    await expectLater(
      dailyData.earliestSampleStart({HealthMetricKind.steps}),
      throwsA(
        isA<HealthException>().having((e) => e.isRetryable, 'retryable', true),
      ),
    );
  });
}
