import 'dart:async';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/controllers/fasting_controller.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHealthServer server;
  setUp(() async => server = await FakeHealthServer.start());

  group('FastingController', () {
    test('reads the active fast, the stats and the list', () async {
      server.answers['GET /health/fasting/active'] = fastJson();
      server.answers['GET /health/fasting'] = pageJson([
        fastJson(),
        fastJson(id: 'fast-0', status: 'completed', duration: 57600),
      ], next: 2);
      server.answers['GET /health/targets'] = targetsJson({
        'fasting_seconds': 57600,
      });
      final controller = FastingController(repositories: server.repositories);

      await controller.load();

      expect(controller.active!.id, 'fast-1');
      expect(controller.stats!.totalFasts, 0);
      expect(controller.targets!.fastingSeconds, 57600);
      expect(controller.sessions, hasLength(2));
      expect(controller.sessions.last.status, FastingStatus.completed);

      server.answers['GET /health/fasting'] = pageJson([fastJson(id: 'old')]);
      await controller.loadMore();
      expect(controller.sessions.last.id, 'old');
      expect(controller.hasMore, isFalse);
    });

    test('keeps what it has when a refresh fails', () async {
      server.answers['GET /health/fasting/active'] = fastJson();
      final controller = FastingController(repositories: server.repositories);
      await controller.load();
      server.failingWith = 500;
      await controller.load();

      expect(controller.active, isNotNull);
      expect(controller.error!.code, AppErrorCode.healthRecordsLoadFailed);
    });
  });

  group('ending a fast', () {
    late FastingController controller;

    setUp(() async {
      server.answers['GET /health/fasting/active'] = fastJson();
      server.answers['GET /health/fasting'] = pageJson([
        fastJson(),
        fastJson(id: 'fast-0', status: 'completed', duration: 57600),
      ]);
      server.answers['POST /health/fasting/fast-1/complete'] =
          <String, Object?>{};
      controller = FastingController(repositories: server.repositories);
      await controller.load();
    });

    test('is asked of the server once', () async {
      server.gate = Completer();
      final ending = controller.end(
        controller.active!,
        FastingStatus.completed,
      );
      expect(controller.isEnding, isTrue);
      await controller.end(controller.active!, FastingStatus.completed);
      server.gate!.complete();
      await ending;

      expect(server.writes, ['POST /health/fasting/fast-1/complete']);
      expect(controller.isEnding, isFalse);
      expect(controller.active, isNull);
      expect([for (final fast in controller.sessions) fast.id], ['fast-0']);
    });

    test('leaves one that began meanwhile', () async {
      final asked = controller.active!;
      server.answers['GET /health/fasting/active'] = fastJson(id: 'fast-2');
      await controller.load();

      await controller.end(asked, FastingStatus.broken);

      expect(server.writes, ['POST /health/fasting/fast-1/complete']);
      expect(controller.active!.id, 'fast-2');
    });

    test('can be tried again after a failure', () async {
      server.failingWith = 500;
      await expectLater(
        controller.end(controller.active!, FastingStatus.completed),
        throwsA(isA<AppException>()),
      );

      expect(controller.isEnding, isFalse);
      expect(controller.active, isNotNull);
    });
  });
}
