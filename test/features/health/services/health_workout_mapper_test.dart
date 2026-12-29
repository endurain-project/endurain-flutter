import 'package:endurain/core/diagnostics/diagnostics_sanitizer.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/health/models/health_history_limit.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/services/health_heart_rate_index.dart';
import 'package:endurain/features/health/services/health_read_failure.dart';
import 'package:endurain/features/health/services/health_read_window.dart';
import 'package:endurain/features/health/services/health_workout_mapper.dart';
import 'package:endurain/features/health/services/heart_rate_series_reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

HealthDataPoint _point({
  required HealthDataType type,
  required HealthValue value,
  required DateTime start,
  required DateTime end,
  String uuid = 'uuid',
  HealthPlatformType platform = HealthPlatformType.appleHealth,
  String sourceId = 'source',
  String sourceName = 'source',
  Map<String, dynamic>? metadata,
}) {
  return HealthDataPoint(
    uuid: uuid,
    value: value,
    type: type,
    unit: HealthDataUnit.NO_UNIT,
    dateFrom: start,
    dateTo: end,
    sourcePlatform: platform,
    sourceDeviceId: 'device',
    sourceId: sourceId,
    sourceName: sourceName,
    metadata: metadata,
  );
}

HealthDataPoint _workout(
  String uuid,
  DateTime start,
  DateTime end, {
  HealthPlatformType platform = HealthPlatformType.appleHealth,
  String sourceId = 'source',
  String sourceName = 'source',
  int? distance,
  HealthDataUnit? unit,
  num? duration,
  bool? indoor,
}) {
  return _point(
    type: HealthDataType.WORKOUT,
    value: WorkoutHealthValue(
      workoutActivityType: HealthWorkoutActivityType.RUNNING,
      indoorWorkout: indoor,
      totalDistance: distance,
      totalDistanceUnit: unit,
      duration: duration,
    ),
    start: start,
    end: end,
    uuid: uuid,
    platform: platform,
    sourceId: sourceId,
    sourceName: sourceName,
  );
}

/// A Health Connect workout as the plugin sends it: without a source id, and
/// with the package name of the app that wrote it as the source name.
HealthDataPoint _healthConnectWorkout(
  String uuid,
  DateTime start,
  DateTime end, {
  required String packageName,
}) {
  return _workout(
    uuid,
    start,
    end,
    platform: HealthPlatformType.googleHealthConnect,
    sourceId: '',
    sourceName: packageName,
  );
}

WorkoutRouteLocation _loc(DateTime time, {double lat = 1, double lon = 2}) {
  return WorkoutRouteLocation(
    latitude: lat,
    longitude: lon,
    timestamp: time,
    altitude: 10,
  );
}

HealthDataPoint _route(
  DateTime start,
  DateTime end,
  List<WorkoutRouteLocation> locations, {
  Map<String, dynamic>? metadata,
}) {
  return _point(
    type: HealthDataType.WORKOUT_ROUTE,
    value: WorkoutRouteHealthValue(locations: locations),
    start: start,
    end: end,
    uuid: 'route',
    metadata: metadata,
  );
}

