import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/features/activity/controllers/favorite_activity_types_controller.dart';
import 'package:endurain/features/activity/widgets/activity_type_label.dart';
import 'package:endurain/features/activity/widgets/activity_type_picker.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user choose the activity types the activity picker lists first,
/// on the phone and on the watches.
///
/// The app-lifetime [FavoriteActivityTypesController] is written to
/// immediately, so the picker and the watches follow a change without
/// reopening this screen.
class FavoriteActivityTypesSettingsScreen extends StatelessWidget {
  const FavoriteActivityTypesSettingsScreen({
    super.key,
    required this.controller,
  });

  final FavoriteActivityTypesController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AdaptiveScaffold(
      title: l10n.favoriteActivitiesSettingsTitle,
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final types = controller.favorites.types;
          return ListView(
            padding: readableContentPadding(context),
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  bottom: UIConstants.paddingStandard,
                  left: UIConstants.paddingStandard,
                  right: UIConstants.paddingStandard,
                ),
                child: Text(
                  l10n.favoriteActivitiesSettingsDescription,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              AdaptiveListSection(
                children: [
                  for (final (index, type) in types.indexed)
                    AdaptiveListTile(
                      title: l10n.favoriteActivitiesSlot(index + 1),
                      subtitle: type.localizedLabel(l10n),
                      onTap: () async {
                        final selected = await showAllActivityTypesPicker(
                          context,
                          selected: type,
                        );
                        if (selected != null && context.mounted) {
                          await DialogUtils.showErrorOnFailure(
                            context,
                            controller.setTypeAt(index, selected),
                          );
                        }
                      },
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
