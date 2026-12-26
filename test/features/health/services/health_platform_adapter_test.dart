import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_history_limit.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/services/health_access_adapter.dart';
import 'package:endurain/features/health/services/health_platform_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UnsupportedHealthPlatformAdapter', () {
    const adapter = UnsupportedHealthPlatformAdapter();

    test('getSdkStatus returns unsupported', () async {
      expect(await adapter.getSdkStatus(), HealthSdkStatus.unsupported);
    });

    test('reports no route consent denials', () {
      expect(adapter.routeConsentDeniedCount, 0);
    });

    test('install completes without platform calls', () async {
      await adapter.installHealthConnect();
    });

    test('readWorkouts returns empty list', () async {
      final workouts = await adapter.readWorkouts(
        start: DateTime.utc(2025, 6, 1),
        end: DateTime.utc(2025, 6, 2),
      );
      expect(workouts, isEmpty);
    });

    test('reports no limit on older workouts', () {
      expect(adapter.historyLimit, HealthHistoryLimit.none);
    });

    test('has no workout changes to read', () async {
      await expectLater(
        adapter.workoutChangesToken(),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.healthUnavailable,
          ),
        ),
      );
      await expectLater(
        adapter.workoutChangesSince('token'),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.healthUnavailable,
          ),
        ),
      );
    });

    test(
      'has no background or past data access and cannot ask for it',
      () async {
        expect(await adapter.hasBackgroundReadAccess(), isFalse);
        expect(await adapter.requestBackgroundReadAccess(), isFalse);
        expect(await adapter.hasHistoryAccess(), isFalse);
        expect(await adapter.requestHistoryAccess(), isFalse);
      },
    );
  });

  group('UnsupportedHealthAccessAdapter', () {
    const adapter = UnsupportedHealthAccessAdapter();

    test('allows nothing and never asks', () async {
      final grants = await adapter.grants();

      expect(grants.read.kinds, isEmpty);
      expect(grants.write.kinds, isEmpty);
      expect(await adapter.needsRequest(), isFalse);
      await adapter.request();
    });
  });
}
