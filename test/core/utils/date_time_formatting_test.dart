import 'package:endurain/core/localization/app_locales.dart';
import 'package:endurain/core/utils/date_time_formatting.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<BuildContext> pumpLocale(WidgetTester tester, Locale locale) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (inner) {
            context = inner;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return context;
  }

  final value = DateTime(2026, 12, 5, 15, 4, 9);

  for (final (locale, date, time) in [
    (const Locale('en'), '12/5/2026', '3:04 PM'),
    (const Locale('de'), '5.12.2026', '15:04'),
  ]) {
    testWidgets('formats dates in the app language ($locale)', (tester) async {
      final context = await pumpLocale(tester, locale);

      expect(formatLocalDate(context, value), date);
      // intl may put a narrow no-break space before AM and PM.
      expect(
        formatLocalDateTime(context, value).replaceAll('\u202f', ' '),
        '$date $time',
      );
    });
  }

  testWidgets('formats a UTC time as the day it is locally', (tester) async {
    final context = await pumpLocale(tester, const Locale('en'));

    // One of these is on another day in UTC wherever the test runs, except
    // where local time is UTC.
    for (final local in [
      DateTime(2026, 12, 5, 0, 1),
      DateTime(2026, 12, 5, 23, 59),
    ]) {
      expect(formatLocalDate(context, local.toUtc()), '12/5/2026');
    }
  });
}
