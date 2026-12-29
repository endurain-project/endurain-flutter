import 'package:endurain/core/models/calendar_day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads and writes the day as the server does', () {
    final day = CalendarDay.tryParse('2026-12-29')!;
    expect((day.year, day.month, day.day), (2026, 12, 29));
    expect(day.toString(), '2026-12-29');
  });

  test('refuses what is not a day', () {
    for (final value in [
      null,
      20261229,
      '',
      '2026-12-29T00:00:00',
      '2026-02-31',
      '2026-13-01',
    ]) {
      expect(CalendarDay.tryParse(value), isNull, reason: '$value');
    }
  });

  test('counts days across months, years and clock changes', () {
    expect(CalendarDay(2026, 12, 29).addDays(3), CalendarDay(2027, 1, 1));
    expect(CalendarDay(2027, 3, 1).addDays(-1), CalendarDay(2027, 2, 28));
    // The clocks change in Europe on 2027-03-28.
    expect(
      CalendarDay(2027, 3, 29).differenceInDays(CalendarDay(2027, 3, 27)),
      2,
    );
  });

  test('takes the day of an instant where the phone is', () {
    final instant = DateTime(2026, 12, 29, 23, 59);
    expect(CalendarDay.ofLocal(instant), CalendarDay(2026, 12, 29));
    expect(CalendarDay.ofLocal(instant.toUtc()), CalendarDay(2026, 12, 29));
    expect(CalendarDay(2026, 12, 29).localStart, DateTime(2026, 12, 29));
  });

  test('orders and compares by day', () {
    final earlier = CalendarDay(2026, 12, 28);
    final later = CalendarDay(2026, 12, 29);
    expect(later.isAfter(earlier), isTrue);
    expect(earlier.isBefore(later), isTrue);
    expect({earlier, CalendarDay(2026, 12, 28)}, hasLength(1));
  });
}
