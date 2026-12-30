import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:material_ui/material_ui.dart';

/// Fills a screen that has nothing else to show with why, and what to do about
/// it.
class HealthMessageBody extends StatelessWidget {
  const HealthMessageBody({
    super.key,
    this.icon,
    this.title,
    this.messages = const [],
    this.action,
  });

  final AdaptiveIcon? icon;
  final String? title;

  /// Each is a paragraph of its own.
  final List<String> messages;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: readableContentPadding(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?icon,
            if (icon != null)
              const SizedBox(height: UIConstants.paddingStandard),
            if (title case final title?) ...[
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: UIConstants.paddingStandard),
            ],
            for (final message in messages) ...[
              Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: UIConstants.paddingStandard),
            ],
            ?action,
          ],
        ),
      ),
    );
  }
}
