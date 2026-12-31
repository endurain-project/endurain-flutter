import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// A figure with its name below it.
typedef HealthStat = ({String label, String value});

/// A card of figures, up to three in a row.
class HealthStatsCard extends StatelessWidget {
  const HealthStatsCard({super.key, required this.stats});

  /// The narrowest a figure and its name can be read in.
  static const double _minWidth = 96;
  static const int _maxColumns = 3;

  final List<HealthStat> stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final minWidth = MediaQuery.textScalerOf(context).scale(_minWidth);
    return AdaptiveCard(
      child: Padding(
        padding: const EdgeInsets.all(UIConstants.paddingStandard),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const gap = UIConstants.paddingMedium;
            final columns = ((constraints.maxWidth + gap) ~/ (minWidth + gap))
                .clamp(
                  1,
                  stats.length < _maxColumns ? stats.length : _maxColumns,
                );
            final width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: UIConstants.paddingStandard,
              children: [
                for (final (:label, :value) in stats)
                  SizedBox(
                    // Less a hair, so rounding never pushes one down a row.
                    width: width - 0.01,
                    child: MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(value, style: theme.titleMedium),
                          Text(label, style: theme.bodySmall),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
