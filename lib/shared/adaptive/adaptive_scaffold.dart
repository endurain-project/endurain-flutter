import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/map_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    this.title,
    required this.body,
    this.leading,
    this.actions = const [],
    this.floatingActionButton,
    this.safeArea = true,
  });

  final String? title;
  final Widget body;
  final Widget? leading;

  /// Buttons at the end of the title bar, the main one last. Use
  /// `AdaptiveBarButton`.
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    // Android 15+ (API 35) and modern iOS both draw edge-to-edge by default,
    // so every platform branch below must apply the SafeArea itself instead
    // of relying on the host Scaffold: Scaffold only strips the *top* inset
    // when an AppBar is present and only strips the *bottom* inset when a
    // bottomNavigationBar is present, so a plain body would otherwise render
    // under the transparent status bar / gesture navigation bar.
    final content = safeArea ? SafeArea(child: body) : body;

    if (PlatformUtils.isApplePlatform) {
      return CupertinoPageScaffold(
        navigationBar: title == null && leading == null
            ? null
            : CupertinoNavigationBar(
                middle: title == null ? null : Text(title!),
                leading: leading,
                trailing: actions.isEmpty
                    ? null
                    : Row(mainAxisSize: MainAxisSize.min, children: actions),
              ),
        child: _withFloatingActionButton(content),
      );
    }

    return Scaffold(
      appBar: title == null && leading == null
          ? null
          : AppBar(
              title: title == null ? null : Text(title!),
              leading: leading,
              actions: actions,
            ),
      body: _withFloatingActionButton(content),
    );
  }

  /// Stacks [floatingActionButton] over [content] at the bottom-right using the
  /// SafeArea inset + [LocationMarkerConstants.buttonOuterPadding] model so the
  /// button lines up identically on every platform. Returns [content] unchanged
  /// when no floating action button is provided.
  Widget _withFloatingActionButton(Widget content) {
    if (floatingActionButton == null) {
      return content;
    }

    return Stack(
      children: [
        content,
        SafeArea(
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.all(
                LocationMarkerConstants.buttonOuterPadding,
              ),
              child: floatingActionButton,
            ),
          ),
        ),
      ],
    );
  }
}
