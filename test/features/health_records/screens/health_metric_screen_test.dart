import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/screens/bowel_movements_screen.dart';
import 'package:endurain/features/health_records/screens/health_metric_screen.dart';
import 'package:endurain/features/health_records/screens/health_night_screen.dart';
import 'package:endurain/features/health_records/widgets/health_chart.dart';
import 'package:endurain/features/health_records/widgets/health_day_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_target_sheet.dart';
import 'package:endurain/features/health_records/widgets/sleep_sheet.dart';
import 'package:endurain/features/health_records/widgets/sleep_stage_chart.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../../helpers/device_locale.dart';
import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  final l10n = AppLocalizationsEn();
  late FakeHealthServer server;

  DateTime now() => DateTime(2026, 12, 29, 9, 41);

  setUp(() async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    useDeviceLocale(metricDeviceLocale);
    server = await FakeHealthServer.start();
    server.now = now;
  });
  tearDown(PlatformUtils.debugResetOverrides);

  Future<void> open(WidgetTester tester, HealthMetric metric) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: HealthMetricScreen(
          metric: metric,
          controllers: server.controllers,
          now: now,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> stepsDay(String day, int steps, {int others = 0}) =>
      dayJson(day, [
        recordJson({'steps': steps}, day: day),
        for (var i = 0; i < others; i++)
          recordJson({'steps': 1}, day: day, id: 'other-$i'),
      ]);

  void serveSteps() {
    server.answers['GET /health/steps/chart'] = chartJson({
      '2026-12-23': 7000,
      '2026-12-27': 11204,
      '2026-12-28': 8431,
      '2026-12-29': 6238,
    });
    server.answers['GET /health/steps/days'] = pageJson([
      stepsDay('2026-12-29', 6238),
      stepsDay('2026-12-28', 8431, others: 1),
    ]);
    server.answers['GET /health/targets'] = targetsJson({'steps': 8000});
  }

  for (final isApple in [false, true]) {
    testWidgets('steps: average, chart, figures and days, '
        '${isApple ? 'cupertino' : 'material'}', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      serveSteps();
      await open(tester, HealthMetric.steps);

      expect(find.text(l10n.healthAveragePerDay('Dec 23 – Dec 29')), findsOne);
      expect(find.text('8,218'), findsOne);
      expect(find.byType(HealthChart), findsOne);
      expect(find.text('11,204'), findsOne);
      expect(find.text(l10n.healthBestDay), findsOne);
      expect(find.text('2 of 4'), findsOne);
      expect(find.text(l10n.healthToday), findsOne);
      expect(find.text('Endurain Mobile'), findsOne);
      expect(find.text('Endurain Mobile · 1 more source'), findsOne);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a finger on the chart shows that day until it is let go', (
    tester,
  ) async {
    serveSteps();
    await open(tester, HealthMetric.steps);
    final chart = tester.getRect(find.byType(HealthChart));

    final gesture = await tester.startGesture(
      chart.topLeft + const Offset(4, 60),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Wed, Dec 23'), findsOne);
    expect(find.text('7,000'), findsOne);

    await gesture.moveBy(const Offset(30, 0));
    await gesture.moveBy(Offset(chart.width, 0));
    await tester.pump();
    expect(find.text('6,238'), findsNWidgets(2));

    await gesture.up();
    await tester.pump();
    expect(find.text('8,218'), findsOne);
  });

  testWidgets('the chart tells screen readers what it shows', (tester) async {
    final semantics = tester.ensureSemantics();
    serveSteps();
    await open(tester, HealthMetric.steps);

    expect(
      find.bySemanticsLabel(
        l10n.healthChartSummary(
          'Steps',
          'Dec 23 – Dec 29',
          '8,218',
          '6,238',
          '11,204',
        ),
      ),
      findsOne,
    );
    semantics.dispose();
  });

  testWidgets('another range asks the server and says when it averages', (
    tester,
  ) async {
    serveSteps();
    await open(tester, HealthMetric.steps);
    server.answers['GET /health/steps/chart'] = chartJson({
      '2024-01-01': 7000,
      '2024-01-08': 9000,
    }, bucket: 'week');

    await tester.tap(find.text(l10n.healthRangeAll));
    await tester.pumpAndSettle();

    expect(server.log, contains('GET /health/steps/chart?interval=all_time'));
    expect(find.text(l10n.healthWeeklyAverages), findsOne);
    expect(find.text(l10n.healthBestWeek), findsOne);
    expect(find.text(l10n.healthDaysOnTarget), findsNothing);
    // The weeks count alike, whatever days they have.
    expect(find.text(l10n.healthAverageOver('Jan 1, 2024 – Dec 29')), findsOne);
  });

  testWidgets('weight: the latest value, the change and the body', (
    tester,
  ) async {
    server.answers['GET /health/weight/chart'] = chartJson({
      '2026-12-01': 72.1,
      '2026-12-28': 70.4,
    });
    server.answers['GET /health/weight/days'] = pageJson([
      dayJson('2026-12-28', [
        recordJson({
          'weight_kg': 70.4,
          'bmi': 22.47,
          'body_fat_percent': 17.8,
        }, day: '2026-12-28'),
      ]),
    ]);
    await open(tester, HealthMetric.weight);

    expect(find.text(l10n.healthLatest('Yesterday')), findsOne);
    expect(find.text('70.4 kg'), findsNWidgets(2));
    expect(find.text('\u22121.7 kg'), findsOne);
    expect(find.text('22.5'), findsOne);
    expect(find.text('17.8%'), findsOne);
  });

  group('weight over weeks', () {
    setUp(
      () => server.answers['GET /health/weight/chart'] = chartJson({
        '2026-12-14': 72.1,
        '2026-12-21': 71.3,
      }, bucket: 'week'),
    );

    testWidgets('still names the latest one', (tester) async {
      server.answers['GET /health/weight/days'] = pageJson([
        dayJson('2026-12-28', [
          recordJson({'weight_kg': 70.4}, day: '2026-12-28'),
        ]),
      ]);
      await open(tester, HealthMetric.weight);

      expect(find.text(l10n.healthLatest('Yesterday')), findsOne);
      // Below the chart too, in its day.
      expect(find.text('70.4 kg'), findsNWidgets(2));
    });

    testWidgets('is their average without a record', (tester) async {
      await open(tester, HealthMetric.weight);

      expect(find.text('71.7 kg'), findsOne);
      expect(find.textContaining('Latest'), findsNothing);
    });
  });

  testWidgets('a range without data says so and keeps the other ranges', (
    tester,
  ) async {
    await open(tester, HealthMetric.water);

    expect(find.text(l10n.healthNoRecords), findsOne);
    expect(find.text(l10n.healthRangeAll), findsOne);
  });

  testWidgets('says when the server shows fewer days', (tester) async {
    server.answers['GET /profile/limits'] = {'health_detail_days': 5};
    await open(tester, HealthMetric.water);

    expect(find.text(l10n.healthLimitedDays(5)), findsOne);
  });

  testWidgets('loads more days, and says why when it cannot', (tester) async {
    serveSteps();
    server.answers['GET /health/steps/days'] = pageJson([
      stepsDay('2026-12-29', 6238),
    ], next: 2);
    await open(tester, HealthMetric.steps);
    server.isOffline = true;
    await tester.tap(find.text(l10n.activityHistoryLoadMore));
    await tester.pumpAndSettle();
    expect(find.text(l10n.errorNetworkUnavailable), findsOne);
    await tester.tap(find.text(l10n.ok));
    await tester.pumpAndSettle();

    server.isOffline = false;
    server.answers['GET /health/steps/days'] = pageJson([
      stepsDay('2026-12-20', 321),
    ]);
    await tester.tap(find.text(l10n.activityHistoryLoadMore));
    await tester.pumpAndSettle();
    expect(find.text('321'), findsOne);
    expect(find.text(l10n.activityHistoryLoadMore), findsNothing);
  });

  testWidgets('a night opens with its stages on the clock of where it was '
      'slept', (tester) async {
    server.answers['GET /health/sleep/chart'] = chartJson({
      '2026-12-29': 21060,
    });
    server.answers['GET /health/sleep/days'] = pageJson([
      dayJson('2026-12-29', [
        nightJson()
          ..remove('sleep_stages')
          ..['has_sleep_stages'] = true,
      ]),
    ]);
    server.answers['GET /health/sleep/night-1'] = nightJson();
    final semantics = tester.ensureSemantics();
    await open(tester, HealthMetric.sleep);
    await tester.tap(find.text(l10n.healthToday));
    await tester.pumpAndSettle();

    expect(find.byType(HealthNightScreen), findsOne);
    expect(find.byType(SleepStageChart), findsOne);
    // Slept nine hours east of Greenwich.
    expect(
      find.textContaining(RegExp(r'Asleep, 8:32\sAM to 2:34\sPM')),
      findsOne,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'Sleep stages, 8:32\sAM to 11:25\sAM')),
      findsOne,
    );
    expect(find.text(l10n.healthSleepScoreByEndurain('72')), findsOne);
    expect(find.text('24%'), findsOne);
    expect(find.text('3 times'), findsOne);
    expect(find.text('63 bpm'), findsOne);
    expect(find.text('56 to 95'), findsOne);
    expect(find.text('95.2%'), findsOne);
    expect(find.text('Lowest 89%'), findsOne);
    expect(find.text(l10n.healthHrvBalanced), findsOne);
    expect(find.text('+0.4 °C'), findsOne);
    semantics.dispose();
  });

  testWidgets('bowel movements list their entries', (tester) async {
    server.answers['GET /health/poop/chart'] = chartJson({'2026-12-29': 1});
    server.answers['GET /health/poop'] = pageJson([bowelMovementJson()]);
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: BowelMovementsScreen(controllers: server.controllers, now: now),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(l10n.healthEntries), 200);

    expect(find.text('Bristol type 4 · Light brown'), findsOne);
  });

  testWidgets('a day opens what every source says of it', (tester) async {
    serveSteps();
    await open(tester, HealthMetric.steps);
    await tester.tap(find.text(l10n.healthYesterday));
    await tester.pumpAndSettle();

    expect(find.byType(HealthDaySheet), findsOne);
  });

  testWidgets('an entry logged here shows at once', (tester) async {
    server.answers['POST /health/steps'] = (_) {
      serveSteps();
      return <String, Object?>{};
    };
    await open(tester, HealthMetric.steps);
    expect(find.text(l10n.healthNoRecords), findsOne);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(AdaptiveTextFormField), '6238');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    expect(find.text('6,238'), findsOne);
  });

  testWidgets('the flag sets the target', (tester) async {
    await open(tester, HealthMetric.weight);
    await tester.tap(find.byIcon(Icons.flag_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(HealthTargetSheet), findsOne);
  });

  testWidgets('what only a device measures is not logged', (tester) async {
    await open(tester, HealthMetric.overnightHrv);

    expect(find.byIcon(Icons.add), findsNothing);
    expect(find.byIcon(Icons.flag_outlined), findsNothing);
  });

  testWidgets('a night deleted from its sources closes its page', (
    tester,
  ) async {
    final days = pageJson([
      dayJson('2026-12-29', [nightJson()]),
    ]);
    server.answers['GET /health/sleep/chart'] = chartJson({
      '2026-12-29': 21060,
    });
    server.answers['GET /health/sleep/days'] = days;
    server.answers['GET /health/sleep/night-1'] = nightJson();
    server.answers['DELETE /health/sleep/night-1'] = (_) {
      server.answers.remove('GET /health/sleep/night-1');
      server.answers['GET /health/sleep/days'] = pageJson([]);
      return http.Response('', 204);
    };
    await open(tester, HealthMetric.sleep);
    await tester.tap(find.text(l10n.healthToday));
    await tester.pumpAndSettle();
    expect(find.byType(HealthNightScreen), findsOne);

    final source = find.text('Endurain Mobile');
    await tester.ensureVisible(source);
    await tester.tap(source);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.healthDelete));
    await tester.pumpAndSettle();

    expect(find.byType(HealthDaySheet), findsNothing);
    expect(find.byType(HealthNightScreen), findsNothing);
    expect(find.byType(HealthMetricScreen), findsOne);
    expect(tester.takeException(), isNull);
  });

  testWidgets('what is left of the day of a deleted night can be seen to '
      'before its page closes', (tester) async {
    server.answers['GET /health/sleep/chart'] = chartJson({
      '2026-12-29': 21060,
    });
    server.answers['GET /health/sleep/days'] = pageJson([
      dayJson('2026-12-29', [nightJson(), nightJson(id: 'night-2')]),
    ]);
    server.answers['GET /health/sleep/night-1'] = nightJson();
    server.answers['DELETE /health/sleep/night-1'] = (_) {
      server.answers.remove('GET /health/sleep/night-1');
      server.answers['GET /health/sleep/days'] = pageJson([
        dayJson('2026-12-29', [nightJson(id: 'night-2')]),
      ]);
      return http.Response('', 204);
    };
    await open(tester, HealthMetric.sleep);
    await tester.tap(find.text(l10n.healthToday));
    await tester.pumpAndSettle();
    final source = find.text('Endurain Mobile');
    await tester.ensureVisible(source);
    await tester.tap(source);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.healthDelete));
    await tester.pumpAndSettle();

    expect(find.byType(HealthDaySheet), findsOne);
    await tester.tap(find.text(l10n.healthLogMetric(l10n.healthMetricSleep)));
    await tester.pumpAndSettle();
    expect(find.byType(SleepSheet), findsOne);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(SleepSheet), findsNothing);
    expect(find.byType(HealthNightScreen), findsNothing);
    expect(find.byType(HealthMetricScreen), findsOne);
    expect(tester.takeException(), isNull);
  });
}
