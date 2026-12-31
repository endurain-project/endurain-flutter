import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// The title bar of a health screen, or, for one shown beside the Health tab,
/// a heading in its place.
class HealthScreenFrame extends StatelessWidget {
  const HealthScreenFrame({
    super.key,
    required this.title,
    required this.embedded,
    required this.child,
    this.actions = const [],
  });

  final String title;

  /// Whether the screen is shown beside the Health tab.
  final bool embedded;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!embedded) {
      return AdaptiveScaffold(title: title, actions: actions, body: child);
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            UIConstants.paddingStandard,
            UIConstants.paddingCompact,
            UIConstants.paddingCompact,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              ...actions,
            ],
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}
