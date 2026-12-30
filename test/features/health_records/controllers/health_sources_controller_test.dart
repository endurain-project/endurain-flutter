import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/controllers/health_sources_controller.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/signed_in_api_client.dart';
import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHealthServer server;
  setUp(() async {
    server = await FakeHealthServer.start();
    server.answers['GET /health/data-sources'] = pageJson([
      sourceJson(id: 'phone'),
      sourceJson(id: 'manual', kind: 'manual'),
      sourceJson(id: 'garmin', kind: 'provider'),
    ]);
  });

  HealthSourcesController create() =>
      HealthSourcesController(repository: server.sources);

  List<String> order(HealthSourcesController controller) => [
    for (final source in controller.ordered) source.id,
  ];

  test('puts the sources in the order the server uses', () async {
    final controller = create();
    await controller.load();

    expect(controller.metric, HealthMetric.steps);
    expect(controller.sources, hasLength(3));
    expect(order(controller), ['manual', 'garmin', 'phone']);
    expect(controller.hasUnsavedOrder, isFalse);
  });

  test('a move is saved on request', () async {
    server.answers['PUT /health/data-sources/priorities/steps'] =
        <String, Object?>{};
    final controller = create();
    await controller.load();

    controller.move(2, 0);
    expect(order(controller), ['phone', 'manual', 'garmin']);
    expect(controller.hasUnsavedOrder, isTrue);
    expect(server.writes, isEmpty);
    server.answers['GET /health/data-sources/priorities/steps'] = orderJson([
      'phone',
      'manual',
      'garmin',
    ], version: 2);
    await controller.saveOrder();

    expect(server.writes, ['PUT /health/data-sources/priorities/steps']);
    expect(order(controller), ['phone', 'manual', 'garmin']);
    expect(controller.hasUnsavedOrder, isFalse);
  });

  test('another metric has an order of its own', () async {
    server.answers['GET /health/data-sources/priorities/sleep'] = orderJson([
      'garmin',
    ]);
    final controller = create();
    await controller.load();
    controller.move(2, 0);

    final change = controller.setMetric(HealthMetric.sleep);
    expect(controller.ordered, isEmpty);
    expect(controller.hasUnsavedOrder, isFalse);
    await change;

    expect(order(controller), ['garmin', 'manual', 'phone']);
  });

  test('an order changed elsewhere is read again', () async {
    server.answers['PUT /health/data-sources/priorities/steps'] = jsonResponse({
      'detail': 'stale',
    }, status: 412);
    final controller = create();
    await controller.load();
    controller.move(2, 0);
    server.answers['GET /health/data-sources/priorities/steps'] = orderJson([
      'garmin',
    ], version: 2);

    await expectLater(
      controller.saveOrder(),
      throwsA(
        isA<AppException>().having(
          (e) => e.code,
          'code',
          AppErrorCode.healthEntryChanged,
        ),
      ),
    );

    expect(order(controller), ['garmin', 'manual', 'phone']);
  });

  test('renaming keeps an order that is not saved yet', () async {
    server.answers['PATCH /health/data-sources/phone'] = <String, Object?>{};
    final controller = create();
    await controller.load();
    controller.move(2, 0);
    server.answers['GET /health/data-sources'] = pageJson([
      sourceJson(id: 'phone', values: {'name': 'My phone'}),
      sourceJson(id: 'manual', kind: 'manual'),
      sourceJson(id: 'garmin', kind: 'provider'),
    ]);

    await controller.rename('phone', '  My phone ');

    expect(
      server.requests
          .lastWhere((http.Request request) => request.method == 'PATCH')
          .body,
      '{"name":"My phone"}',
    );
    expect(controller.ordered.first.name, 'My phone');
    expect(controller.hasUnsavedOrder, isTrue);
  });

  test('a source renamed elsewhere keeps an order that is not saved', () async {
    server.answers['PATCH /health/data-sources/phone'] = jsonResponse({
      'detail': 'stale',
    }, status: 412);
    final controller = create();
    await controller.load();
    controller.move(2, 0);
    server.answers['GET /health/data-sources'] = pageJson([
      sourceJson(id: 'phone', values: {'name': 'Theirs'}),
      sourceJson(id: 'manual', kind: 'manual'),
      sourceJson(id: 'garmin', kind: 'provider'),
      sourceJson(id: 'new'),
    ]);

    await expectLater(
      controller.rename('phone', 'Mine'),
      throwsA(isA<AppException>()),
    );

    expect(order(controller), ['phone', 'manual', 'garmin', 'new']);
    expect(controller.ordered.first.name, 'Theirs');
    expect(controller.hasUnsavedOrder, isTrue);
  });

  test('an empty name gives the own one back', () async {
    server.answers['PATCH /health/data-sources/phone'] = <String, Object?>{};
    final controller = create();
    await controller.load();

    await controller.rename('phone', ' ');

    expect(
      server.requests
          .lastWhere((http.Request request) => request.method == 'PATCH')
          .body,
      '{"name":null}',
    );
  });

  test('tells a failure', () async {
    server.failingWith = 500;
    final controller = create();
    await controller.load();

    expect(controller.error!.code, AppErrorCode.healthRecordsLoadFailed);
    expect(controller.sources, isNull);
  });
}
