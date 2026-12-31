import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_sample.dart';
import 'package:endurain/features/health/services/health_night_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Minutes after 28 December, 22:00 where the phone is.
  DateTime at(int minutes) =>
      DateTime(2026, 12, 28, 22).add(Duration(minutes: minutes));

  HealthSleepSample sample(
    HealthSleepPhase phase,
    int from,
    int to, {
    String app = 'com.example.ring',
    String? sourceId,
  }) => HealthSleepSample(
    phase: phase,
    start: at(from),
    end: at(to),
    sourceId: sourceId ?? app,
    originApp: app,
  );

  test('puts the separate samples of a night together', () {
    final night = longestNights([
      sample(HealthSleepPhase.rem, 200, 260),
      sample(HealthSleepPhase.light, 0, 100),
      sample(HealthSleepPhase.deep, 100, 180),
      sample(HealthSleepPhase.awake, 180, 190),
      sample(HealthSleepPhase.light, 190, 200),
    ]).single;

    expect(night.start, at(0).toUtc());
    expect(night.end, at(260).toUtc());
    expect(night.day, CalendarDay(2026, 12, 29));
    expect(night.hasStages, isTrue);
    expect(night.asleepSeconds, 250 * 60);
    expect(night.secondsOf(HealthSleepPhase.light), 110 * 60);
    expect(night.secondsOf(HealthSleepPhase.deep), 80 * 60);
    expect(night.secondsOf(HealthSleepPhase.rem), 60 * 60);
    expect(night.secondsOf(HealthSleepPhase.awake), 10 * 60);
    expect(night.awakeCount, 1);
  });

  test('a gap of more than two hours begins another sleep', () {
    final whole = longestNights([
      sample(HealthSleepPhase.asleep, 0, 120),
      sample(HealthSleepPhase.asleep, 240, 400),
    ]).single;
    expect(whole.asleepSeconds, 280 * 60);

    final split = longestNights([
      sample(HealthSleepPhase.asleep, 0, 90),
      sample(HealthSleepPhase.asleep, 241, 400),
    ]);
    // The first ended before midnight, so each is the longest of its own day.
    expect(
      {for (final night in split) night.day: night.asleepSeconds},
      {CalendarDay(2026, 12, 28): 90 * 60, CalendarDay(2026, 12, 29): 159 * 60},
    );
  });

  test('leaves the naps of a day out', () {
    final nights = longestNights([
      sample(HealthSleepPhase.asleep, 60, 480),
      sample(HealthSleepPhase.asleep, 960, 1020),
    ]);

    expect(nights.single.asleepSeconds, 420 * 60);
  });

  test('keeps one night of each app', () {
    final nights = longestNights([
      sample(HealthSleepPhase.asleep, 0, 400),
      sample(HealthSleepPhase.asleep, 10, 420, app: 'com.example.watch'),
    ]);

    expect(
      {for (final night in nights) night.originApp: night.asleepSeconds},
      {'com.example.ring': 400 * 60, 'com.example.watch': 410 * 60},
    );
  });

  test('takes the longest night of two devices of one app, not their sum', () {
    final night = longestNights([
      sample(HealthSleepPhase.asleep, 0, 300, sourceId: 'old'),
      sample(HealthSleepPhase.light, 0, 420, sourceId: 'new'),
    ]).single;

    expect(night.sourceId, 'new');
    expect(night.asleepSeconds, 420 * 60);
  });

  test('counts overlapping samples once, by the most exact stage', () {
    final night = longestNights([
      sample(HealthSleepPhase.asleep, 0, 300),
      sample(HealthSleepPhase.deep, 60, 120),
      sample(HealthSleepPhase.light, 100, 200),
      sample(HealthSleepPhase.awake, 150, 160),
    ]).single;

    expect(night.asleepSeconds, 290 * 60);
    expect(night.secondsOf(HealthSleepPhase.deep), 60 * 60);
    expect(night.secondsOf(HealthSleepPhase.light), 70 * 60);
    expect(night.awakeCount, 1);
  });

  test('a night begins with sleep and ends with it', () {
    final night = longestNights([
      sample(HealthSleepPhase.awake, 0, 20),
      sample(HealthSleepPhase.light, 20, 400),
      sample(HealthSleepPhase.awake, 400, 430),
    ]).single;

    expect(night.start, at(20).toUtc());
    expect(night.end, at(400).toUtc());
    expect(night.awakeCount, 0);
  });

  test('time in bed or awake alone is no night', () {
    expect(
      longestNights([
        sample(HealthSleepPhase.inBed, 0, 480),
        sample(HealthSleepPhase.awake, 100, 110),
      ]),
      isEmpty,
    );
  });

  test('measures the time slept when the clocks change', () {
    // In most of Europe, 28 March 2027 has 23 hours.
    final start = DateTime(2027, 3, 27, 23);
    final night = longestNights([
      HealthSleepSample(
        phase: HealthSleepPhase.asleep,
        start: start,
        end: start.add(const Duration(hours: 8)),
        sourceId: 'ring',
        originApp: 'com.example.ring',
      ),
    ]).single;

    expect(night.asleepSeconds, 8 * 3600);
    expect(night.day, CalendarDay(2027, 3, 28));
  });
}
