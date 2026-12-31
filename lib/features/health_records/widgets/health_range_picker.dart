import 'package:endurain/features/health_records/models/health_range.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// Chooses how far back a metric's page looks.
class HealthRangePicker extends StatelessWidget {
  const HealthRangePicker({
    super.key,
    required this.range,
    required this.onChanged,
  });

  final HealthRange range;
  final ValueChanged<HealthRange> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdaptiveSegmentedControl<HealthRange>(
      labels: {
        for (final range in HealthRange.values)
          range: switch (range) {
            HealthRange.week => l10n.healthRangeWeek,
            HealthRange.month => l10n.healthRangeMonth,
            HealthRange.quarter => l10n.healthRangeQuarter,
            HealthRange.year => l10n.healthRangeYear,
            HealthRange.all => l10n.healthRangeAll,
          },
      },
      selected: range,
      onChanged: onChanged,
    );
  }
}
