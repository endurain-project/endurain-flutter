import 'dart:async';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/controllers/health_day_controller.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/signed_in_api_client.dart';
import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHealthServer server;
  setUp(() async => server = await FakeHealthServer.start());

  HealthDayController create({CalendarDay? day}) => HealthDayController(
    metric: HealthMetric.steps,
    repositories: server.repositories,
    day: day,
    now: () => DateTime(2026, 12, 29, 9, 41),
  );

  Matcher throwsCode(AppErrorCode code) =>
      throwsA(isA<AppException>().having((e) => e.code, 'code', code));

  Map<String, dynamic> imported({String day = '2026-12-29'}) =>
      recordJson({'steps': 7531}, id: 'imported', day: day);
  Map<String, dynamic> own({int steps = 9000, int version = 1}) => recordJson(
    {'steps': steps},
    id: 'own',
    source: 'manual',
    sourceId: 'source-manual',
    version: version,
  );

  void answerWith(List<Map<String, dynamic>> records) =>
      server.answers['GET /health/steps/days'] = pageJson([
        if (records.isNotEmpty) dayJson('2026-12-29', records),
      ]);

  test('starts today and reads every record of the day', () async {
    answerWith([own(), imported()]);
    server.answers['GET /profile/limits'] = {'health_detail_days': 30};
    final controller = create();
    expect(controller.isLoaded, isFalse);

    await controller.load();

    expect(controller.day, CalendarDay(2026, 12, 29));
    expect(controller.isLoaded, isTrue);
    expect([for (final r in controller.records) r.id], ['own', 'imported']);
    expect((controller.ownEntry! as StepsRecord).steps, 9000);
    expect(controller.source('source-phone')!.appId, 'com.endurain.endurain');
    expect(controller.firstDay, CalendarDay(2026, 11, 29));
  });

  test('an account that sees everything has no first day', () async {
    final controller = create();
    await controller.load();

    expect(controller.firstDay, isNull);
    expect(controller.records, isEmpty);
    expect(controller.ownEntry, isNull);
  });

  test('another day drops the records of the one before at once', () async {
    answerWith([imported()]);
    final controller = create();
    await controller.load();

    final change = controller.setDay(CalendarDay(2026, 12, 20));
    expect(controller.records, isEmpty);
    expect(controller.isLoaded, isFalse);
    await change;

    expect(
      server.log,
      contains(contains('start_date=2026-12-20&end_date=2026-12-20')),
    );
    expect(controller.isLoaded, isTrue);
  });

  test('a day left behind does not show up late', () async {
    final asked = Completer<void>();
    final answer = Completer<void>();
    server.answers['GET /health/steps/days'] = (http.Request request) async {
      if (request.url.queryParameters['start_date'] != '2026-12-29') {
        return pageJson([]);
      }
      asked.complete();
      await answer.future;
      return pageJson([
        dayJson('2026-12-29', [own()]),
      ]);
    };
    final controller = create();
    final first = controller.load();
    await asked.future;
    await controller.setDay(CalendarDay(2026, 12, 20));
    answer.complete();
    await first;

    expect(controller.day, CalendarDay(2026, 12, 20));
    expect(controller.records, isEmpty);
  });

  test('a failure is told and goes with the next load', () async {
    server.failingWith = 500;
    final controller = create();
    await controller.load();
    expect(controller.error!.code, AppErrorCode.healthRecordsLoadFailed);
    expect(controller.isLoaded, isFalse);

    server.failingWith = null;
    await controller.load();
    expect(controller.error, isNull);
    expect(controller.isLoaded, isTrue);
  });

  test('save adds an entry for the day', () async {
    server.answers['POST /health/steps'] = <String, Object?>{};
    answerWith([imported()]);
    final controller = create();
    await controller.load();

    await controller.save({'steps': 9000});

    expect(server.writes, ['POST /health/steps']);
    expect(server.lastBody, {'date': '2026-12-29', 'steps': 9000});
  });

  test('save changes the entry there is', () async {
    server.answers['PATCH /health/steps/own'] = <String, Object?>{};
    answerWith([own(version: 3)]);
    final controller = create();
    await controller.load();

    await controller.save({'steps': 9500});

    expect(server.writes, ['PATCH /health/steps/own']);
    expect(server.lastBody, {'steps': 9500});
    expect(server.requests.last.headers['If-Match'], '"3"');
  });

  test(
    'an entry added elsewhere is read, so saving again changes it',
    () async {
      server.answers['POST /health/steps'] = jsonResponse(
        conflictJson(),
        status: 409,
      );
      server.answers['PATCH /health/steps/own'] = <String, Object?>{};
      final controller = create();
      await controller.load();
      answerWith([own(version: 2)]);

      await expectLater(
        controller.save({'steps': 1}),
        throwsCode(AppErrorCode.healthEntryExists),
      );
      expect(controller.ownEntry!.version, 2);
      await controller.save({'steps': 1});

      expect(server.writes, ['POST /health/steps', 'PATCH /health/steps/own']);
    },
  );

  test('delete removes a record and reads the day again', () async {
    server.answers['DELETE /health/steps/imported'] = http.Response('', 204);
    answerWith([own(), imported()]);
    final controller = create();
    await controller.load();
    answerWith([own()]);

    await controller.delete(controller.records.last);

    expect(server.writes, ['DELETE /health/steps/imported']);
    expect(controller.records.single.id, 'own');
  });

  test('a sheet closed during a delete reads nothing any more', () async {
    answerWith([own()]);
    final controller = create();
    await controller.load();
    final asked = Completer<void>();
    final answer = Completer<void>();
    server.answers['DELETE /health/steps/own'] = (_) async {
      asked.complete();
      await answer.future;
      return http.Response('', 204);
    };
    final deleting = controller.delete(controller.ownEntry!);
    await asked.future;
    controller.dispose();
    answer.complete();
    await deleting;

    expect(server.log.last, 'DELETE /health/steps/own');
  });

  test('a refused delete says so and keeps the records', () async {
    answerWith([own()]);
    final controller = create();
    await controller.load();
    server.answers['DELETE /health/steps/own'] = jsonResponse({
      'detail': 'locked',
    }, status: 403);

    await expectLater(
      controller.delete(controller.ownEntry!),
      throwsCode(AppErrorCode.healthRecordsSaveFailed),
    );
    expect(controller.records, hasLength(1));
  });
}
