import 'package:endurain/core/utils/health_value_formatter.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/l10n/app_localizations.dart';

/// Names a fasting protocol.
extension FastingTypeLabel on FastingType {
  String localizedLabel(AppLocalizations l10n, HealthValueFormatter values) =>
      switch (this) {
        // Hours of fasting and of eating, written alike everywhere.
        FastingType.sixteenEight ||
        FastingType.eighteenSix ||
        FastingType.twentyFour => wireName,
        FastingType.oneMealADay => l10n.healthFastOneMealADay,
        FastingType.oneDay ||
        FastingType.dayAndAHalf ||
        FastingType.twoDays ||
        FastingType.threeDays => values.duration(
          hours! * Duration.secondsPerHour,
        ),
        FastingType.custom => l10n.healthFastCustom,
      };
}

/// Names how a fast went.
extension FastingStatusLabel on FastingStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    FastingStatus.inProgress => l10n.healthFastStatusInProgress,
    FastingStatus.completed => l10n.healthFastStatusCompleted,
    FastingStatus.broken => l10n.healthFastStatusBroken,
    FastingStatus.cancelled => l10n.healthFastStatusCancelled,
  };
}
