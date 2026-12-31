import 'package:endurain/core/theme/app_theme_tokens.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The name and the color of a stage of sleep. The colors are too alike to
/// stand alone: the name is always beside them.
extension SleepStageLabel on SleepStageType {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    SleepStageType.awake => l10n.healthStageAwake,
    SleepStageType.rem => l10n.healthStageRem,
    SleepStageType.light => l10n.healthStageLight,
    SleepStageType.deep => l10n.healthStageDeep,
  };

  Color color(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return switch (this) {
      SleepStageType.awake =>
        isDark ? AppThemeTokens.sleepAwakeDark : AppThemeTokens.sleepAwakeLight,
      SleepStageType.rem =>
        isDark ? AppThemeTokens.sleepRemDark : AppThemeTokens.sleepRemLight,
      SleepStageType.light =>
        isDark ? AppThemeTokens.sleepLightDark : AppThemeTokens.sleepLightLight,
      SleepStageType.deep =>
        isDark ? AppThemeTokens.sleepDeepDark : AppThemeTokens.sleepDeepLight,
    };
  }
}
