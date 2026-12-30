import 'dart:async';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/controllers/health_night_controller.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHealthServer server;
  final listed = SleepRecord.fromJson(nightJson()..remove('sleep_stages'));
  setUp(() async {
    server = await FakeHealthServer.start();
    server.answers['GET /health/sleep/night-1'] = nightJson();
    server.answers['GET /health/sleep/days'] = pageJson([
      dayJson('2026-12-29', [nightJson(), nightJson(id: 'night-2')]),
    ]);
  });

  HealthNightController create() => HealthNightController(
    night: listed,
    otherSources: 3,
    repository: server.records,
  );

  test('shows the listed night, then the whole one', () async {
    final controller = create();
    expect(controller.night.stages, isEmpty);
    expect(controller.otherSources, 3);

    await controller.load();

    expect(controller.night.stages, hasLength(2));
    expect(controller.otherSources, 1);
    expect(controller.error, isNull);
  });

  test('keeps the listed night when the whole one cannot be read', () async {
    server.isOffline = true;
    final controller = create();

    await controller.load();

    expect(controller.night, same(listed));
    expect(controller.error!.code, AppErrorCode.networkUnavailable);
    expect(controller.isLoading, isFalse);
    expect(controller.isGone, isFalse);
  });

  test('a night deleted while it is being read is gone', () async {
    final controller = create();
    final gate = server.gate = Completer<void>();
    final first = controller.load();
    await pumpEventQueue();
    server.gate = null;
    server.answers.remove('GET /health/sleep/night-1');

    await controller.load();
    expect(controller.isGone, isTrue);

    gate.complete();
    await first;
    expect(controller.isGone, isTrue);
    expect(controller.isLoading, isFalse);
  });
}
