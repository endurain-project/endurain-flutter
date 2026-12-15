import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_authorization_status.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/services/health_platform_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UnsupportedHealthPlatformAdapter', () {
    const adapter = UnsupportedHealthPlatformAdapter();

    test('getSdkStatus returns unsupported', () async {
      expect(await adapter.getSdkStatus(), HealthSdkStatus.unsupported);
    });

    test('requestAuthorization returns denied', () async {
      expect(
        await adapter.requestAuthorization(),
        HealthAuthorizationStatus.denied,
      );
    });

    test('currentAuthorizationStatus returns denied', () async {
      expect(
        await adapter.currentAuthorizationStatus(),
        HealthAuthorizationStatus.denied,
      );
    });

    test('getAccessDetails returns system-managed access details', () async {
      expect(
        await adapter.getAccessDetails(),
        const HealthDataAccessDetails.systemManaged(),
      );
    });

    test('reports no route consent denials', () {
      expect(adapter.routeConsentDeniedCount, 0);
    });

    test('install completes without platform calls', () async {
      await adapter.installHealthConnect();
    });

    test('never asks for access', () async {
      expect(await adapter.needsAccessRequest(), isFalse);
    });

    test('readWorkouts returns empty list', () async {
      final workouts = await adapter.readWorkouts(
        start: DateTime.utc(2025, 6, 1),
        end: DateTime.utc(2025, 6, 2),
      );
      expect(workouts, isEmpty);
    });

    test('reports no declined history access', () {
      expect(adapter.historyAccessDeclined, isFalse);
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

    test('has no background read access and cannot ask for it', () async {
      expect(await adapter.hasBackgroundReadAccess(), isFalse);
      expect(await adapter.requestBackgroundReadAccess(), isFalse);
    });
  });
}
