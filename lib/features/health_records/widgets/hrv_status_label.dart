import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/l10n/app_localizations.dart';

/// Names how a night's heart rate variability compares with the usual.
extension HrvStatusLabel on HrvStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    HrvStatus.balanced => l10n.healthHrvBalanced,
    HrvStatus.unbalanced => l10n.healthHrvUnbalanced,
    HrvStatus.low => l10n.healthHrvLow,
    HrvStatus.poor => l10n.healthHrvPoor,
  };
}
