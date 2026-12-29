/// A day of the calendar, without a time or a time zone.
///
/// Health records belong to a day as the server and the health stores name
/// it (`2026-12-29`). A [DateTime] would tie it to a time zone, and adding 24
/// hours to a local midnight lands on the wrong day when the clocks change.
class CalendarDay implements Comparable<CalendarDay> {
  /// The day [year]-[month]-[day]; a [day] outside the month rolls over, as
  /// in [DateTime.utc].
  CalendarDay(int year, int month, int day)
    : _midnightUtc = DateTime.utc(year, month, day);

  /// The day [instant] falls on where the phone is now.
  factory CalendarDay.ofLocal(DateTime instant) {
    final local = instant.toLocal();
    return CalendarDay(local.year, local.month, local.day);
  }

  static final RegExp _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Reads `yyyy-mm-dd`, or returns `null` for anything else.
  static CalendarDay? tryParse(Object? value) {
    if (value is! String) return null;
    final match = _pattern.firstMatch(value);
    if (match == null) return null;
    final day = CalendarDay(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
    // A day such as 2026-02-31 rolls over into the next month.
    return day.toString() == value ? day : null;
  }

  final DateTime _midnightUtc;

  int get year => _midnightUtc.year;
  int get month => _midnightUtc.month;
  int get day => _midnightUtc.day;

  /// The day [count] days later, or earlier when negative.
  CalendarDay addDays(int count) => CalendarDay(year, month, day + count);

  /// How many days this one is after [other]; negative when it is before.
  int differenceInDays(CalendarDay other) =>
      _midnightUtc.difference(other._midnightUtc).inDays;

  bool isAfter(CalendarDay other) => compareTo(other) > 0;
  bool isBefore(CalendarDay other) => compareTo(other) < 0;

  /// The instant this day starts where the phone is now.
  DateTime get localStart => DateTime(year, month, day);

  @override
  int compareTo(CalendarDay other) =>
      _midnightUtc.compareTo(other._midnightUtc);

  @override
  bool operator ==(Object other) =>
      other is CalendarDay && other._midnightUtc == _midnightUtc;

  @override
  int get hashCode => _midnightUtc.hashCode;

  /// `yyyy-mm-dd`, as the server writes it.
  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}
