import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health_records/controllers/fasting_controller.dart';
import 'package:endurain/features/health_records/controllers/health_night_controller.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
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

  group('HealthNightController', () {
    final listed = SleepRecord.fromJson(nightJson()..remove('sleep_stages'));

    test('shows the listed night, then the whole one', () async {
      server.answers['GET /health/sleep/night-1'] = nightJson();
      final controller = HealthNightController(
        night: listed,
        readNight: server.records.night,
      );
      expect(controller.night.stages, isEmpty);

      await controller.load();

      expect(controller.night.stages, hasLength(2));
      expect(controller.error, isNull);
    });

    test('keeps the listed night when the whole one cannot be read', () async {
      server.isOffline = true;
      final controller = HealthNightController(
        night: listed,
        readNight: server.records.night,
      );

      await controller.load();

      expect(controller.night, same(listed));
      expect(controller.error!.code, AppErrorCode.networkUnavailable);
      expect(controller.isLoading, isFalse);
    });
  });
}
