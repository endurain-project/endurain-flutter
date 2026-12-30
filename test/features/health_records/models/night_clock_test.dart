import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/models/night_clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../health_records_json.dart';

void main() {
  SleepRecord night(Map<String, dynamic> values) =>
      SleepRecord.fromJson(nightJson(values: values));

  // A phone in the zone of the night tells the same clock in its own time.
  String wall(DateTime clock) => clock.toIso8601String().substring(0, 16);

  test('is the clock where the night was slept', () {
    // Nine hours ahead, and no phone runs these tests at 08:59:40.
    final clock = NightClock.of(
      night({'sleep_start_time_gmt': '2026-12-28T23:32:20Z'}),
    );

    expect(wall(clock.at(DateTime.utc(2026, 12, 29, 1))), '2026-12-29T10:00');
    expect(
      clock.startInstant(DateTime.utc(2026, 12, 29, 8, 32)),
      DateTime.utc(2026, 12, 28, 23, 32),
    );
  });

  test('changes during the night when it did there', () {
    // Sydney, from ten to eleven hours ahead.
    final clock = NightClock.of(
      night({
        'sleep_start_time_gmt': '2026-10-03T13:00:00Z',
        'sleep_end_time_gmt': '2026-10-03T20:00:00Z',
        'sleep_start_time_local': '2026-10-03T23:00:00',
        'sleep_end_time_local': '2026-10-04T07:00:00',
      }),
    );

    expect(wall(clock.at(DateTime.utc(2026, 10, 3, 13))), '2026-10-03T23:00');
    expect(wall(clock.at(DateTime.utc(2026, 10, 3, 20))), '2026-10-04T07:00');
    expect(
      clock.startInstant(DateTime.utc(2026, 10, 3, 22, 30)),
      DateTime.utc(2026, 10, 3, 12, 30),
    );
    expect(
      clock.endInstant(DateTime.utc(2026, 10, 4, 6)),
      DateTime.utc(2026, 10, 3, 19),
    );
    // Both before the clock changed.
    expect(
      clock.endInstant(DateTime.utc(2026, 10, 4, 1)),
      DateTime.utc(2026, 10, 3, 15),
    );
    // And both after it.
    expect(
      clock.startInstant(DateTime.utc(2026, 10, 4, 5)),
      DateTime.utc(2026, 10, 3, 18),
    );
  });

  test('ends a night at the last instant the clock shows a time', () {
    // Lisbon, from one hour ahead to none at one o'clock UTC.
    Duration lisbon(DateTime instant) =>
        instant.isBefore(DateTime.utc(2026, 10, 25, 1))
        ? const Duration(hours: 1)
        : Duration.zero;
    // Lord Howe Island, put back by half an hour.
    Duration lordHowe(DateTime instant) =>
        instant.isBefore(DateTime.utc(2026, 4, 4, 15))
        ? const Duration(hours: 11)
        : const Duration(hours: 10, minutes: 30);

    for (final (offsetAt, instant, last) in [
      // Shown twice: 1:30 and 1:45.
      (
        lisbon,
        DateTime.utc(2026, 10, 25, 0, 30),
        DateTime.utc(2026, 10, 25, 1, 30),
      ),
      (
        lordHowe,
        DateTime.utc(2026, 4, 4, 14, 45),
        DateTime.utc(2026, 4, 4, 15, 15),
      ),
      // Shown once: before, after and at the end of the repeated hour.
      for (final once in [
        DateTime.utc(2026, 10, 24, 23, 59),
        DateTime.utc(2026, 10, 25, 1, 30),
        DateTime.utc(2026, 10, 25, 2),
      ])
        (lisbon, once, once),
    ]) {
      expect(NightClock.lastShowing(instant, offsetAt), last);
    }
  });

  test('tells apart the times the phone shows twice, where it does', () {
    for (
      var end = DateTime.utc(2026);
      end.year == 2026;
      end = end.add(const Duration(minutes: 15))
    ) {
      final clock = end.toLocal();
      final shown = DateTime.utc(
        clock.year,
        clock.month,
        clock.day,
        clock.hour,
        clock.minute,
      );
      final phone = NightClock.of(null);
      expect(phone.startInstant(shown).isAfter(end), isFalse);
      expect(phone.endInstant(shown).isBefore(end), isFalse);
    }
  });

  test('is the phone\'s without a night, or one that does not say', () {
    final untold = night({
      'sleep_start_time_local': null,
      'sleep_end_time_local': null,
    });
    final instant = DateTime.utc(2026, 7, 1, 12);
    for (final clock in [NightClock.of(null), NightClock.of(untold)]) {
      expect(clock.at(instant), instant.toLocal());
      expect(
        clock.endInstant(DateTime.utc(2026, 7, 1, 7)),
        DateTime(2026, 7, 1, 7).toUtc(),
      );
    }
  });
}
