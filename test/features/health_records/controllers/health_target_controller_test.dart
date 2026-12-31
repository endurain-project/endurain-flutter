import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/controllers/health_target_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/signed_in_api_client.dart';
import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHealthServer server;
  setUp(() async => server = await FakeHealthServer.start());

  test('reads the targets and saves a change', () async {
    server.answers['GET /health/targets'] = targetsJson({'steps': 8000});
    server.answers['PATCH /health/targets'] = <String, Object?>{};
    final controller = HealthTargetController(
      repositories: server.repositories,
    );
    expect(controller.targets, isNull);

    await controller.load();
    expect(controller.targets!.steps, 8000);
    await controller.save({'steps': null});

    expect(server.lastBody, {'steps': null});
  });

  test('tells a failure to read', () async {
    server.failingWith = 500;
    final controller = HealthTargetController(
      repositories: server.repositories,
    );

    await controller.load();

    expect(controller.error!.code, AppErrorCode.healthRecordsLoadFailed);
  });

  test('targets changed elsewhere are read again', () async {
    server.answers['PATCH /health/targets'] = (http.Request request) =>
        request.headers['If-Match'] == '"4"'
        ? <String, Object?>{}
        : jsonResponse({'detail': 'stale'}, status: 412);
    final controller = HealthTargetController(
      repositories: server.repositories,
    );
    await controller.load();
    server.answers['GET /health/targets'] = targetsJson({'version': 4});

    await expectLater(
      controller.save({'steps': 9000}),
      throwsA(
        isA<AppException>().having(
          (e) => e.code,
          'code',
          AppErrorCode.healthEntryChanged,
        ),
      ),
    );
    await controller.save({'steps': 9000});

    expect(controller.targets!.version, 4);
  });
}
