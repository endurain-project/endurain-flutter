import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// The local day of [value] as the app's language writes it, without a time.
String formatLocalDate(BuildContext context, DateTime value) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMd(locale).format(value.toLocal());
}

/// The local day and time of [value] as the app's language writes them.
String formatLocalDateTime(
  BuildContext context,
  DateTime value, {
  bool includeSeconds = false,
}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final formatter = includeSeconds
      ? DateFormat.yMd(locale).add_jms()
      : DateFormat.yMd(locale).add_jm();
  return formatter.format(value.toLocal());
}
