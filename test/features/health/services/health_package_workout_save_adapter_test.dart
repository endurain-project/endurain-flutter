import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';
import 'package:endurain/features/health/services/health_package_workout_save_adapter.dart';
import 'package:endurain/features/health/services/health_workout_save_adapter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final start = DateTime.utc(2027, 1, 1, 8);
  final workout = HealthWorkoutSave(
    id: 'local-1',
    activityType: 'run',
    start: start,
    end: start.add(const Duration(minutes: 10)),
    distanceMeters: 2000,
    pauses: [
      HealthWorkoutPause(
        start: start.add(const Duration(minutes: 2)),
        end: start.add(const Duration(minutes: 3)),
      ),
    ],
    route: [
      GpxTrackPoint(
        latitude: 41.1,
        longitude: -8.6,
        time: start,
        elevationMeters: 12,
      ),
      GpxTrackPoint(
        latitude: 41.2,
        longitude: -8.5,
        time: start.add(const Duration(seconds: 1)),
      ),
    ],
    heartRate: [HealthWorkoutHeartRate(time: start, bpm: 120)],
  );

  group('HealthWorkoutSaveChannelContract', () {
    test('encodes the workout as flat lists the native sides read', () {
      final payload = HealthWorkoutSaveChannelContract.encode(workout);
      final startMs = start.millisecondsSinceEpoch;

      expect(payload['version'], 1);
      expect(payload['id'], 'local-1');
      expect(payload['activityType'], 'run');
      expect(payload['startMs'], startMs);
      expect(payload['endMs'], startMs + 600000);
      expect(payload['distanceMeters'], 2000);
      expect(payload['pauses'], isA<Int64List>());
      expect(payload['pauses'], [startMs + 120000, startMs + 180000]);
      final route = payload['route']! as Float64List;
      expect(route.sublist(0, 4), [startMs.toDouble(), 41.1, -8.6, 12]);
      expect(route.sublist(4, 7), [startMs + 1000.0, 41.2, -8.5]);
      expect(route[7].isNaN, isTrue);
      expect(payload['heartRate'], [startMs.toDouble(), 120]);
    });
  });

  group('HealthPackageWorkoutSaveAdapter availability', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    for (final (status, expected) in [
      (HealthConnectSdkStatus.sdkAvailable, isTrue),
      (HealthConnectSdkStatus.sdkUnavailable, isFalse),
      (HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired, isFalse),
    ]) {
      test('follows Health Connect on Android: ${status.name}', () async {
        final adapter = HealthPackageWorkoutSaveAdapter(
          health: _FakeHealth(sdkStatus: status),
        );

        expect(await adapter.isAvailable(), expected);
      });
    }

    test('throws when Health Connect gives no status', () async {
      final adapter = HealthPackageWorkoutSaveAdapter(health: _FakeHealth());

      await expectLater(
        adapter.isAvailable(),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.healthUnavailable,
          ),
        ),
      );
    });

    test('is always there on iOS', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final adapter = HealthPackageWorkoutSaveAdapter(health: _FakeHealth());

      expect(await adapter.isAvailable(), isTrue);
    });
  });

  group('HealthPackageWorkoutSaveAdapter heart rate', () {
    test('reads at most one reading in the workout time', () async {
      final health = _FakeHealth(heartRate: true);
      final adapter = HealthPackageWorkoutSaveAdapter(health: health);

      expect(
        await adapter.hasHeartRate(start: workout.start, end: workout.end),
        isTrue,
      );
      expect(health.lastReadLimit, 1);
      expect(health.lastReadWindow, (start: workout.start, end: workout.end));
    });

    test('reports none when Health has none', () async {
      final adapter = HealthPackageWorkoutSaveAdapter(health: _FakeHealth());

      expect(
        await adapter.hasHeartRate(start: workout.start, end: workout.end),
        isFalse,
      );
    });
  });

  group('HealthPackageWorkoutSaveAdapter save', () {
    const channel = MethodChannel('test/health_workout_save');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    HealthPackageWorkoutSaveAdapter adapter() =>
        HealthPackageWorkoutSaveAdapter(
          health: _FakeHealth(),
          channel: channel,
        );

    test('sends the encoded workout', () async {
      MethodCall? received;
      messenger.setMockMethodCallHandler(channel, (call) async {
        received = call;
        return null;
      });

      await adapter().save(workout);

      expect(received?.method, 'saveWorkout');
      expect((received?.arguments as Map)['id'], 'local-1');
    });

    for (final (code, expected) in [
      ('PERMISSION_DENIED', AppErrorCode.healthPermissionDenied),
      ('NOT_SUPPORTED', AppErrorCode.healthUnavailable),
      ('HEALTH_ERROR', AppErrorCode.healthSaveFailed),
    ]) {
      test('maps $code to $expected', () async {
        messenger.setMockMethodCallHandler(
          channel,
          (_) async => throw PlatformException(code: code),
        );

        await expectLater(
          adapter().save(workout),
          throwsA(isA<AppException>().having((e) => e.code, 'code', expected)),
        );
      });
    }

    test('reports Health as unavailable without the native side', () async {
      await expectLater(
        adapter().save(workout),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.healthUnavailable,
          ),
        ),
      );
    });
  });

  group('UnsupportedHealthWorkoutSaveAdapter', () {
    test('has no heart rate and cannot save', () async {
      const adapter = UnsupportedHealthWorkoutSaveAdapter();

      expect(await adapter.isAvailable(), isFalse);
      expect(
        await adapter.hasHeartRate(start: workout.start, end: workout.end),
        isFalse,
      );
      await expectLater(
        adapter.save(workout),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.healthUnavailable,
          ),
        ),
      );
    });
  });
}

class _FakeHealth extends Health {
  _FakeHealth({this.heartRate = false, this.sdkStatus});

  /// Whether a heart rate read finds a reading.
  final bool heartRate;

  /// What Health Connect's status check returns; null when it failed.
  final HealthConnectSdkStatus? sdkStatus;

  int configureCallCount = 0;
  int? lastReadLimit;
  ({DateTime start, DateTime end})? lastReadWindow;

  @override
  Future<void> configure() async => configureCallCount++;

  @override
  Future<HealthConnectSdkStatus?> getHealthConnectSdkStatus() async =>
      sdkStatus;

  @override
  Future<List<HealthDataPoint>> getHealthDataFromTypes({
    required List<HealthDataType> types,
    Map<HealthDataType, HealthDataUnit>? preferredUnits,
    required DateTime startTime,
    required DateTime endTime,
    List<RecordingMethod> recordingMethodsToFilter = const [],
    int? limit,
  }) async {
    lastReadLimit = limit;
    lastReadWindow = (start: startTime, end: endTime);
    return [
      if (heartRate)
        HealthDataPoint(
          uuid: 'hr-1',
          value: NumericHealthValue(numericValue: 120),
          type: HealthDataType.HEART_RATE,
          unit: HealthDataUnit.BEATS_PER_MINUTE,
          dateFrom: startTime,
          dateTo: startTime,
          sourcePlatform: HealthPlatformType.appleHealth,
          sourceDeviceId: 'device',
          sourceId: 'source',
          sourceName: 'source',
        ),
    ];
  }
}
