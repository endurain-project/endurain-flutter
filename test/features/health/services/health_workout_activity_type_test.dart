import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/health/services/health_workout_activity_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

/// Every workout type that is imported as a sport; the others are `other`.
const _sports = {
  HealthWorkoutActivityType.RUNNING: ActivityType.run,
  HealthWorkoutActivityType.RUNNING_TREADMILL: ActivityType.run,
  HealthWorkoutActivityType.WHEELCHAIR_RUN_PACE: ActivityType.run,
  HealthWorkoutActivityType.BIKING: ActivityType.ride,
  HealthWorkoutActivityType.BIKING_STATIONARY: ActivityType.ride,
  HealthWorkoutActivityType.HAND_CYCLING: ActivityType.ride,
  HealthWorkoutActivityType.WALKING: ActivityType.walk,
  HealthWorkoutActivityType.WALKING_TREADMILL: ActivityType.walk,
  HealthWorkoutActivityType.WHEELCHAIR_WALK_PACE: ActivityType.walk,
  HealthWorkoutActivityType.HIKING: ActivityType.hike,
  HealthWorkoutActivityType.SNOWSHOEING: ActivityType.snowShoeing,
  HealthWorkoutActivityType.SAILING: ActivityType.sailing,
  HealthWorkoutActivityType.ROWING: ActivityType.rowing,
  HealthWorkoutActivityType.ROWING_MACHINE: ActivityType.rowing,
  HealthWorkoutActivityType.SURFING: ActivityType.surf,
  HealthWorkoutActivityType.SWIMMING_OPEN_WATER: ActivityType.openWaterSwimming,
  HealthWorkoutActivityType.DOWNHILL_SKIING: ActivityType.alpineSki,
  HealthWorkoutActivityType.CROSS_COUNTRY_SKIING: ActivityType.nordicSki,
  HealthWorkoutActivityType.SNOWBOARDING: ActivityType.snowboard,
  HealthWorkoutActivityType.ICE_SKATING: ActivityType.iceSkate,
};

void main() {
  group('the activity type of a health workout', () {
    for (final MapEntry(key: workout, value: expected) in _sports.entries) {
      test('${workout.name} is ${expected.name}', () {
        expect(workout.activityType, expected);
      });
    }

    test('is other for everything else', () {
      for (final workout in HealthWorkoutActivityType.values) {
        if (_sports.containsKey(workout)) continue;
        expect(workout.activityType, ActivityType.other, reason: workout.name);
      }
    });
  });
}
