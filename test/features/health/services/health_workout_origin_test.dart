import 'package:endurain/features/health/services/health_workout_origin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

const _deviceId = '81AE7156-0B1D-4B8E-9B0A-3C5D7E9F1A2B';

HealthDataPoint _point({
  HealthPlatformType platform = HealthPlatformType.appleHealth,
  required String sourceId,
  String sourceName = 'App',
  String? deviceModel,
}) {
  return HealthDataPoint(
    uuid: 'uuid',
    value: WorkoutHealthValue(
      workoutActivityType: HealthWorkoutActivityType.RUNNING,
    ),
    type: HealthDataType.WORKOUT,
    unit: HealthDataUnit.NO_UNIT,
    dateFrom: DateTime.utc(2026, 5, 1, 10),
    dateTo: DateTime.utc(2026, 5, 1, 11),
    sourcePlatform: platform,
    sourceDeviceId: 'device',
    sourceId: sourceId,
    sourceName: sourceName,
    deviceModel: deviceModel,
  );
}

void main() {
  group('an Apple device', () {
    // Its source id names one device, and its source name is the one the user
    // gave it, which often holds their own.
    for (final (what, id, model, name) in [
      ('a watch', 'com.apple.health.$_deviceId', 'Watch', 'Apple Watch'),
      ('an iPhone', 'com.apple.health.$_deviceId', 'iPhone', 'iPhone'),
      ('an unknown model', 'com.apple.health.$_deviceId', 'Watch7,1', null),
      ('no model', 'com.apple.health.$_deviceId', null, null),
      (
        'a lower-case id',
        'com.apple.health.${_deviceId.toLowerCase()}',
        'Watch',
        'Apple Watch',
      ),
    ]) {
      test('with $what is sent without its id and name', () {
        expect(
          healthWorkoutOrigin(
            _point(
              sourceId: id,
              sourceName: 'Maria’s Apple Watch',
              deviceModel: model,
            ),
          ),
          (app: 'com.apple.health', name: name),
        );
      });
    }

    for (final (id, name) in [
      ('com.apple.health.GymKit', 'GymKit'),
      ('com.apple.Health', 'Health'),
      ('com.apple.Fitness', 'Fitness'),
    ]) {
      test('is not $id', () {
        expect(
          healthWorkoutOrigin(
            _point(sourceId: id, sourceName: name, deviceModel: 'iPhone'),
          ),
          (app: id, name: name),
        );
      });
    }
  });

  test('a Health Connect app is its package, never named after it', () {
    final point = _point(
      platform: HealthPlatformType.googleHealthConnect,
      sourceId: '',
      sourceName: 'com.sec.android.app.shealth',
      deviceModel: 'Galaxy Watch',
    );

    expect(healthWorkoutOrigin(point), (
      app: 'com.sec.android.app.shealth',
      name: null,
    ));
    expect(healthWorkoutOrigin(point, androidAppName: 'Samsung Health'), (
      app: 'com.sec.android.app.shealth',
      name: 'Samsung Health',
    ));
  });

  group('what the server would refuse', () {
    for (final id in [
      '',
      'app',
      '1com.example',
      'com.example.',
      'com..example',
      'com.example.läufer',
      'com.example\n',
      'com.${'a' * 252}',
    ]) {
      test('leaves out the origin for the id "${id.length} $id"', () {
        expect(healthWorkoutOrigin(_point(sourceId: id)), isNull);
      });
    }

    test('keeps an id of the longest length', () {
      final id = 'com.${'a' * 251}';

      expect(healthWorkoutOrigin(_point(sourceId: id))?.app, id);
    });

    for (final (what, name) in [
      ('an empty name', ''),
      ('a blank name', ' \u00a0 '),
      ('a line break', 'Run\nApp'),
      ('a C1 control character', 'Run\u0085App'),
      ('a direction mark', 'Run\u200fApp'),
      ('a direction override', 'Run\u202eApp'),
      ('a direction isolate', 'Run\u2066App'),
      ('a name that is too long', 'a' * 101),
    ]) {
      test('leaves out only the name for $what', () {
        expect(
          healthWorkoutOrigin(
            _point(sourceId: 'com.example.run', sourceName: name),
          ),
          (app: 'com.example.run', name: null),
        );
      });
    }

    test('counts the characters of a name, not its UTF-16 units', () {
      final name = '🏃' * 100;

      expect(
        healthWorkoutOrigin(
          _point(sourceId: 'com.example.run', sourceName: name),
        )?.name,
        name,
      );
    });
  });
}
