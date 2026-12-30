import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_sample.dart';
import 'package:endurain/features/health/services/health_connect_access_channel.dart';
import 'package:endurain/features/health/services/health_daily_data_channel.dart';
import 'package:endurain/features/health/services/health_metric_adapter.dart';
import 'package:endurain/features/health/services/health_metric_reader.dart';
import 'package:endurain/features/health/services/health_metric_types.dart';
import 'package:endurain/features/health/services/health_package_metric_adapter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const dailyChannel = MethodChannel(
    HealthDailyDataChannelContract.channelName,
  );
  const accessChannel = MethodChannel(
    HealthConnectAccessChannelContract.channelName,
  );
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final today = CalendarDay(2026, 12, 29);
  final now = DateTime(2026, 12, 29, 20);

  late _FakeHealth health;

  /// What the daily data channel replies, by method.
  late Map<String, Object? Function()> daily;

  setUp(() {
    health = _FakeHealth();
    daily = {
      'stepTotals': () => {'$today': 6238},
      'heartRates': () => [null],
      'readableHistoryStarts': () => const <String, int>{},
      'earliestSampleStart': () => null,
    };
    messenger.setMockMethodCallHandler(
      dailyChannel,
      (call) async => daily[call.method]!(),
    );
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(dailyChannel, null);
    messenger.setMockMethodCallHandler(accessChannel, null);
  });

  HealthPackageMetricAdapter adapter(
    TargetPlatform platform, {
    bool historyAccess = true,
    DateTime? at,
  }) => HealthPackageMetricAdapter(
    health: health,
    hasHistoryAccess: () async => historyAccess,
    androidAppName: (packageName) async => 'Name of $packageName',
    targetPlatform: () => platform,
    now: () => at ?? now,
  );

  HealthDataPoint point(
    HealthDataType type,
    double value, {
    required HealthPlatformType platform,
    DateTime? from,
    DateTime? to,
    String app = 'com.example.app',
    String uuid = '',
    HealthValue? healthValue,
  }) {
    final start = from ?? DateTime(2026, 12, 29, 7);
    final isApple = platform == HealthPlatformType.appleHealth;
    return HealthDataPoint(
      uuid: uuid,
      value: healthValue ?? NumericHealthValue(numericValue: value),
      type: type,
      unit: HealthDataUnit.NO_UNIT,
      dateFrom: start,
      dateTo: to ?? start,
      sourcePlatform: platform,
      sourceDeviceId: '',
      sourceId: isApple ? app : '',
      sourceName: isApple ? 'Name' : app,
    );
  }

  Matcher throwsCode(AppErrorCode code, {bool transient = false}) => throwsA(
    isA<AppException>()
        .having((e) => e.code, 'code', code)
        .having((e) => e.isTransient, 'transient', transient),
  );

  group('access', () {
    test('Apple Health never tells what may be read', () async {
      final access = await adapter(TargetPlatform.iOS).access();

      expect(access, (readable: null, needsRequest: true));
      health.requestStatus = HealthAuthorizationRequestStatus.unnecessary;
      expect((await adapter(TargetPlatform.iOS).access()).needsRequest, false);
    });

    test('Apple Health is asked for the whole set, to read only', () async {
      await adapter(TargetPlatform.iOS).requestAccess();

      expect(health.requestedTypes, healthKitDailyReadTypes);
      expect(health.requestedPermissions!.toSet(), {HealthDataAccess.READ});
    });

    test('a failed request says why', () async {
      health.requestError = HealthException(
        HealthDataType.STEPS,
        'missing',
        errorCode: HealthErrorCode.notSupported,
      );
      await expectLater(
        adapter(TargetPlatform.iOS).requestAccess(),
        throwsCode(AppErrorCode.healthUnavailable),
      );
      health.requestError = StateError('other');
      await expectLater(
        adapter(TargetPlatform.iOS).requestAccess(),
        throwsCode(AppErrorCode.healthReadFailed),
      );
    });

    test('Health Connect tells the kinds it allows', () async {
      final methods = <String>[];
      messenger.setMockMethodCallHandler(accessChannel, (call) async {
        methods.add(call.method);
        return {
          'requested': healthConnectDailyPermissions.values.toList(),
          'granted': [
            'android.permission.health.READ_STEPS',
            'android.permission.health.READ_EXERCISE',
          ],
        };
      });

      final access = await adapter(TargetPlatform.android).access();
      await adapter(TargetPlatform.android).requestAccess();

      expect(access.readable, {HealthMetricKind.steps});
      expect(access.needsRequest, isTrue);
      expect(methods, ['dailyPermissionStatus', 'requestDailyPermissions']);
    });
  });

  group('the first readable day', () {
    test('has none when nothing limits it', () async {
      expect(await adapter(TargetPlatform.iOS).firstReadableDays(), isEmpty);
      expect(
        await adapter(TargetPlatform.android).firstReadableDays(),
        isEmpty,
      );
    });

    test('begins with a whole night after the history of its kind', () async {
      daily['readableHistoryStarts'] = () => {
        'steps': DateTime(2026, 12, 10, 9).millisecondsSinceEpoch,
        'sleep': DateTime(2026, 12, 10, 21).millisecondsSinceEpoch,
      };
      expect(await adapter(TargetPlatform.iOS).firstReadableDays(), {
        HealthMetricKind.steps: CalendarDay(2026, 12, 11),
        HealthMetricKind.sleep: CalendarDay(2026, 12, 12),
      });
    });

    test('is in the last 30 days without access to older data', () async {
      expect(
        await adapter(
          TargetPlatform.android,
          historyAccess: false,
          at: DateTime(2026, 12, 29, 9),
        ).firstReadableDays(),
        {
          for (final kind in HealthMetricKind.values)
            kind: CalendarDay(2026, 11, 30),
        },
      );
    });
  });

  test('finds the day the data begins', () async {
    daily['earliestSampleStart'] = () =>
        DateTime(2024, 2, 1, 12).millisecondsSinceEpoch;
    expect(
      await adapter(TargetPlatform.iOS)
          .firstDayWithData({HealthMetricKind.steps}),
      CalendarDay(2024, 2, 1),
    );
    daily['earliestSampleStart'] = () =>
        throw PlatformException(code: 'DEVICE_LOCKED');
    await expectLater(
      adapter(TargetPlatform.iOS).firstDayWithData({HealthMetricKind.steps}),
      throwsCode(AppErrorCode.healthReadFailed, transient: true),
    );
  });

  test('reads only the kinds asked for', () async {
    final samples = await adapter(TargetPlatform.iOS)
        .read(first: today, last: today, kinds: {HealthMetricKind.water});

    expect(health.reads.map((read) => read.type), [HealthDataType.WATER]);
    expect(samples.steps, isEmpty);
    expect(health.reads.single.start, today.localStart);
    expect(health.reads.single.end, today.addDays(1).localStart);
  });

  test('reads Apple Health in the units of the import', () async {
    const platform = HealthPlatformType.appleHealth;
    health.points = [
      point(HealthDataType.WEIGHT, 70.4, platform: platform),
      point(HealthDataType.BODY_FAT_PERCENTAGE, 0.18, platform: platform),
      point(HealthDataType.WATER, 0.25, platform: platform),
      point(HealthDataType.BLOOD_OXYGEN, 0.97, platform: platform),
      point(HealthDataType.RESTING_HEART_RATE, 48, platform: platform),
      point(HealthDataType.HEART_RATE_VARIABILITY_SDNN, 61, platform: platform),
      point(HealthDataType.RESPIRATORY_RATE, 14, platform: platform),
      point(HealthDataType.SLEEP_WRIST_TEMPERATURE, 34.5, platform: platform),
      point(HealthDataType.WEIGHT, 1, platform: platform, app: 'invalid'),
      point(
        HealthDataType.WEIGHT,
        1,
        platform: platform,
        app: 'com.endurain.endurain',
      ),
    ];

    final samples = await adapter(
      TargetPlatform.iOS,
    ).read(first: today, last: today, kinds: HealthMetricKind.values.toSet());

    expect(
      {for (final sample in samples.measurements) sample.type: sample.value},
      {
        HealthMetricSampleType.weight: 70.4,
        HealthMetricSampleType.bodyFat: 18,
        HealthMetricSampleType.water: 250,
        HealthMetricSampleType.bloodOxygen: 97,
        HealthMetricSampleType.restingHeartRate: 48,
        HealthMetricSampleType.hrvSdnn: 61,
        HealthMetricSampleType.respiratoryRate: 14,
        HealthMetricSampleType.skinTemperature: 34.5,
      },
    );
    expect(samples.measurements, hasLength(8));
    expect(samples.measurements.first.originApp, 'com.example.app');
    expect(samples.steps, {today: 6238});
  });

  test('reads Health Connect in the units of the import', () async {
    const platform = HealthPlatformType.googleHealthConnect;
    health.points = [
      point(HealthDataType.BODY_FAT_PERCENTAGE, 18, platform: platform),
      point(HealthDataType.BODY_WATER_MASS, 40, platform: platform),
      point(
        HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
        40,
        platform: platform,
      ),
      point(
        HealthDataType.SKIN_TEMPERATURE,
        0,
        platform: platform,
        healthValue: SkinTemperatureHealthValue(
          temperatureDelta: -0.5,
          baseline: 34,
        ),
      ),
    ];

    final samples = await adapter(TargetPlatform.android).read(
      first: today,
      last: today,
      kinds: {HealthMetricKind.sleep, HealthMetricKind.weight},
    );

    expect(
      {for (final sample in samples.measurements) sample.type: sample.value},
      {
        HealthMetricSampleType.bodyFat: 18,
        HealthMetricSampleType.bodyWaterMass: 40,
        HealthMetricSampleType.hrvRmssd: 40,
        HealthMetricSampleType.skinTemperatureDeviation: -0.5,
        HealthMetricSampleType.skinTemperature: 33.5,
      },
    );
    expect(samples.measurements.first.originName, 'Name of com.example.app');
  });

  test(
    'a session without stages is sleep, one with them is its stages',
    () async {
      const platform = HealthPlatformType.googleHealthConnect;
      final start = DateTime(2026, 12, 28, 23);
      HealthDataPoint stage(
        HealthDataType type,
        String session,
        int from,
        int to,
      ) => point(
        type,
        0,
        platform: platform,
        uuid: session,
        from: start.add(Duration(minutes: from)),
        to: start.add(Duration(minutes: to)),
      );
      health.points = [
        stage(HealthDataType.SLEEP_SESSION, 'staged', 0, 400),
        stage(HealthDataType.SLEEP_LIGHT, 'staged', 0, 300),
        stage(HealthDataType.SLEEP_OUT_OF_BED, 'staged', 300, 310),
        stage(HealthDataType.SLEEP_SESSION, 'plain', 600, 700),
        stage(HealthDataType.SLEEP_AWAKE, 'plain', 610, 620),
      ];

      final samples = await adapter(TargetPlatform.android)
          .read(first: today, last: today, kinds: {HealthMetricKind.sleep});

      expect(
        samples.sleep.map(
          (sample) => (sample.phase, sample.start.difference(start).inMinutes),
        ),
        unorderedEquals([
          (HealthSleepPhase.asleep, 600),
          (HealthSleepPhase.awake, 610),
          (HealthSleepPhase.awake, 300),
          (HealthSleepPhase.light, 0),
        ]),
      );
      expect(samples.sleep.first.sourceId, 'com.example.app');
    },
  );

  test(
    'sleep is read a day further on both sides, as far as allowed',
    () async {
      await adapter(TargetPlatform.android)
          .read(first: today, last: today, kinds: {HealthMetricKind.sleep});
      final session = health.reads.first;
      expect(session.start, DateTime(2026, 12, 28));
      expect(session.end, DateTime(2026, 12, 31));

      health.reads.clear();
      await adapter(TargetPlatform.android, historyAccess: false).read(
        first: CalendarDay(2026, 11, 30),
        last: today,
        kinds: {HealthMetricKind.sleep},
      );
      expect(health.reads.first.start, DateTime(2026, 11, 29, 20, 5));
    },
  );

  test('what the user did not allow counts as missing', () async {
    health.errors = {
      HealthDataType.WEIGHT: HealthErrorCode.permissionDenied,
      HealthDataType.BODY_WATER_MASS: HealthErrorCode.notSupported,
    };
    health.points = [
      point(
        HealthDataType.WATER,
        1,
        platform: HealthPlatformType.googleHealthConnect,
      ),
    ];
    daily['stepTotals'] = () =>
        throw PlatformException(code: 'PERMISSION_DENIED');

    final samples = await adapter(
      TargetPlatform.android,
    ).read(first: today, last: today, kinds: HealthMetricKind.values.toSet());

    expect(samples.steps, isEmpty);
    expect(samples.measurements.single.type, HealthMetricSampleType.water);
  });

  test('any other failure fails the read', () async {
    health.errors = {HealthDataType.WATER: HealthErrorCode.rateLimitExceeded};

    await expectLater(
      adapter(TargetPlatform.android)
          .read(first: today, last: today, kinds: {HealthMetricKind.water}),
      throwsCode(AppErrorCode.healthReadFailed, transient: true),
    );
  });

  test(
    'the reader makes records of the days asked for, newest first',
    () async {
      const platform = HealthPlatformType.appleHealth;
      HealthDataPoint sleep(DateTime from) => point(
        HealthDataType.SLEEP_ASLEEP,
        0,
        platform: platform,
        from: from,
        to: from.add(const Duration(hours: 7)),
      );
      health.points = [
        sleep(DateTime(2026, 12, 27, 23)),
        sleep(DateTime(2026, 12, 28, 23)),
        // Ends tomorrow.
        sleep(DateTime(2026, 12, 29, 23)),
        point(HealthDataType.WEIGHT, 70, platform: platform),
        point(HealthDataType.WATER, 1, platform: platform),
      ];
      daily['heartRates'] = () => [
        {'average': 50, 'lowest': 40, 'highest': 60},
        null,
      ];

      final records =
          await HealthMetricReader(adapter: adapter(TargetPlatform.iOS)).read(
            first: CalendarDay(2026, 12, 28),
            last: today,
            kinds: HealthMetricKind.values.toSet(),
          );

      expect(records.map((record) => '${record.day} ${record.kind.name}'), [
        '2026-12-29 steps',
        '2026-12-29 sleep',
        '2026-12-29 weight',
        '2026-12-29 water',
        '2026-12-28 sleep',
      ]);
      expect(records.last.payload['avg_heart_rate'], 50);
    },
  );

  test('without health data on the platform nothing is read', () async {
    const unsupported = UnsupportedHealthMetricAdapter();
    await unsupported.requestAccess();

    expect((await unsupported.access()).readable, isEmpty);
    expect(await unsupported.firstReadableDays(), isEmpty);
    expect(await unsupported.firstDayWithData({}), isNull);
    expect(
      await const HealthMetricReader(
        adapter: unsupported,
      ).read(first: today, last: today, kinds: HealthMetricKind.values.toSet()),
      isEmpty,
    );
  });
}

