import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/models/health_data_source.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_source_order.dart';
import 'package:endurain/features/health_records/repositories/health_sources_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHealthServer server;
  late HealthSourcesRepository sources;
  setUp(() async {
    server = await FakeHealthServer.start();
    sources = server.sources;
  });

  HealthDataSource source(
    String id, {
    String kind = 'client',
    String created = '2026-12-01T10:00:00Z',
  }) => HealthDataSource.fromJson(
    sourceJson(id: id, kind: kind, values: {'created_at': created}),
  );

  test('sources reads every page', () async {
    server.answers['GET /health/data-sources'] = (http.Request request) =>
        request.url.queryParameters['page_number'] == '1'
        ? pageJson([sourceJson(id: 'a')], next: 2)
        : pageJson([sourceJson(id: 'b')]);

    expect([for (final read in await sources.sources()) read.id], ['a', 'b']);
  });

  test('order reads the order of a metric', () async {
    server.answers['GET /health/data-sources/priorities/water'] = orderJson([
      'b',
      'a',
    ], version: 5);

    final order = await sources.order(HealthMetric.water);

    expect(order.sourceIds, ['b', 'a']);
    expect(order.version, 5);
  });

  test('order refuses an answer without a list', () async {
    server.answers['GET /health/data-sources/priorities/water'] = {
      'version': 1,
    };

    await expectLater(
      sources.order(HealthMetric.water),
      throwsA(
        isA<AppException>().having(
          (e) => e.code,
          'code',
          AppErrorCode.unexpectedResponseFormat,
        ),
      ),
    );
  });

  test('an order puts the rest behind: typed in, services, apps', () {
    const order = HealthSourceOrder(version: 1, sourceIds: ['app-2', 'gone']);

    final ordered = order.applyTo([
      source('app-1', created: '2026-12-01T10:00:00Z'),
      source('app-3', created: '2026-12-03T10:00:00Z'),
      source('app-2', created: '2026-12-02T10:00:00Z'),
      source('garmin', kind: 'provider', created: '2026-12-04T10:00:00Z'),
      source('manual', kind: 'manual', created: '2026-12-05T10:00:00Z'),
    ]);

    expect(
      [for (final source in ordered) source.id],
      ['app-2', 'manual', 'garmin', 'app-1', 'app-3'],
    );
  });

  test('saveOrder sends the first 50 with the version', () async {
    server.answers['PUT /health/data-sources/priorities/steps'] =
        <String, Object?>{};

    await sources.saveOrder(
      HealthMetric.steps,
      const HealthSourceOrder(version: 7, sourceIds: []),
      [for (var i = 0; i < 60; i++) source('s$i')],
    );

    final body = server.lastBody! as Map<String, dynamic>;
    expect(body['data_source_ids'], [for (var i = 0; i < 50; i++) 's$i']);
    expect(server.requests.single.headers['If-Match'], '"7"');
  });

  test('rename sends the name, or none', () async {
    server.answers['PATCH /health/data-sources/a'] = <String, Object?>{};

    await sources.rename(source('a'), 'Watch');
    expect(server.lastBody, {'name': 'Watch'});
    await sources.rename(source('a'), null);
    expect(server.lastBody, {'name': null});
    expect(server.requests.last.headers['If-Match'], '"1"');
  });
}
