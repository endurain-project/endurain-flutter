import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/models/bowel_movement.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/models/health_targets.dart';
import 'package:endurain/features/health_records/repositories/health_log_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/signed_in_api_client.dart';
import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHealthServer server;
  late HealthLogRepository log;
  setUp(() async {
    server = await FakeHealthServer.start();
    log = server.repositories.log;
  });

  Matcher throwsCode(AppErrorCode code) =>
      throwsA(isA<AppException>().having((e) => e.code, 'code', code));

  String? key(http.Request request) => request.headers['Idempotency-Key'];

  final steps = StepsRecord.fromJson(
    recordJson({'steps': 10}, id: 'a/b', source: 'manual', version: 4),
  );

  test('create posts the values under a key of their own', () async {
    server.answers['POST /health/weight'] = <String, Object?>{};

    await log.create(HealthMetric.weight, {'weight_kg': 71.2});
    await log.create(HealthMetric.weight, {'weight_kg': 71.2});

    expect(server.writes, ['POST /health/weight', 'POST /health/weight']);
    expect(server.lastBody, {'weight_kg': 71.2});
    expect(key(server.requests.first), isNotEmpty);
    expect(key(server.requests.first), isNot(key(server.requests.last)));
  });

  test('what was sent without an answer goes again under its key', () async {
    server.answers['POST /health/poop'] = <String, Object?>{};
    final values = {'bristol_type': 'type_4'};

    server.isOffline = true;
    await expectLater(
      log.create(HealthMetric.bowelMovements, values),
      throwsA(isA<AppException>()),
    );
    server.isOffline = false;
    server.failingWith = 502;
    await expectLater(
      log.create(HealthMetric.bowelMovements, values),
      throwsCode(AppErrorCode.healthRecordsSaveFailed),
    );
    server.failingWith = null;
    await log.create(HealthMetric.bowelMovements, {'bristol_type': 'type_5'});
    await log.create(HealthMetric.bowelMovements, values);
    await log.create(HealthMetric.bowelMovements, values);

    final keys = server.requests.map(key).toList();
    expect(keys[1], keys[0]);
    expect(keys[2], isNot(keys[0]));
    expect(keys[3], keys[0]);
    expect(keys[4], isNot(keys[0]));
  });

  test('what was deleted since can be logged again', () async {
    final values = {'date': '2026-12-29', 'steps': 10};
    server.answers['POST /health/steps'] = <String, Object?>{};
    server.answers['DELETE /health/steps/a%2Fb'] = http.Response('', 204);

    // The server has it, but its answer got lost.
    server.failingWith = 502;
    await expectLater(
      log.create(HealthMetric.steps, values),
      throwsA(isA<AppException>()),
    );
    server.failingWith = null;
    await log.delete(HealthMetric.steps, steps);
    await log.create(HealthMetric.steps, values);

    expect(key(server.requests.last), isNot(key(server.requests.first)));
  });

  test('deleting another entry leaves the key of what was sent', () async {
    server.answers['POST /health/poop'] = <String, Object?>{};
    server.answers['POST /health/steps'] = <String, Object?>{};
    const movement = {'date_time': '2026-12-29T07:37:00.250Z'};
    const day = {'date': '2026-12-29', 'steps': 10};
    server.failingWith = 502;
    for (final (metric, values) in [
      (HealthMetric.bowelMovements, movement),
      (HealthMetric.steps, day),
    ]) {
      await expectLater(
        log.create(metric, values),
        throwsA(isA<AppException>()),
      );
    }
    server.failingWith = null;
    final [movementKey, dayKey] = server.requests.map(key).toList();
    server.answers['DELETE /health/poop/poop-1'] = http.Response('', 204);
    server.answers['DELETE /health/steps/record-1'] = http.Response('', 204);

    BowelMovement at(String time) =>
        BowelMovement.fromJson(bowelMovementJson(at: time));
    await log.delete(HealthMetric.bowelMovements, at('2026-12-28T07:37:00Z'));
    // What another source says of the day.
    await log.delete(
      HealthMetric.steps,
      StepsRecord.fromJson(recordJson({'steps': 10})),
    );
    await log.create(HealthMetric.steps, day);
    expect(key(server.requests.last), dayKey);
    server.failingWith = 502;
    await expectLater(
      log.create(HealthMetric.bowelMovements, movement),
      throwsA(isA<AppException>()),
    );
    expect(key(server.requests.last), movementKey);
    server.failingWith = null;

    await log.delete(HealthMetric.bowelMovements, at('2026-12-29T07:37:00Z'));
    await log.create(HealthMetric.bowelMovements, movement);
    expect(key(server.requests.last), isNot(movementKey));
  });

  test('a request the server refused gets a new key', () async {
    server.answers['POST /health/steps'] = jsonResponse({
      'detail': 'no',
    }, status: 422);
    for (var i = 0; i < 2; i++) {
      await expectLater(
        log.create(HealthMetric.steps, {'steps': 1}),
        throwsCode(AppErrorCode.healthEntryInvalid),
      );
    }

    expect(key(server.requests.first), isNot(key(server.requests.last)));
  });

  test('a request still being served keeps its key', () async {
    server.answers['POST /health/steps'] = jsonResponse({
      'type': 'urn:endurain:error:idempotency-key-in-flight',
    }, status: 409);
    for (var i = 0; i < 2; i++) {
      await expectLater(
        log.create(HealthMetric.steps, {'steps': 1}),
        throwsCode(AppErrorCode.healthRecordsSaveFailed),
      );
    }

    expect(key(server.requests.first), key(server.requests.last));
  });

  test('update and delete name the version they are about', () async {
    server.answers['PATCH /health/steps/a%2Fb'] = <String, Object?>{};
    server.answers['DELETE /health/steps/a%2Fb'] = http.Response('', 204);

    await log.update(HealthMetric.steps, steps, {'steps': 12});
    expect(server.lastBody, {'steps': 12});
    await log.delete(HealthMetric.steps, steps);

    expect(server.writes, [
      'PATCH /health/steps/a%2Fb',
      'DELETE /health/steps/a%2Fb',
    ]);
    for (final request in server.requests) {
      expect(request.headers['If-Match'], '"4"');
    }
  });

  test('endFast completes the fast at a moment in UTC', () async {
    server.answers['POST /health/fasting/fast-1/complete'] =
        <String, Object?>{};
    final fast = FastingSession.fromJson(fastJson());

    await log.endFast(
      fast,
      FastingStatus.broken,
      endedAt: DateTime.utc(2026, 12, 30, 5),
    );

    expect(server.lastBody, {
      'fast_end_time': '2026-12-30T05:00:00.000Z',
      'status': 'broken',
    });
    expect(server.requests.single.headers['If-Match'], '"1"');
  });

  test('ending a fast that has ended says it was changed', () async {
    server.answers['POST /health/fasting/fast-1/complete'] = jsonResponse(
      conflictJson(),
      status: 409,
    );

    await expectLater(
      log.endFast(
        FastingSession.fromJson(fastJson()),
        FastingStatus.completed,
        endedAt: DateTime.utc(2026, 12, 30, 5),
      ),
      throwsCode(AppErrorCode.healthEntryChanged),
    );
  });

  test('updateTargets sends what changes', () async {
    server.answers['PATCH /health/targets'] = <String, Object?>{};

    await log.updateTargets(HealthTargets.fromJson(targetsJson()), {
      'steps': 9000,
      'water_ml': null,
    });

    expect(server.lastBody, {'steps': 9000, 'water_ml': null});
    expect(server.requests.single.headers['If-Match'], '"3"');
  });

  group('refusals', () {
    for (final (status, code) in [
      (400, AppErrorCode.healthEntryInvalid),
      (422, AppErrorCode.healthEntryInvalid),
      (404, AppErrorCode.healthEntryChanged),
      (412, AppErrorCode.healthEntryChanged),
      (403, AppErrorCode.healthRecordsSaveFailed),
      (500, AppErrorCode.healthRecordsSaveFailed),
    ]) {
      test('$status is $code', () async {
        server.failingWith = status;
        await expectLater(
          log.update(HealthMetric.steps, steps, {'steps': 1}),
          throwsA(
            isA<AppException>()
                .having((e) => e.code, 'code', code)
                .having((e) => e.statusCode, 'statusCode', status),
          ),
        );
      });
    }

    test('a conflict is a second entry, or an overlapping fast', () async {
      final conflict = jsonResponse(conflictJson(), status: 409);
      server.answers['POST /health/steps'] = conflict;
      server.answers['POST /health/fasting'] = conflict;

      await expectLater(
        log.create(HealthMetric.steps, {'steps': 1}),
        throwsCode(AppErrorCode.healthEntryExists),
      );
      await expectLater(
        log.create(HealthMetric.fasting, {}),
        throwsCode(AppErrorCode.healthFastOverlaps),
      );
    });

    test('no connection stays what it is', () async {
      server.isOffline = true;
      await expectLater(
        log.delete(HealthMetric.steps, steps),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            isNot(
              anyOf(
                AppErrorCode.healthEntryChanged,
                AppErrorCode.healthEntryExists,
              ),
            ),
          ),
        ),
      );
    });
  });
}