class _FakeHealth extends Health {
  List<HealthDataPoint> points = [];
  Map<HealthDataType, HealthErrorCode> errors = {};
  final reads = <({HealthDataType type, DateTime start, DateTime end})>[];
  HealthAuthorizationRequestStatus requestStatus =
      HealthAuthorizationRequestStatus.shouldRequest;
  Object? requestError;
  List<HealthDataType>? requestedTypes;
  List<HealthDataAccess>? requestedPermissions;

  @override
  Future<void> configure() async {}

  @override
  Future<HealthAuthorizationRequestStatus> getRequestStatusForAuthorization(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async => requestStatus;

  @override
  Future<bool> requestAuthorization(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async {
    if (requestError case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    requestedTypes = types;
    requestedPermissions = permissions;
    return true;
  }

  @override
  Future<List<HealthDataPoint>> getHealthDataFromTypes({
    required List<HealthDataType> types,
    Map<HealthDataType, HealthDataUnit>? preferredUnits,
    required DateTime startTime,
    required DateTime endTime,
    List<RecordingMethod> recordingMethodsToFilter = const [],
    int? limit,
  }) async {
    for (final type in types) {
      reads.add((type: type, start: startTime, end: endTime));
      if (errors[type] case final code?) {
        throw HealthException(type, 'refused', errorCode: code);
      }
    }
    return [
      for (final point in points)
        if (types.contains(point.type)) point,
    ];
  }
}
