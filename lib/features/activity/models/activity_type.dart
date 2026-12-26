import 'package:endurain/core/utils/tcx_document_builder.dart';

/// The sport family an [ActivityType] is listed under in the type picker.
enum ActivityTypeGroup { running, cycling, walking, water, winter, other }

/// An activity type the app records, by the key the Endurain server uses.
///
/// The types are the ones the server supports that a phone can record with a
/// GPS track. Declaration order is the order the picker lists them in, grouped
/// as [group] says.
enum ActivityType {
  run('run', ActivityTypeGroup.running),
  trailRun('trail_run', ActivityTypeGroup.running),
  trackRun('track_run', ActivityTypeGroup.running),
  ride('ride', ActivityTypeGroup.cycling),
  gravelRide('gravel_ride', ActivityTypeGroup.cycling),
  mtbRide('mtb_ride', ActivityTypeGroup.cycling),
  commutingRide('commuting_ride', ActivityTypeGroup.cycling),
  ebikeRide('ebike_ride', ActivityTypeGroup.cycling),
  ebikeMountainRide('ebike_mountain_ride', ActivityTypeGroup.cycling),
  walk('walk', ActivityTypeGroup.walking),
  hike('hike', ActivityTypeGroup.walking),
  snowShoeing('snow_shoeing', ActivityTypeGroup.walking),
  sailing('sailing', ActivityTypeGroup.water),
  rowing('rowing', ActivityTypeGroup.water),
  kayaking('kayaking', ActivityTypeGroup.water),
  standUpPaddling('stand_up_paddling', ActivityTypeGroup.water),
  surf('surf', ActivityTypeGroup.water),
  windsurf('windsurf', ActivityTypeGroup.water),
  openWaterSwimming('open_water_swimming', ActivityTypeGroup.water),
  alpineSki('alpine_ski', ActivityTypeGroup.winter),
  nordicSki('nordic_ski', ActivityTypeGroup.winter),
  snowboard('snowboard', ActivityTypeGroup.winter),
  iceSkate('ice_skate', ActivityTypeGroup.winter),
  inlineSkating('inline_skating', ActivityTypeGroup.other),
  other('other', ActivityTypeGroup.other);

  const ActivityType(this.apiValue, this.group);

  final String apiValue;

  /// The picker section this type is listed under.
  final ActivityTypeGroup group;

  /// Whether this is an activity on foot: the running, walking and hiking
  /// types and snowshoeing, as the server groups them.
  ///
  /// A recording on foot shows pace rather than speed, and a GPX holds its
  /// cadence as the rate of one leg, half the steps per minute the app records
  /// and shows. The server doubles that cadence for these activities only.
  bool get isOnFoot => switch (group) {
    ActivityTypeGroup.running || ActivityTypeGroup.walking => true,
    ActivityTypeGroup.cycling ||
    ActivityTypeGroup.water ||
    ActivityTypeGroup.winter ||
    ActivityTypeGroup.other => false,
  };

  /// The sport a TCX file names for this activity.
  ///
  /// TCX names only running, biking and other, so every other activity is
  /// written as other; the server types it as a workout until its type is set
  /// ([needsServerTypeAfterTcxUpload]).
  TcxSport get tcxSport => switch (this) {
    ActivityType.run ||
    ActivityType.trailRun ||
    ActivityType.trackRun => TcxSport.running,
    ActivityType.ride ||
    ActivityType.gravelRide ||
    ActivityType.mtbRide ||
    ActivityType.commutingRide ||
    ActivityType.ebikeRide ||
    ActivityType.ebikeMountainRide => TcxSport.biking,
    ActivityType.walk ||
    ActivityType.hike ||
    ActivityType.snowShoeing ||
    ActivityType.sailing ||
    ActivityType.rowing ||
    ActivityType.kayaking ||
    ActivityType.standUpPaddling ||
    ActivityType.surf ||
    ActivityType.windsurf ||
    ActivityType.openWaterSwimming ||
    ActivityType.alpineSki ||
    ActivityType.nordicSki ||
    ActivityType.snowboard ||
    ActivityType.iceSkate ||
    ActivityType.inlineSkating ||
    ActivityType.other => TcxSport.other,
  };

  /// The type the server gives an activity whose TCX file names
  /// [tcxSport]: a run, a ride or, for other, a workout.
  String get serverTypeFromTcx => switch (tcxSport) {
    TcxSport.running => ActivityType.run.apiValue,
    TcxSport.biking => ActivityType.ride.apiValue,
    TcxSport.other => 'workout',
  };

  /// Whether the type the server gives this activity from a TCX file is not
  /// this one, so its type must be set after the upload.
  bool get needsServerTypeAfterTcxUpload =>
      this != ActivityType.other && apiValue != serverTypeFromTcx;

  static ActivityType fromApiValue(String? value) {
    for (final type in values) {
      if (type.apiValue == value) {
        return type;
      }
    }
    return ActivityType.other;
  }
}
