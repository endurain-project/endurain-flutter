import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

/// A choice of one out of a few short labels, side by side.
///
/// A label never wraps: one that is too long for its share of the row gets
/// smaller instead.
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
            for (final entry in labels.entries)
              entry.key: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _label(entry.value, TextStyle(color: labelColor)),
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
        for (final entry in labels.entries)
          ButtonSegment<T>(value: entry.key, label: _label(entry.value)),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onChanged(selection.single),
    );
  }

  static Widget _label(String text, [TextStyle? style]) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, style: style, maxLines: 1),
  );
}
