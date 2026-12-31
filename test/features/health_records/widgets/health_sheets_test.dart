import 'dart:convert';

import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/health_records/models/bowel_movement.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/widgets/health_form_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_sheets.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../../helpers/device_locale.dart';
import '../../../helpers/signed_in_api_client.dart';
import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  final l10n = AppLocalizationsEn();
  late FakeHealthServer server;
  late int orderOpened;

  DateTime now() => DateTime(2026, 12, 29, 9, 41);

  setUp(() async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    useDeviceLocale(metricDeviceLocale);
    server = await FakeHealthServer.start();
    server.now = now;
    orderOpened = 0;
    for (final list in ['steps', 'weight', 'water', 'sleep', 'poop']) {
      server.answers['POST /health/$list'] = <String, Object?>{};
      server.answers['PATCH /health/$list/own'] = <String, Object?>{};
      server.answers['DELETE /health/$list/own'] = http.Response('', 204);
    }
    server.answers['POST /health/fasting'] = <String, Object?>{};
    server.answers['PATCH /health/targets'] = <String, Object?>{};
    server.answers['GET /health/data-sources'] = pageJson([
      sourceJson(),
      sourceJson(id: 'source-manual', kind: 'manual'),
    ]);
  });
  tearDown(PlatformUtils.debugResetOverrides);

  Future<void> show(
    WidgetTester tester,
    Future<void> Function(BuildContext context, HealthSheets sheets) open,
  ) async {
    tester.view.physicalSize = const Size(400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: Builder(
          builder: (context) => Center(
            child: AdaptiveButton(
              label: 'open',
              onPressed: () =>
                  open(context, HealthSheets(server.controllers, now: now)),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> log(WidgetTester tester, HealthMetric metric) =>
      show(tester, (context, sheets) => sheets.log(context, metric));

  Finder field(String label) => find.byWidgetPredicate(
    (widget) => widget is AdaptiveTextFormField && widget.label == label,
  );

  /// The hours, or the minutes, of the length called [label].
  Finder durationField(String label, String part) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(FormField<void>))
        .first,
    matching: field(part),
  );

  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  void serveDay(String list, List<Map<String, dynamic>> records) =>
      server.answers['GET /health/$list/days'] = pageJson([
        dayJson('2026-12-29', records),
      ]);

  Map<String, dynamic> own(Map<String, dynamic> values) => recordJson(
    values,
    id: 'own',
    source: 'manual',
    sourceId: 'source-manual',
  );

  Object? lastWrite() => jsonDecode(
    server.requests.lastWhere((request) => request.method != 'GET').body,
  );

  for (final isApple in [false, true]) {
    final platform = isApple ? 'cupertino' : 'material';

    testWidgets('weight is logged for today, $platform', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      await log(tester, HealthMetric.weight);
      expect(find.text(l10n.healthToday), findsOne);

      await tap(tester, l10n.save);
      expect(find.text(l10n.healthFieldRequired), findsOne);
      expect(server.writes, isEmpty);

      await tester.enterText(
        field(l10n.healthFieldUnit(l10n.healthMetricWeight, 'kg')),
        '70,4',
      );
      await tap(tester, l10n.healthAddComposition);
      await tester.enterText(
        field(l10n.healthFieldUnit(l10n.healthBodyFat, '%')),
        '18.2',
      );
      await tap(tester, l10n.save);

      expect(server.writes, ['POST /health/weight']);
      expect(lastWrite(), {
        'date': '2026-12-29',
        'weight_kg': 70.4,
        'body_fat_percent': 18.2,
      });
      expect(find.byType(HealthFormSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('water goes on top of the total there is, $platform', (
      tester,
    ) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      serveDay('water', [
        recordJson({'amount_ml': 1250.0}),
      ]);
      await log(tester, HealthMetric.water);
      expect(
        find.text(l10n.healthWaterNow('1,250 ml', 'Endurain Mobile')),
        findsOne,
      );
      expect(find.text(l10n.healthOwnEntryNote('Endurain Mobile')), findsOne);

      await tap(tester, '+250');
      await tap(tester, l10n.healthSaveValue('1,500 ml'));

      expect(server.writes, ['POST /health/water']);
      expect(lastWrite(), {'date': '2026-12-29', 'amount_ml': 1500.0});
      expect(tester.takeException(), isNull);
    });

    testWidgets('a night is logged by its times, $platform', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      await log(tester, HealthMetric.sleep);
      for (final label in [l10n.healthFellAsleep, l10n.healthWokeUp]) {
        await tap(tester, label);
        await tap(tester, l10n.ok);
      }
      expect(find.text('11:00\u202fPM'), findsOne);
      expect(find.text('7:00\u202fAM'), findsOne);

      await tap(tester, l10n.healthAddStages);
      await tester.enterText(
        durationField(l10n.healthStageAwake, l10n.healthMinutes),
        '30',
      );
      await tester.pumpAndSettle();
      await tap(tester, l10n.save);

      expect(lastWrite(), {
        'date': '2026-12-29',
        'sleep_start_time_local': '2026-12-28T23:00:00',
        'sleep_end_time_local': '2026-12-29T07:00:00',
        'sleep_start_time_gmt': DateTime(
          2026,
          12,
          28,
          23,
        ).toUtc().toIso8601String(),
        'sleep_end_time_gmt': DateTime(
          2026,
          12,
          29,
          7,
        ).toUtc().toIso8601String(),
        'total_sleep_seconds': 27000,
        'awake_sleep_seconds': 1800,
      });
      expect(tester.takeException(), isNull);
    });

    testWidgets('a bowel movement is logged with its type, $platform', (
      tester,
    ) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      await log(tester, HealthMetric.bowelMovements);
      await tap(tester, l10n.healthStoolType);
      await tap(tester, l10n.healthBristol4);
      await tap(tester, l10n.healthStoolColor);
      await tap(tester, l10n.healthStoolBrown);
      await tester.enterText(field(l10n.healthNotes), ' fine ');
      await tap(tester, l10n.save);

      expect(lastWrite(), {
        'date_time': now().toUtc().toIso8601String(),
        'bristol_type': 'type_4',
        'color': 'brown',
        'notes': 'fine',
      });
      expect(tester.takeException(), isNull);
    });

    testWidgets('a fast starts with a protocol, $platform', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      await log(tester, HealthMetric.fasting);
      await tap(tester, l10n.healthFastType);
      await tap(tester, '18:6');
      await tap(tester, l10n.healthStartFast);

      expect(lastWrite(), {
        'fasting_type': '18:6',
        'target_duration_seconds': 18 * 3600,
        'fast_start_time': now().toUtc().toIso8601String(),
      });
      expect(tester.takeException(), isNull);
    });

    testWidgets('a target is set and removed, $platform', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      server.answers['GET /health/targets'] = targetsJson({
        'steps': 8000,
        'sleep_seconds': 28800,
      });
      await show(
        tester,
        (context, sheets) => sheets.setTarget(context, HealthMetric.steps),
      );
      expect(find.text('8000'), findsOne);
      await tester.enterText(field(l10n.healthTargetPerDay), '');
      await tap(tester, l10n.save);
      expect(lastWrite(), {'steps': null});

      await show(
        tester,
        (context, sheets) => sheets.setTarget(context, HealthMetric.sleep),
      );
      await tester.enterText(field(l10n.healthMinutes), '30');
      await tap(tester, l10n.save);
      expect(lastWrite(), {'sleep_seconds': 30600});
      expect(tester.takeException(), isNull);
    });

    testWidgets('a day shows its sources and what is used, $platform', (
      tester,
    ) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      serveDay('steps', [
        own({'steps': 9000}),
        recordJson({'steps': 7531}, id: 'imported'),
      ]);
      server.answers['DELETE /health/steps/imported'] = http.Response('', 204);
      await show(
        tester,
        (context, sheets) => sheets.showDay(
          context,
          HealthMetric.steps,
          CalendarDay(2026, 12, 29),
          onOrderSources: () => orderOpened++,
        ),
      );
      expect(find.text('9,000'), findsOne);
      expect(find.text('7,531'), findsOne);
      expect(find.text(l10n.healthUsed), findsOne);
      expect(find.text(l10n.healthDaySourcesNote), findsOne);

      serveDay('steps', [
        own({'steps': 9000}),
      ]);
      final delete = find.byWidgetPredicate(
        (widget) =>
            widget is AdaptiveBarButton &&
            widget.label == l10n.healthDeleteEntry,
      );
      await tester.tap(delete.last);
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.healthDeleteImportedMessage('Endurain Mobile')),
        findsOne,
      );
      await tap(tester, l10n.healthDelete);

      expect(server.writes, ['DELETE /health/steps/imported']);
      expect(find.text('7,531'), findsNothing);
      expect(find.text('9,000'), findsOne);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('steps in place of an entry change only it', (tester) async {
    serveDay('steps', [
      own({'steps': 9000}),
    ]);
    await log(tester, HealthMetric.steps);
    expect(find.text('9000'), findsOne);

    await tester.enterText(field(l10n.healthMetricSteps), '9500');
    await tap(tester, l10n.save);

    expect(server.writes, ['PATCH /health/steps/own']);
    expect(lastWrite(), {'steps': 9500});
  });

  testWidgets('saving without a change sends nothing', (tester) async {
    useDeviceLocale(const Locale('en', 'US'));
    serveDay('weight', [
      own({'weight_kg': 70.4, 'body_fat_percent': 18.2}),
    ]);
    await log(tester, HealthMetric.weight);
    expect(find.text('155.21'), findsOne);

    await tap(tester, l10n.save);

    expect(server.writes, isEmpty);
    expect(find.byType(HealthFormSheet), findsNothing);
  });

  testWidgets('imperial values are sent in the units of the server', (
    tester,
  ) async {
    useDeviceLocale(const Locale('en', 'US'));
    await log(tester, HealthMetric.weight);
    await tester.enterText(
      field(l10n.healthFieldUnit(l10n.healthMetricWeight, 'lb')),
      '200',
    );
    await tap(tester, l10n.save);

    expect(
      (lastWrite()! as Map<String, dynamic>)['weight_kg'],
      closeTo(90.718, 0.001),
    );
  });

  testWidgets('a value out of range says what is allowed', (tester) async {
    await log(tester, HealthMetric.weight);
    await tester.enterText(
      field(l10n.healthFieldUnit(l10n.healthMetricWeight, 'kg')),
      '704',
    );
    await tap(tester, l10n.save);

    expect(find.text(l10n.healthFieldRange('1', '500')), findsOne);
    expect(server.writes, isEmpty);
  });

  testWidgets('the total of water can be typed', (tester) async {
    await log(tester, HealthMetric.water);
    await tap(tester, l10n.healthEnterTotal);
    await tester.enterText(
      field(l10n.healthFieldUnit(l10n.healthWaterTotal, 'ml')),
      '900',
    );
    await tester.pumpAndSettle();
    await tap(tester, '+330');
    await tap(tester, l10n.healthSaveValue('1,230 ml'));

    expect(lastWrite(), {'date': '2026-12-29', 'amount_ml': 1230.0});
  });

  testWidgets('a total of water not typed over is that of the day', (
    tester,
  ) async {
    server.answers['GET /health/water/days'] = (http.Request request) {
      final day = request.url.queryParameters['start_date']!;
      return pageJson([
        dayJson(day, [
          recordJson({'amount_ml': day == '2026-12-29' ? 1250.0 : 700.0}),
        ]),
      ]);
    };
    await log(tester, HealthMetric.water);
    await tap(tester, l10n.healthEnterTotal);
    expect(find.text('1250'), findsOne);

    await tap(tester, l10n.healthToday);
    await tap(tester, '28');
    await tap(tester, l10n.ok);
    expect(find.text('700'), findsOne);

    await tap(tester, '+250');
    await tap(tester, l10n.healthSaveValue('950 ml'));
    expect(lastWrite(), {'date': '2026-12-28', 'amount_ml': 950.0});
  });

  testWidgets('a total of water in ounces is saved only once changed', (
    tester,
  ) async {
    useDeviceLocale(const Locale('en', 'US'));
    serveDay('water', [
      own({'amount_ml': 1250.0}),
    ]);
    await log(tester, HealthMetric.water);
    await tap(tester, l10n.healthEnterTotal);
    AdaptiveButton save() => tester.widget(
      find.byWidgetPredicate(
        (widget) =>
            widget is AdaptiveButton &&
            widget.label == l10n.healthSaveValue('42.3 fl oz'),
      ),
    );
    expect(save().onPressed, isNull);

    await tester.enterText(
      field(l10n.healthFieldUnit(l10n.healthWaterTotal, 'fl oz')),
      '42.3',
    );
    await tester.pumpAndSettle();
    expect(save().onPressed, isNotNull);
  });

  testWidgets('thousands may be typed with a separator', (tester) async {
    await log(tester, HealthMetric.water);
    await tap(tester, l10n.healthEnterTotal);
    await tester.enterText(
      field(l10n.healthFieldUnit(l10n.healthWaterTotal, 'ml')),
      '1,250',
    );
    await tester.pumpAndSettle();
    await tap(tester, l10n.healthSaveValue('1,250 ml'));

    expect(lastWrite(), {'date': '2026-12-29', 'amount_ml': 1250.0});
  });

  testWidgets('an entry made elsewhere keeps what was typed', (tester) async {
    server.answers['POST /health/steps'] = jsonResponse(
      conflictJson(),
      status: 409,
    );
    await log(tester, HealthMetric.steps);
    serveDay('steps', [
      own({'steps': 100}),
    ]);
    await tester.enterText(field(l10n.healthMetricSteps), '9500');
    await tap(tester, l10n.save);
    expect(find.text(l10n.errorHealthEntryExists), findsOne);
    await tap(tester, l10n.ok);
    expect(find.text('9500'), findsOne);

    await tap(tester, l10n.save);

    expect(server.writes, ['POST /health/steps', 'PATCH /health/steps/own']);
    expect(find.byType(HealthFormSheet), findsNothing);
  });

  testWidgets('an own entry can be deleted from its form', (tester) async {
    serveDay('steps', [
      own({'steps': 9000}),
    ]);
    await log(tester, HealthMetric.steps);
    await tap(tester, l10n.healthDeleteEntry);
    await tap(tester, l10n.cancel);
    expect(server.writes, isEmpty);

    await tap(tester, l10n.healthDeleteEntry);
    await tap(tester, l10n.healthDelete);

    expect(server.writes, ['DELETE /health/steps/own']);
    expect(find.byType(HealthFormSheet), findsNothing);
  });

  testWidgets('a form that cannot read its day offers to try again', (
    tester,
  ) async {
    server.failingWith = 500;
    await log(tester, HealthMetric.steps);
    expect(find.text(l10n.healthLoadFailedTitle), findsOne);

    server.failingWith = null;
    await tap(tester, l10n.tryAgain);
    expect(field(l10n.healthMetricSteps), findsOne);
  });

  testWidgets('a night cannot be shorter than its sleep', (tester) async {
    serveDay('sleep', [nightJson(id: 'own', source: 'manual')]);
    await log(tester, HealthMetric.sleep);
    // On the clock where the person slept.
    expect(find.text('8:32\u202fAM'), findsOne);
    expect(find.text('2:34\u202fPM'), findsOne);

    await tester.enterText(
      durationField(l10n.healthTimeAsleep, l10n.healthHours),
      '9',
    );
    await tap(tester, l10n.save);
    expect(find.text(l10n.healthSleepTooLong), findsOne);

    await tester.enterText(
      durationField(l10n.healthTimeAsleep, l10n.healthHours),
      '4',
    );
    await tap(tester, l10n.save);
    expect(find.text(l10n.healthStagesTooLong), findsOne);
    expect(server.writes, isEmpty);
  });

  testWidgets('a night the clock changed in is as long as it was', (
    tester,
  ) async {
    // Sydney, where that night's clock went from two to three.
    serveDay('sleep', [
      nightJson(
        id: 'own',
        source: 'manual',
        values: {
          'sleep_start_time_gmt': '2026-10-03T13:00:00Z',
          'sleep_end_time_gmt': '2026-10-03T20:00:00Z',
          'sleep_start_time_local': '2026-10-03T23:00:00',
          'sleep_end_time_local': '2026-10-04T07:00:00',
          'total_sleep_seconds': 7 * 3600,
          'deep_sleep_seconds': null,
          'light_sleep_seconds': null,
          'rem_sleep_seconds': null,
          'awake_sleep_seconds': null,
        },
      ),
    ]);
    await show(
      tester,
      (context, sheets) => sheets.log(
        context,
        HealthMetric.sleep,
        day: CalendarDay(2026, 10, 4),
      ),
    );
    await tester.enterText(
      durationField(l10n.healthTimeAsleep, l10n.healthMinutes),
      '30',
    );
    await tap(tester, l10n.save);
    expect(find.text(l10n.healthSleepTooLong), findsOne);
  });

  testWidgets('a night can be changed although its lengths are rounded', (
    tester,
  ) async {
    server.answers['PATCH /health/sleep/own'] = <String, Object?>{};
    serveDay('sleep', [
      nightJson(
        id: 'own',
        source: 'manual',
        values: {
          // So far ahead that it is over wherever this test runs.
          'sleep_start_time_gmt': '2026-12-28T06:50:00Z',
          'sleep_end_time_gmt': '2026-12-28T15:00:00Z',
          'sleep_start_time_local': '2026-12-28T20:50:00',
          'sleep_end_time_local': '2026-12-29T05:00:00',
          // Half a minute each, which adds up to more than the server takes.
          'total_sleep_seconds': 28820,
          'deep_sleep_seconds': 7230,
          'light_sleep_seconds': 14430,
          'rem_sleep_seconds': 7170,
          'awake_sleep_seconds': 0,
        },
      ),
    ]);
    await log(tester, HealthMetric.sleep);
    await tester.enterText(
      field(l10n.healthFieldUnit(l10n.healthMetricRestingHeartRate, 'bpm')),
      '51',
    );
    await tap(tester, l10n.save);

    expect(lastWrite(), {'resting_heart_rate': 51});
  });

  testWidgets('a night the clock was put back in follows its times', (
    tester,
  ) async {
    server.answers['PATCH /health/sleep/own'] = <String, Object?>{};
    // From 2:00 to 1:30, as on Lord Howe Island but on a night when no phone's
    // own clock is, so that it showed an earlier time at the end.
    serveDay('sleep', [
      nightJson(
        id: 'own',
        source: 'manual',
        values: {
          'sleep_start_time_gmt': '2026-06-09T14:50:00Z',
          'sleep_end_time_gmt': '2026-06-09T15:10:00Z',
          'sleep_start_time_local': '2026-06-10T01:50:00',
          'sleep_end_time_local': '2026-06-10T01:40:00',
          'total_sleep_seconds': 20 * 60,
          'deep_sleep_seconds': null,
          'light_sleep_seconds': null,
          'rem_sleep_seconds': null,
          'awake_sleep_seconds': null,
        },
      ),
    ]);
    await show(
      tester,
      (context, sheets) => sheets.log(
        context,
        HealthMetric.sleep,
        day: CalendarDay(2026, 6, 10),
      ),
    );
    await tap(tester, l10n.healthAddStages);
    await tester.enterText(
      durationField(l10n.healthStageAwake, l10n.healthMinutes),
      '5',
    );
    await tap(tester, l10n.save);

    expect(lastWrite(), {
      'total_sleep_seconds': 15 * 60,
      'awake_sleep_seconds': 5 * 60,
    });
  });

  testWidgets('a fast that ended keeps its order of times', (tester) async {
    server.answers['PATCH /health/fasting/fast-1'] = <String, Object?>{};
    final fast = FastingSession.fromJson(
      fastJson(
        start: '2026-12-27T20:00:00Z',
        end: '2026-12-28T12:00:00Z',
        status: 'completed',
        duration: 57600,
      ),
    );
    await show(tester, (context, sheets) => sheets.editFast(context, fast));
    expect(find.text(l10n.healthEditFast), findsOne);
    expect(find.text(l10n.healthFastEnd), findsOne);

    await tap(tester, l10n.healthFastResult);
    await tap(tester, l10n.healthFastStatusBroken);
    await tap(tester, l10n.healthFastType);
    await tap(tester, l10n.healthFastCustom);
    await tester.enterText(field(l10n.healthHours), '12');
    await tester.enterText(field(l10n.healthMinutes), '30');
    await tap(tester, l10n.save);

    expect(lastWrite(), {
      'fasting_type': 'custom',
      'target_duration_seconds': 45000,
      'status': 'broken',
    });
  });

  testWidgets('a cancelled fast that is to count needs its end', (
    tester,
  ) async {
    server.answers['PATCH /health/fasting/fast-1'] = <String, Object?>{};
    final fast = FastingSession.fromJson(
      fastJson(start: '2026-12-27T20:00:00Z', status: 'cancelled'),
    );
    await show(tester, (context, sheets) => sheets.editFast(context, fast));
    await tester.enterText(field(l10n.healthNotes), 'ill');
    await tap(tester, l10n.healthFastResult);
    await tap(tester, l10n.healthFastStatusCompleted);
    await tap(tester, l10n.save);
    expect(find.text(l10n.healthFieldRequired), findsOne);
    expect(server.writes, isEmpty);

    await tap(tester, l10n.healthFastResult);
    await tap(tester, l10n.healthFastStatusCancelled);
    await tap(tester, l10n.save);
    expect(lastWrite(), {'notes': 'ill'});
  });

  testWidgets('a bowel movement loses its type again', (tester) async {
    server.answers['PATCH /health/poop/poop-1'] = <String, Object?>{};
    await show(
      tester,
      (context, sheets) => sheets.editBowelMovement(
        context,
        BowelMovement.fromJson(bowelMovementJson()),
      ),
    );
    await tap(tester, l10n.healthStoolType);
    await tap(tester, l10n.healthNotSet);
    await tap(tester, l10n.save);

    expect(lastWrite(), {'bristol_type': null});
  });

  testWidgets('a day goes on to the order, or to an own entry', (tester) async {
    serveDay('steps', [
      recordJson({'steps': 7531}),
      recordJson({'steps': 7000}, id: 'other'),
    ]);
    Future<void> open() => show(
      tester,
      (context, sheets) => sheets.showDay(
        context,
        HealthMetric.steps,
        CalendarDay(2026, 12, 29),
        onOrderSources: () => orderOpened++,
      ),
    );

    await open();
    await tap(tester, l10n.healthChangeOrder);
    expect(orderOpened, 1);

    await open();
    await tap(tester, l10n.healthLogMetric(l10n.healthMetricSteps));
    expect(find.byType(HealthFormSheet), findsOne);
  });

  testWidgets('what to log is asked first', (tester) async {
    await show(tester, (context, sheets) => sheets.logAny(context));
    expect(find.text(l10n.healthLogTitle), findsOne);
    await tap(tester, l10n.healthMetricSteps);
    expect(field(l10n.healthMetricSteps), findsOne);
  });
}
