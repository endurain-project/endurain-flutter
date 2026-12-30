import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Writes days as the app's language does, with the year only when it is not
/// the current one.
class HealthDayLabels {
  HealthDayLabels.of(BuildContext context, this.today)
    : _l10n = AppLocalizations.of(context)!;

  final AppLocalizations _l10n;
  final CalendarDay today;

  String get _locale => _l10n.localeName;

  bool _isThisYear(CalendarDay day) => day.year == today.year;

  /// "Today", "Yesterday", or a weekday and date such as "Mon, Dec 28".
  String day(CalendarDay day) => switch (today.differenceInDays(day)) {
    0 => _l10n.healthToday,
    1 => _l10n.healthYesterday,
    _ =>
      (_isThisYear(day)
              ? DateFormat.MMMEd(_locale)
              : DateFormat.yMMMEd(_locale))
          .format(day.localStart),
  };

  /// A date without its weekday, such as "Dec 28".
  String date(CalendarDay day) =>
      (_isThisYear(day) ? DateFormat.MMMd(_locale) : DateFormat.yMMMd(_locale))
          .format(day.localStart);

  /// The number of the day in its month.
  String dayOfMonth(CalendarDay day) =>
      DateFormat.d(_locale).format(day.localStart);

  /// A month, such as "Dec 2026".
  String month(CalendarDay day) =>
      DateFormat.yMMM(_locale).format(day.localStart);

  /// From [first] to [last], such as "Dec 23 – Dec 29".
  String period(CalendarDay first, CalendarDay last) =>
      first == last ? date(first) : '${date(first)} \u2013 ${date(last)}';
}