void main() {
  final t0 = DateTime.utc(2026, 5, 1, 10);
  final t1 = t0.add(const Duration(minutes: 30));

  group('partitionHealthWorkoutPoints', () {
    test('skips companion watch and excluded workouts', () async {
      final result = await partitionHealthWorkoutPoints([
        _workout('keep', t0, t1),
        _workout(
          'watch',
          t0,
          t1,
          sourceId: 'com.endurain.endurain.watchkitapp',
        ),
        _workout('done', t0, t1),
      ], exclude: (id) async => id == 'done');

      expect(result.importable.map((p) => p.uuid), ['keep']);
      expect(result.companionSkipped, 1);
      expect(result.excludedSkipped, 1);
    });

    test("skips a workout saved under any of Endurain's app ids", () async {
      final result = await partitionHealthWorkoutPoints([
        _workout('watch', t0, t1, sourceId: 'com.endurain.endurain'),
        _workout(
          'watch-app',
          t0,
          t1,
          sourceId: 'com.endurain.endurain.watchkitapp',
        ),
        _workout('apple', t0, t1, sourceId: 'com.apple.health.1234'),
        _workout('lookalike', t0, t1, sourceId: 'com.endurain.endurainother'),
      ]);

      expect(result.importable.map((p) => p.uuid), ['apple', 'lookalike']);
      expect(result.companionSkipped, 2);
      expect(result.companionSourceIds, {
        'com.endurain.endurain',
        'com.endurain.endurain.watchkitapp',
      });
    });

    test('skips the workouts Endurain saved to Health Connect', () async {
      final result = await partitionHealthWorkoutPoints([
        _healthConnectWorkout(
          'own',
          t0,
          t1,
          packageName: 'com.endurain.endurain',
        ),
        _healthConnectWorkout(
          'samsung',
          t0,
          t1,
          packageName: 'com.sec.android.app.shealth',
        ),
      ]);

      expect(result.importable.map((p) => p.uuid), ['samsung']);
      expect(result.companionSkipped, 1);
      expect(result.companionSourceIds, {'com.endurain.endurain'});
    });

    test('keeps everything without an exclude callback', () async {
      final result = await partitionHealthWorkoutPoints([
        _workout('a', t0, t1),
      ]);

      expect(result.importable, hasLength(1));
    });
  });

  group('parseHealthRoutes', () {
    test('keeps routes with locations and prefers the metadata uuid', () {
      final parsed = parseHealthRoutes([
        _route(t0, t1, [_loc(t0)], metadata: {'workout_uuid': 'w1'}),
        _route(t0, t1, const []),
        _point(
          type: HealthDataType.HEART_RATE,
          value: NumericHealthValue(numericValue: 80),
          start: t0,
          end: t1,
        ),
      ]);

      expect(parsed.routes, hasLength(1));
      expect(parsed.routes.single.workoutUuid, 'w1');
      expect(parsed.withheldWorkoutIds, isEmpty);
    });

    test('names the workouts whose route is withheld pending consent', () {
      final parsed = parseHealthRoutes([
        _route(
          t0,
          t1,
          const [],
          metadata: {'route_requires_consent': true, 'workout_uuid': 'w1'},
        ),
        _route(t0, t1, [_loc(t0)], metadata: {'workout_uuid': 'w2'}),
      ]);

      expect(parsed.routes.map((r) => r.workoutUuid), ['w2']);
      expect(parsed.withheldWorkoutIds, {'w1'});
    });

    test('names a withheld workout by the value uuid without metadata', () {
      final parsed = parseHealthRoutes([
        _point(
          type: HealthDataType.WORKOUT_ROUTE,
          value: WorkoutRouteHealthValue(
            locations: const [],
            workoutUuid: 'w3',
          ),
          start: t0,
          end: t1,
          metadata: {'route_requires_consent': true},
        ),
      ]);

      expect(parsed.routes, isEmpty);
      expect(parsed.withheldWorkoutIds, {'w3'});
    });
  });

  group('assignHealthRoutes', () {
    test('gives a route to the workout named by its uuid', () {
      final byWorkout = assignHealthRoutes(
        routes: [
          HealthRouteData(
            start: t0,
            end: t1,
            workoutUuid: 'w2',
            locations: [_loc(t0)],
          ),
        ],
        workoutPoints: [_workout('w1', t0, t1), _workout('w2', t0, t1)],
      );

      expect(byWorkout.keys, ['w2']);
    });

    test('drops a route no workout owns', () {
      final byWorkout = assignHealthRoutes(
        routes: [
          HealthRouteData(
            start: t0,
            end: t1,
            workoutUuid: 'missing',
            locations: [_loc(t0)],
          ),
        ],
        workoutPoints: [_workout('w1', t0, t1)],
      );

      expect(byWorkout, isEmpty);
    });
  });

  group('heart rate helpers', () {
    test('windows are padded by one minute and in UTC', () {
      final windows = healthHeartRateWindows([_workout('w', t0, t1)]);

      expect(windows.single.start, t0.subtract(const Duration(minutes: 1)));
      expect(windows.single.end, t1.add(const Duration(minutes: 1)));
      expect(windows.single.start.isUtc, isTrue);
    });

    test('plugin points become rounded interval samples', () {
      final samples = heartRateSamplesFromPoints([
        _point(
          type: HealthDataType.HEART_RATE,
          value: NumericHealthValue(numericValue: 120.6),
          start: t0,
          end: t1,
        ),
        _route(t0, t1, const []),
      ]);

      expect(samples, hasLength(1));
      expect(samples.single.bpm, 121);
      expect(samples.single.startMs, t0.millisecondsSinceEpoch);
      expect(samples.single.endMs, t1.millisecondsSinceEpoch);
    });

    test('native readings become rounded interval samples', () {
      final samples = heartRateSamplesFromReadings([
        HeartRateReading(start: t0, end: t1, bpm: 99.4),
      ]);

      expect(samples.single.bpm, 99);
      expect(samples.single.endMs, t1.millisecondsSinceEpoch);
    });
  });

  group('mapHealthWorkout', () {
    final index = HealthHeartRateIndex([
      HealthHeartRateSample.interval(start: t0, end: t1, bpm: 140),
    ]);

    test('returns null for a non-workout point', () {
      final point = _point(
        type: HealthDataType.HEART_RATE,
        value: NumericHealthValue(numericValue: 80),
        start: t0,
        end: t1,
      );

      expect(
        mapHealthWorkout(
          point: point,
          locations: const [],
          heartRate: index,
          routeWithheld: false,
        ),
        isNull,
      );
    });

    test('converts miles to meters and defaults other units to meters', () {
      final miles = mapHealthWorkout(
        routeWithheld: false,
        point: _workout('m', t0, t1, distance: 1, unit: HealthDataUnit.MILE),
        locations: const [],
        heartRate: index,
      )!;
      final meters = mapHealthWorkout(
        routeWithheld: false,
        point: _workout('m', t0, t1, distance: 500, unit: HealthDataUnit.METER),
        locations: const [],
        heartRate: index,
      )!;
      final unknown = mapHealthWorkout(
        routeWithheld: false,
        point: _workout(
          'm',
          t0,
          t1,
          distance: 700,
          unit: HealthDataUnit.NO_UNIT,
        ),
        locations: const [],
        heartRate: index,
      )!;
      final none = mapHealthWorkout(
        routeWithheld: false,
        point: _workout('m', t0, t1),
        locations: const [],
        heartRate: index,
      )!;

      expect(miles.distanceMeters, closeTo(1609.344, 0.01));
      expect(meters.distanceMeters, 500);
      expect(unknown.distanceMeters, 700);
      expect(none.distanceMeters, isNull);
      expect(none.type, ActivityType.run);
    });

    group('routeMayArrive', () {
      HealthWorkout map({bool? indoor, bool lateRoute = true}) =>
          mapHealthWorkout(
            routeWithheld: false,
            routeSavedLate: lateRoute,
            point: _workout('w', t0, t1, indoor: indoor),
            locations: const [],
            heartRate: index,
          )!;

      test('is set when the platform saves routes late', () {
        expect(map().routeMayArrive, isTrue);
        expect(map(indoor: false).routeMayArrive, isTrue);
      });

      test('is not set for an indoor workout or on other platforms', () {
        expect(map(indoor: true).routeMayArrive, isFalse);
        expect(map(lateRoute: false).routeMayArrive, isFalse);
      });
    });

    test('keeps the heart rate of a workout without a route', () {
      final index = HealthHeartRateIndex([
        HealthHeartRateSample.interval(
          start: t0.subtract(const Duration(seconds: 30)),
          end: t0.add(const Duration(minutes: 1)),
          bpm: 100,
        ),
        HealthHeartRateSample.interval(
          start: t0.add(const Duration(minutes: 10)),
          end: t0.add(const Duration(minutes: 10)),
          bpm: 150,
        ),
        HealthHeartRateSample.interval(
          start: t1.add(const Duration(seconds: 30)),
          end: t1.add(const Duration(seconds: 30)),
          bpm: 90,
        ),
      ]);
      final workout = mapHealthWorkout(
        routeWithheld: false,
        point: _workout('w', t0, t1),
        locations: const [],
        heartRate: index,
      )!;

      expect(workout.hasRoute, isFalse);
      expect(workout.heartRate.map((p) => (p.time, p.heartRate)), [
        (t0, 100),
        (t0.add(const Duration(minutes: 10)), 150),
      ]);
    });

    test('takes the active duration from the workout value', () {
      double? activeDurationOf(num? duration) => mapHealthWorkout(
        routeWithheld: false,
        point: _workout('w', t0, t1, duration: duration),
        locations: const [],
        heartRate: HealthHeartRateIndex(const []),
      )!.activeDurationSeconds;

      expect(activeDurationOf(1500), 1500);
      expect(activeDurationOf(1500.5), 1500.5);
      expect(activeDurationOf(0), isNull);
      expect(activeDurationOf(-3), isNull);
      expect(activeDurationOf(null), isNull);
    });

    test('marks a workout whose route is withheld', () {
      final workout = mapHealthWorkout(
        routeWithheld: true,
        point: _workout('w', t0, t1),
        locations: const [],
        heartRate: HealthHeartRateIndex(const []),
      )!;

      expect(workout.routeWithheld, isTrue);
      expect(workout.isImportable, isFalse);
    });

    test('sorts route points by time and attaches heart rate', () {
      final later = t0.add(const Duration(minutes: 10));
      final earlier = t0.add(const Duration(minutes: 5));
      final workout = mapHealthWorkout(
        routeWithheld: false,
        point: _workout('w', t0, t1),
        locations: [_loc(later), _loc(earlier)],
        heartRate: index,
      )!;

      expect(workout.sourceId, 'w');
      expect(workout.route.map((p) => p.time), [earlier, later]);
      expect(workout.route.every((p) => p.heartRate == 140), isTrue);
      expect(workout.route.first.elevation, 10);
    });
  });

  group('mapHealthWorkout origin', () {
    HealthWorkout map(HealthDataPoint point, {String? androidAppName}) =>
        mapHealthWorkout(
          point: point,
          locations: const [],
          heartRate: HealthHeartRateIndex(const []),
          routeWithheld: false,
          androidAppName: androidAppName,
        )!;

    test('is the app HealthKit names', () {
      final workout = map(
        _workout(
          'w',
          t0,
          t1,
          sourceId: 'com.strava.stravaride',
          sourceName: 'Strava',
        ),
      );

      expect(workout.originApp, 'com.strava.stravaride');
      expect(workout.originName, 'Strava');
    });

    test('is the package Health Connect names, with the name of the app', () {
      final point = _healthConnectWorkout(
        'w',
        t0,
        t1,
        packageName: 'com.sec.android.app.shealth',
      );

      final named = map(point, androidAppName: 'Samsung Health');
      expect(named.originApp, 'com.sec.android.app.shealth');
      expect(named.originName, 'Samsung Health');

      final unnamed = map(point);
      expect(unnamed.originApp, 'com.sec.android.app.shealth');
      expect(unnamed.originName, isNull);
    });
  });

  test('healthReadDiagnosticsDetails reports counts only', () {
    final workout = mapHealthWorkout(
      routeWithheld: false,
      point: _workout('w', t0, t1),
      locations: [_loc(t0)],
      heartRate: HealthHeartRateIndex(const []),
    )!;
    final withheld = mapHealthWorkout(
      routeWithheld: true,
      point: _workout('x', t0, t1),
      locations: const [],
      heartRate: HealthHeartRateIndex(const []),
    )!;

    final details = healthReadDiagnosticsDetails(
      workouts: [workout, withheld],
      routes: [
        HealthRouteData(
          start: t0,
          end: t1,
          workoutUuid: 'w',
          locations: [_loc(t0)],
        ),
        HealthRouteData(
          start: t0,
          end: t1,
          workoutUuid: null,
          locations: [_loc(t0), _loc(t1)],
        ),
      ],
      routeConsentDenied: 2,
      historyLimit: HealthHistoryLimit.possible,
      partition: const HealthWorkoutPartition(
        importable: [],
        companionSkipped: 3,
        companionSourceIds: {'com.endurain.endurain'},
        excludedSkipped: 4,
      ),
      heartRateReadings: 5,
      heartRateSource: 'series',
    );

    expect(details, {
      'workouts': 2,
      'route_samples': 2,
      'route_locations': 3,
      'routes_with_uuid': 1,
      'workouts_with_route': 1,
      'routes_withheld': 1,
      'route_read_failed': true,
      'history_limit': 'possible',
      'companion_watch_skipped': 3,
      'companion_watch_sources': 'com.endurain.endurain',
      'already_handled_skipped': 4,
      'heart_rate_readings': 5,
      'heart_rate_source': 'series',
      'route_points_with_heart_rate': 0,
    });
    // The report keeps a limited number of fields, so none may be cut off.
    expect(DiagnosticsSanitizer.details(details), details);
  });

  group('planHealthRead', () {
    final now = DateTime.utc(2026, 6, 30, 12);
    final recentStart = now
        .subtract(healthConnectHistoryWindow)
        .add(healthHistoryCutoffSafetyMargin);
    DateTime daysAgo(int days) => now.subtract(Duration(days: days));

    Future<HealthReadPlan> plan(
      DateTime start, {
      DateTime? end,
      bool android = true,
      bool history = false,
      DateTime? readableStart,
    }) => planHealthRead(
      requestedStart: start,
      end: end ?? now,
      now: now,
      isAndroid: android,
      hasHistoryAccess: () async => history,
      readableHistoryStart: () async => readableStart,
    );

    test('starts iOS reads where limited history access begins', () async {
      final readable = daysAgo(90);

      final across = await plan(
        daysAgo(400),
        android: false,
        readableStart: readable,
      );
      final before = await plan(
        daysAgo(400),
        end: daysAgo(370),
        android: false,
        readableStart: readable,
      );
      final inside = await plan(
        daysAgo(30),
        android: false,
        readableStart: readable,
      );

      expect(across.windows, [
        (start: readable, end: now, mayBeRefused: false),
      ]);
      expect(across.historyLimit, HealthHistoryLimit.reached);
      expect(before.windows, isEmpty);
      expect(before.historyLimit, HealthHistoryLimit.reached);
      expect(inside.windows, [
        (start: daysAgo(30), end: now, mayBeRefused: false),
      ]);
      expect(inside.historyLimit, HealthHistoryLimit.none);
    });

    test('reads the whole range at once when all of it is readable', () async {
      for (final (whole, start) in [
        (await plan(daysAgo(400), android: false), daysAgo(400)),
        (await plan(daysAgo(10)), daysAgo(10)),
        (await plan(daysAgo(90), history: true), daysAgo(90)),
      ]) {
        expect(whole.windows, [(start: start, end: now, mayBeRefused: false)]);
        expect(whole.historyLimit, HealthHistoryLimit.none);
      }
    });

    test('reads the part before the last 30 days on its own', () async {
      final across = await plan(daysAgo(90));
      final before = await plan(daysAgo(90), end: daysAgo(60));

      expect(across.windows, [
        (start: daysAgo(90), end: recentStart, mayBeRefused: true),
        (start: recentStart, end: now, mayBeRefused: false),
      ]);
      expect(across.historyLimit, HealthHistoryLimit.possible);
      expect(before.windows, [
        (start: daysAgo(90), end: daysAgo(60), mayBeRefused: true),
      ]);
      expect(before.historyLimit, HealthHistoryLimit.possible);
    });

    test('does not count the last 30 days as older workouts', () async {
      // The range was computed a moment before the read.
      final start = daysAgo(30).subtract(const Duration(minutes: 1));

      final recent = await plan(start);

      expect(recent.windows.first.start, start);
      expect(recent.historyLimit, HealthHistoryLimit.none);
    });
  });

  group('health read failures', () {
    test('a permission error maps to permission denied', () {
      final error = healthReadFailed(
        HealthException(
          HealthDataType.WORKOUT,
          'denied',
          errorCode: HealthErrorCode.permissionDenied,
        ),
      );

      expect(error.code, AppErrorCode.healthPermissionDenied);
    });

    test('other errors map to a read failure', () {
      final error = healthReadFailed(StateError('boom'));

      expect(error.code, AppErrorCode.healthReadFailed);
      expect(error.isTransient, isFalse);
    });

    test('detects an unavailable platform', () {
      expect(isHealthPlatformUnavailable(UnsupportedError('x')), isTrue);
      expect(isHealthPlatformUnavailable(StateError('x')), isFalse);
    });
  });
}
