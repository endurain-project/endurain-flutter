import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/controllers/health_entry_controller.dart';
import 'package:endurain/features/health_records/models/bowel_movement.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/signed_in_api_client.dart';
import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHealthServer server;
  setUp(() async => server = await FakeHealthServer.start());

  HealthEntryController<BowelMovement> create([BowelMovement? entry]) =>
      HealthEntryController(
        metric: HealthMetric.bowelMovements,
        log: server.repositories.log,
        entry: entry,
        read: server.records.bowelMovement,
      );

  final movement = BowelMovement.fromJson(bowelMovementJson());

  test('save logs a new entry', () async {
    server.answers['POST /health/poop'] = <String, Object?>{};

    await create().save({'bristol_type': 'type_4'});

    expect(server.writes, ['POST /health/poop']);
  });

  test('save changes the entry it was given', () async {
    server.answers['PATCH /health/poop/poop-1'] = <String, Object?>{};

    await create(movement).save({'color': 'brown'});

    expect(server.lastBody, {'color': 'brown'});
  });

  test('delete removes the entry', () async {
    server.answers['DELETE /health/poop/poop-1'] = http.Response('', 204);

    await create(movement).delete();

    expect(server.writes, ['DELETE /health/poop/poop-1']);
  });

  test('an entry changed elsewhere is read again', () async {
    server.answers['PATCH /health/poop/poop-1'] = (http.Request request) =>
        request.headers['If-Match'] == '"2"'
        ? <String, Object?>{}
        : jsonResponse({'detail': 'stale'}, status: 412);
    server.answers['GET /health/poop/poop-1'] = bowelMovementJson(
      values: {'version': 2, 'color': 'green'},
    );
    final controller = create(movement);

    await expectLater(
      controller.save({'notes': 'x'}),
      throwsA(
        isA<AppException>().having(
          (e) => e.code,
          'code',
          AppErrorCode.healthEntryChanged,
        ),
      ),
    );
    expect(controller.entry!.color, StoolColor.green);
    await controller.save({'notes': 'x'});
  });

  test('an entry that is gone still says it was changed', () async {
    await expectLater(
      create(movement).delete(),
      throwsA(
        isA<AppException>().having(
          (e) => e.code,
          'code',
          AppErrorCode.healthEntryChanged,
        ),
      ),
    );
  });
}
