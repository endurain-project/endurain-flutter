import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/l10n/app_localizations.dart';

extension ActivityTypeLabel on ActivityType {
  String localizedLabel(AppLocalizations l10n) {
    return switch (this) {
      ActivityType.run => l10n.activityTypeRun,
      ActivityType.trailRun => l10n.activityTypeTrailRun,
      ActivityType.trackRun => l10n.activityTypeTrackRun,
      ActivityType.ride => l10n.activityTypeRide,
      ActivityType.gravelRide => l10n.activityTypeGravelRide,
      ActivityType.mtbRide => l10n.activityTypeMtbRide,
      ActivityType.commutingRide => l10n.activityTypeCommutingRide,
      ActivityType.ebikeRide => l10n.activityTypeEbikeRide,
      ActivityType.ebikeMountainRide => l10n.activityTypeEbikeMountainRide,
      ActivityType.walk => l10n.activityTypeWalk,
      ActivityType.hike => l10n.activityTypeHike,
      ActivityType.snowShoeing => l10n.activityTypeSnowShoeing,
      ActivityType.sailing => l10n.activityTypeSailing,
      ActivityType.rowing => l10n.activityTypeRowing,
      ActivityType.kayaking => l10n.activityTypeKayaking,
      ActivityType.standUpPaddling => l10n.activityTypeStandUpPaddling,
      ActivityType.surf => l10n.activityTypeSurf,
      ActivityType.windsurf => l10n.activityTypeWindsurf,
      ActivityType.openWaterSwimming => l10n.activityTypeOpenWaterSwimming,
      ActivityType.alpineSki => l10n.activityTypeAlpineSki,
      ActivityType.nordicSki => l10n.activityTypeNordicSki,
      ActivityType.snowboard => l10n.activityTypeSnowboard,
      ActivityType.iceSkate => l10n.activityTypeIceSkate,
      ActivityType.inlineSkating => l10n.activityTypeInlineSkating,
      ActivityType.other => l10n.activityTypeOther,
    };
  }
}

/// The localized heading of an [ActivityTypeGroup] section in the type picker.
extension ActivityTypeGroupLabel on ActivityTypeGroup {
  /// The heading of this group in the language of [l10n].
  String localizedLabel(AppLocalizations l10n) {
    return switch (this) {
      ActivityTypeGroup.running => l10n.activityTypeGroupRunning,
      ActivityTypeGroup.cycling => l10n.activityTypeGroupCycling,
      ActivityTypeGroup.walking => l10n.activityTypeGroupWalking,
      ActivityTypeGroup.water => l10n.activityTypeGroupWater,
      ActivityTypeGroup.winter => l10n.activityTypeGroupWinter,
      ActivityTypeGroup.other => l10n.activityTypeOther,
    };
  }
}
