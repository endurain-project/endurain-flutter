import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/features/health_records/widgets/health_value_text.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// One metric on the Health tab: its icon and name, today's value, and what
/// puts the value into context.
class HealthCard extends StatelessWidget {
  const HealthCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.caption,
    this.context,
    this.contextBeside = false,
    this.selected = false,
    this.onAdd,
    this.addLabel,
  });

  static const double _iconSize = 18;

  /// How far the add button reaches into the content.
  static const double _addButtonInset = 32;

  /// Shown for a value there is none of.
  static const String _none = '\u2013';

  final AdaptiveIcon icon;
  final String title;

  /// With its unit, or `null` without one.
  final String? value;

  /// A line below the value.
  final String? caption;

  /// A line or a bar that shows where the value stands.
  final Widget? context;

  /// Puts [context] beside the value, on a card as wide as the screen.
  final bool contextBeside;
  final VoidCallback onTap;

  /// Whether the metric is the one shown beside the tab.
  final bool selected;

  /// Logs an entry of the metric, with a button in the corner.
  final VoidCallback? onAdd;

  /// What the button does, for screen readers.
  final String? addLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final graphic = this.context;
    final caption = this.caption;
    final onAdd = this.onAdd;
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AdaptiveIcon(
              materialIcon: icon.materialIcon,
              cupertinoIcon: icon.cupertinoIcon,
              size: _iconSize,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: UIConstants.paddingCompact),
            Expanded(child: Text(title, style: theme.textTheme.bodyMedium)),
            // The button lies over the card, so that it is one of its own.
            if (onAdd != null && !contextBeside)
              const SizedBox(width: _addButtonInset),
          ],
        ),
        const SizedBox(height: UIConstants.paddingSmall),
        HealthValueText(value ?? _none),
        if (contextBeside && caption != null)
          Text(caption, style: theme.textTheme.bodySmall),
      ],
    );
    final card = AdaptiveCard(
      onTap: onTap,
      selected: selected,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          UIConstants.paddingMedium,
          UIConstants.paddingMedium,
          UIConstants.paddingMedium +
              (onAdd != null && contextBeside ? _addButtonInset : 0),
          UIConstants.paddingMedium,
        ),
        child: contextBeside
            ? Row(
                children: [
                  Expanded(child: head),
                  if (graphic != null) ...[
                    const SizedBox(width: UIConstants.paddingStandard),
                    Expanded(child: graphic),
                  ],
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  head,
                  if (graphic != null) ...[
                    const SizedBox(height: UIConstants.paddingCompact),
                    graphic,
                  ],
                  if (caption != null) ...[
                    const SizedBox(height: UIConstants.paddingSmall),
                    Text(caption, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
      ),
    );
    if (onAdd == null) return card;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        card,
        PositionedDirectional(
          top: 0,
          end: 0,
          child: AdaptiveBarButton(
            label: addLabel ?? title,
            materialIcon: Icons.add,
            cupertinoIcon: CupertinoIcons.add,
            onPressed: onAdd,
          ),
        ),
      ],
    );
  }
}

/// Lays cards out two in a row, or one below the other where the text is too
/// large for two.
class HealthCardGrid extends StatelessWidget {
  const HealthCardGrid({super.key, required this.children});

  /// How much larger than usual text may be for two cards in a row.
  static const double _largestTextScale = 1.35;

  static const double _gap = UIConstants.paddingMedium;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final columns =
        MediaQuery.textScalerOf(context).scale(1) > _largestTextScale ? 1 : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        for (var start = 0; start < children.length; start += columns)
          // Cards beside each other are as tall as the taller one.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: [
                for (var i = start; i < start + columns; i++)
                  Expanded(
                    child: i < children.length
                        ? children[i]
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
