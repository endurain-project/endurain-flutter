import 'package:endurain/features/health_records/models/bowel_movement.dart';
import 'package:endurain/l10n/app_localizations.dart';

/// Names the colors of a bowel movement.
extension StoolColorLabel on StoolColor {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    StoolColor.brown => l10n.healthStoolBrown,
    StoolColor.darkBrown => l10n.healthStoolDarkBrown,
    StoolColor.lightBrown => l10n.healthStoolLightBrown,
    StoolColor.yellow => l10n.healthStoolYellow,
    StoolColor.green => l10n.healthStoolGreen,
    StoolColor.black => l10n.healthStoolBlack,
    StoolColor.red => l10n.healthStoolRed,
    StoolColor.white => l10n.healthStoolWhite,
  };
}

/// Says what was noted of a bowel movement.
extension BowelMovementLabel on BowelMovement {
  /// The type, the color and the notes, or `null` when nothing was noted.
  String? localizedDetails(AppLocalizations l10n) {
    final details = [
      if (bristolType case final type?) l10n.healthBristolType('$type'),
      ?color?.localizedLabel(l10n),
      ?notes,
    ];
    return details.isEmpty ? null : details.join(' \u00b7 ');
  }
}

/// What a stool of the Bristol [type] looks like, with its number; `null` for
/// a type that is not on the scale.
String? bristolTypeDescription(AppLocalizations l10n, int type) =>
    switch (type) {
      1 => l10n.healthBristol1,
      2 => l10n.healthBristol2,
      3 => l10n.healthBristol3,
      4 => l10n.healthBristol4,
      5 => l10n.healthBristol5,
      6 => l10n.healthBristol6,
      7 => l10n.healthBristol7,
      _ => null,
    };
