import 'package:endurain/core/theme/app_theme_tokens.dart';
import 'package:endurain/core/theme/brand_colors.dart';
import 'package:material_ui/material_ui.dart';

/// How much of a target is reached. The text beside it says the same, so
/// screen readers skip the bar.
class HealthProgressBar extends StatelessWidget {
  const HealthProgressBar({super.key, required this.share});

  static const double _height = 6;

  /// 1 is the whole target; more shows as full.
  final double share;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LinearProgressIndicator(
        value: share.clamp(0, 1),
        minHeight: _height,
        borderRadius: BorderRadius.circular(AppThemeTokens.radiusInput),
        color: Theme.of(context).colorScheme.primary,
        backgroundColor: BrandColors.of(context).hairline,
        // The Material 3 dot at the end would read as a value.
        stopIndicatorRadius: 0,
        trackGap: 0,
      ),
    );
  }
}
