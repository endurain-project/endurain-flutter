import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/shared/adaptive/adaptive_list_section.dart';
import 'package:endurain/shared/adaptive/adaptive_selectable_list_tile.dart';
import 'package:material_ui/material_ui.dart';

/// One selectable entry of [showAdaptiveChoicePicker].
class AdaptiveChoice<T> {
  const AdaptiveChoice({
    required this.value,
    required this.label,
    this.sectionTitle,
  });

  final T value;
  final String label;

  /// The heading of the section this entry is listed under, or `null` for a
  /// flat list. Consecutive entries with the same title share one section.
  final String? sectionTitle;
}

/// Asks the user to pick one of [choices].
///
/// Renders a Cupertino action sheet on Apple platforms and a Material
/// [SimpleDialog] elsewhere. The entry equal to [selected] is marked with a
/// check mark and read as selected by screen readers. Resolves to the picked
/// value, or `null` when dismissed or when the cancel button of the action
/// sheet is used.
///
/// When the entries carry a [AdaptiveChoice.sectionTitle], a long list is
/// shown instead as a sheet of titled sections that scrolls: a bottom sheet
/// on Material and a modal popup on Apple platforms.
Future<T?> showAdaptiveChoicePicker<T>({
  required BuildContext context,
  required String title,
  required List<AdaptiveChoice<T>> choices,
  required String cancelLabel,
  T? selected,
}) {
  if (choices.any((choice) => choice.sectionTitle != null)) {
    final sheet = _SectionedChoiceSheet<T>(
      title: title,
      choices: choices,
      selected: selected,
      cancelLabel: cancelLabel,
    );
    if (PlatformUtils.isApplePlatform) {
      return showCupertinoModalPopup<T>(
        context: context,
        builder: (_) => sheet,
      );
    }
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => sheet,
    );
  }
  if (PlatformUtils.isApplePlatform) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(title),
        actions: [
          for (final choice in choices)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(context, choice.value),
              child: Semantics(
                selected: choice.value == selected,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (choice.value == selected) ...[
                      const Icon(CupertinoIcons.check_mark, size: 18),
                      const SizedBox(width: UIConstants.paddingCompact),
                    ],
                    Flexible(child: Text(choice.label)),
                  ],
                ),
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: Text(cancelLabel),
        ),
      ),
    );
  }
  return showDialog<T>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        for (final choice in choices)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, choice.value),
            child: Semantics(
              selected: choice.value == selected,
              child: Row(
                children: [
                  Expanded(child: Text(choice.label)),
                  if (choice.value == selected)
                    const Icon(Icons.check, size: 18),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

/// The scrolling list of titled sections [showAdaptiveChoicePicker] shows for
/// entries with a [AdaptiveChoice.sectionTitle].
class _SectionedChoiceSheet<T> extends StatelessWidget {
  const _SectionedChoiceSheet({
    required this.title,
    required this.choices,
    required this.selected,
    required this.cancelLabel,
  });

  final String title;
  final List<AdaptiveChoice<T>> choices;
  final T? selected;
  final String cancelLabel;

  /// The share of the screen height the sheet takes.
  static const double _heightFactor = 0.85;

  @override
  Widget build(BuildContext context) {
    final isApple = PlatformUtils.isApplePlatform;
    final list = ListView(
      padding: const EdgeInsets.fromLTRB(
        UIConstants.paddingStandard,
        0,
        UIConstants.paddingStandard,
        UIConstants.paddingStandard,
      ),
      children: [
        for (final section in _sections())
          Padding(
            padding: const EdgeInsets.only(bottom: UIConstants.paddingMedium),
            child: AdaptiveListSection(
              header: section.key,
              children: [
                for (final choice in section.value)
                  AdaptiveSelectableListTile(
                    title: choice.label,
                    selected: choice.value == selected,
                    onTap: () => Navigator.pop(context, choice.value),
                  ),
              ],
            ),
          ),
      ],
    );
    if (!isApple) {
      return FractionallySizedBox(
        heightFactor: _heightFactor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                UIConstants.paddingStandard,
                0,
                UIConstants.paddingStandard,
                UIConstants.paddingCompact,
              ),
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            Expanded(child: list),
          ],
        ),
      );
    }
    final textStyle = CupertinoTheme.of(context).textTheme.textStyle;
    return Container(
      height: MediaQuery.sizeOf(context).height * _heightFactor,
      color: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      child: SafeArea(
        top: false,
        child: DefaultTextStyle(
          style: textStyle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: UIConstants.paddingStandard,
                  vertical: UIConstants.paddingCompact,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: textStyle.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      child: Text(cancelLabel),
                    ),
                  ],
                ),
              ),
              Expanded(child: list),
            ],
          ),
        ),
      ),
    );
  }

  /// The entries grouped, in order, by their consecutive section title.
  Iterable<MapEntry<String?, List<AdaptiveChoice<T>>>> _sections() {
    final sections = <MapEntry<String?, List<AdaptiveChoice<T>>>>[];
    for (final choice in choices) {
      if (sections.isEmpty || sections.last.key != choice.sectionTitle) {
        sections.add(MapEntry(choice.sectionTitle, []));
      }
      sections.last.value.add(choice);
    }
    return sections;
  }
}
