import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Shows an [AdaptiveSheet] over the whole screen: a bottom sheet on Material
/// and a modal popup on Apple platforms. Resolves to what the sheet pops with,
/// or `null` when it is dismissed.
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  if (PlatformUtils.isApplePlatform) {
    return showCupertinoModalPopup<T>(context: context, builder: builder);
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: builder,
  );
}

/// A sheet with a title. It is as tall as [child], up to most of the screen,
/// and stays above the keyboard.
class AdaptiveSheet extends StatelessWidget {
  const AdaptiveSheet({
    super.key,
    required this.title,
    required this.closeLabel,
    required this.child,
  });

  /// The largest share of the screen's height the sheet takes.
  static const double _largestShare = 0.85;
  static const double _cornerRadius = 14;

  final String title;

  /// The button that closes the sheet on Apple platforms. Material has the
  /// drag handle and the back button.
  final String closeLabel;

  /// Scrolls by itself when it can be taller than the sheet.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final roomAboveKeyboard = media.size.height - keyboard - media.padding.top;
    final largest = media.size.height * _largestShare;
    final sheet = ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: roomAboveKeyboard < largest ? roomAboveKeyboard : largest,
        maxWidth: UIConstants.readableContentMaxWidth,
      ),
      child: PlatformUtils.isApplePlatform
          ? _cupertino(context)
          : _material(context),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: sheet,
    );
  }

  Widget _material(BuildContext context) => SafeArea(
    top: false,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            UIConstants.paddingStandard,
            0,
            UIConstants.paddingStandard,
            UIConstants.paddingCompact,
          ),
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
        ),
        Flexible(child: child),
      ],
    ),
  );

  Widget _cupertino(BuildContext context) {
    final textStyle = CupertinoTheme.of(context).textTheme.textStyle;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(_cornerRadius),
      ),
      child: ColoredBox(
        color: CupertinoColors.systemGroupedBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: DefaultTextStyle(
            style: textStyle,
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: textStyle.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.maybePop(context),
                        child: Text(closeLabel),
                      ),
                    ],
                  ),
                ),
                Flexible(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
