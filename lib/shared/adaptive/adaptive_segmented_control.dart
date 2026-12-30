import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

/// A choice of one out of a few short labels, side by side.
///
/// A label never wraps: when one is too long for its share of the row, all of
/// them get smaller.
class AdaptiveSegmentedControl<T extends Object> extends StatelessWidget {
  const AdaptiveSegmentedControl({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  /// The most segments whose selected one has room for a check mark.
  static const int _maxCheckMarked = 3;

  final Map<T, String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    if (PlatformUtils.isApplePlatform) {
      final labelColor = CupertinoColors.label.resolveFrom(context);
      return SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<T>(
          groupValue: selected,
          children: {
            for (final (index, value) in labels.keys.indexed)
              value: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _label(index, TextStyle(color: labelColor)),
              ),
          },
          onValueChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      );
    }

    return SegmentedButton<T>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: labels.length <= _maxCheckMarked,
      style: labels.length <= _maxCheckMarked
          ? null
          : SegmentedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: UIConstants.paddingSmall,
              ),
            ),
      segments: [
        for (final (index, value) in labels.keys.indexed)
          ButtonSegment<T>(value: value, label: _label(index)),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onChanged(selection.single),
    );
  }

  /// The label at [index]. It takes the room of the longest one, so that they
  /// all shrink alike.
  Widget _label(int index, [TextStyle? style]) => FittedBox(
    fit: BoxFit.scaleDown,
    child: IndexedStack(
      index: index,
      alignment: Alignment.center,
      children: [
        for (final label in labels.values)
          Text(label, style: style, maxLines: 1),
      ],
    ),
  );
}
