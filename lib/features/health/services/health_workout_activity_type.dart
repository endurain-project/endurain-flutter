import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:health/health.dart';

/// The [ActivityType] a workout of Apple Health or Health Connect is imported
/// as.
extension HealthWorkoutActivityTypeMapping on HealthWorkoutActivityType {
  /// The Endurain type of this workout type, or [ActivityType.other] when
  /// Endurain has none for it or it covers several.
  ///
  /// Every type is named, so one a plugin update adds must be mapped here.
  ActivityType get activityType => switch (this) {
    HealthWorkoutActivityType.RUNNING ||
    HealthWorkoutActivityType.RUNNING_TREADMILL ||
    HealthWorkoutActivityType.WHEELCHAIR_RUN_PACE => ActivityType.run,
    HealthWorkoutActivityType.BIKING ||
    HealthWorkoutActivityType.BIKING_STATIONARY ||
    HealthWorkoutActivityType.HAND_CYCLING => ActivityType.ride,
    HealthWorkoutActivityType.WALKING ||
    HealthWorkoutActivityType.WALKING_TREADMILL ||
    HealthWorkoutActivityType.WHEELCHAIR_WALK_PACE => ActivityType.walk,
    HealthWorkoutActivityType.HIKING => ActivityType.hike,
    HealthWorkoutActivityType.SNOWSHOEING => ActivityType.snowShoeing,
    HealthWorkoutActivityType.SAILING => ActivityType.sailing,
    HealthWorkoutActivityType.ROWING ||
    HealthWorkoutActivityType.ROWING_MACHINE => ActivityType.rowing,
    HealthWorkoutActivityType.SURFING => ActivityType.surf,
    HealthWorkoutActivityType.SWIMMING_OPEN_WATER =>
      ActivityType.openWaterSwimming,
    HealthWorkoutActivityType.DOWNHILL_SKIING => ActivityType.alpineSki,
    HealthWorkoutActivityType.CROSS_COUNTRY_SKIING => ActivityType.nordicSki,
    HealthWorkoutActivityType.SNOWBOARDING => ActivityType.snowboard,
    HealthWorkoutActivityType.ICE_SKATING => ActivityType.iceSkate,
    // Each of these covers several sports, so the import does not pick one:
    // Health Connect has one type for downhill and cross-country skiing, and
    // HealthKit one for ice and inline skating.
    HealthWorkoutActivityType.PADDLE_SPORTS ||
    HealthWorkoutActivityType.SKATING ||
    HealthWorkoutActivityType.SKIING ||
    HealthWorkoutActivityType.SNOW_SPORTS ||
    HealthWorkoutActivityType.SWIMMING ||
    HealthWorkoutActivityType.WATER_SPORTS => ActivityType.other,
    // Endurain has no type for these.
    HealthWorkoutActivityType.AMERICAN_FOOTBALL ||
    HealthWorkoutActivityType.ARCHERY ||
    HealthWorkoutActivityType.AUSTRALIAN_FOOTBALL ||
    HealthWorkoutActivityType.BADMINTON ||
    HealthWorkoutActivityType.BARRE ||
    HealthWorkoutActivityType.BASEBALL ||
    HealthWorkoutActivityType.BASKETBALL ||
    HealthWorkoutActivityType.BOWLING ||
    HealthWorkoutActivityType.BOXING ||
    HealthWorkoutActivityType.CALISTHENICS ||
    HealthWorkoutActivityType.CARDIO_DANCE ||
    HealthWorkoutActivityType.CLIMBING ||
    HealthWorkoutActivityType.COOLDOWN ||
    HealthWorkoutActivityType.CORE_TRAINING ||
    HealthWorkoutActivityType.CRICKET ||
    HealthWorkoutActivityType.CROSS_TRAINING ||
    HealthWorkoutActivityType.CURLING ||
    HealthWorkoutActivityType.DANCING ||
    HealthWorkoutActivityType.DISC_SPORTS ||
    HealthWorkoutActivityType.ELLIPTICAL ||
    HealthWorkoutActivityType.EQUESTRIAN_SPORTS ||
    HealthWorkoutActivityType.FENCING ||
    HealthWorkoutActivityType.FISHING ||
    HealthWorkoutActivityType.FITNESS_GAMING ||
    HealthWorkoutActivityType.FLEXIBILITY ||
    HealthWorkoutActivityType.FRISBEE_DISC ||
    HealthWorkoutActivityType.FUNCTIONAL_STRENGTH_TRAINING ||
    HealthWorkoutActivityType.GOLF ||
    HealthWorkoutActivityType.GUIDED_BREATHING ||
    HealthWorkoutActivityType.GYMNASTICS ||
    HealthWorkoutActivityType.HANDBALL ||
    HealthWorkoutActivityType.HIGH_INTENSITY_INTERVAL_TRAINING ||
    HealthWorkoutActivityType.HOCKEY ||
    HealthWorkoutActivityType.HUNTING ||
    HealthWorkoutActivityType.JUMP_ROPE ||
    HealthWorkoutActivityType.KICKBOXING ||
    HealthWorkoutActivityType.LACROSSE ||
    HealthWorkoutActivityType.MARTIAL_ARTS ||
    HealthWorkoutActivityType.MIND_AND_BODY ||
    HealthWorkoutActivityType.MIXED_CARDIO ||
    HealthWorkoutActivityType.OTHER ||
    HealthWorkoutActivityType.PARAGLIDING ||
    HealthWorkoutActivityType.PICKLEBALL ||
    HealthWorkoutActivityType.PILATES ||
    HealthWorkoutActivityType.PLAY ||
    HealthWorkoutActivityType.PREPARATION_AND_RECOVERY ||
    HealthWorkoutActivityType.RACQUETBALL ||
    HealthWorkoutActivityType.ROCK_CLIMBING ||
    HealthWorkoutActivityType.RUGBY ||
    HealthWorkoutActivityType.SCUBA_DIVING ||
    HealthWorkoutActivityType.SOCCER ||
    HealthWorkoutActivityType.SOCIAL_DANCE ||
    HealthWorkoutActivityType.SOFTBALL ||
    HealthWorkoutActivityType.SQUASH ||
    HealthWorkoutActivityType.STAIRS ||
    HealthWorkoutActivityType.STAIR_CLIMBING ||
    HealthWorkoutActivityType.STAIR_CLIMBING_MACHINE ||
    HealthWorkoutActivityType.STEP_TRAINING ||
    HealthWorkoutActivityType.STRENGTH_TRAINING ||
    HealthWorkoutActivityType.SWIMMING_POOL ||
    HealthWorkoutActivityType.TABLE_TENNIS ||
    HealthWorkoutActivityType.TAI_CHI ||
    HealthWorkoutActivityType.TENNIS ||
    HealthWorkoutActivityType.TRACK_AND_FIELD ||
    HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING ||
    HealthWorkoutActivityType.UNDERWATER_DIVING ||
    HealthWorkoutActivityType.VOLLEYBALL ||
    HealthWorkoutActivityType.WATER_FITNESS ||
    HealthWorkoutActivityType.WATER_POLO ||
    HealthWorkoutActivityType.WEIGHTLIFTING ||
    HealthWorkoutActivityType.WHEELCHAIR ||
    HealthWorkoutActivityType.WRESTLING ||
    HealthWorkoutActivityType.YOGA => ActivityType.other,
  };
}
