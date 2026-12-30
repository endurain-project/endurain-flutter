import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// What a health screen says instead of values: an icon, a headline, a line of
/// text and what to do next.
class HealthMessage extends StatelessWidget {
  const HealthMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actions = const [],
  });

  static const double _iconSize = 56;
  static const double _maxWidth = 420;

  /// Drawn large, in the brand color.
  final AdaptiveIcon icon;
  final String title;
  final String? message;

  /// The next steps, the main one first.
  final List<AdaptiveButton> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Padding(
          padding: const EdgeInsets.all(UIConstants.paddingLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdaptiveIcon(
                materialIcon: icon.materialIcon,
                cupertinoIcon: icon.cupertinoIcon,
                size: _iconSize,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: UIConstants.paddingStandard),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              if (message case final message?) ...[
                const SizedBox(height: UIConstants.paddingCompact),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              for (final action in actions) ...[
                const SizedBox(height: UIConstants.paddingStandard),
                action,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
