import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/utils/error_localizations.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/widgets/health_data_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// Tells how the last import went, and when it was. Builds nothing before the
/// first one.
class HealthDataStatusTile extends StatelessWidget {
  const HealthDataStatusTile({super.key, required this.controller});

  final DailyHealthDataController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = controller.status;
    final error = status.error;
    final lastImportAt = status.lastImportAt;
    if (error == null && lastImportAt == null) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final preview = controller.preview;
    final isUpToDate =
        preview != null &&
        preview.isComplete &&
        preview.records.isEmpty &&
        !controller.hasRefused;
    return AdaptiveListSection(
      children: [
        if (error != null)
          AdaptiveListTile(
            title: l10n.healthDataNotFinished,
            subtitle: localizedErrorMessage(error, l10n),
            leading: AdaptiveIcon(
              materialIcon: Icons.error_outline,
              cupertinoIcon: CupertinoIcons.exclamationmark_circle,
              color: colors.error,
            ),
          )
        else if (isUpToDate)
          AdaptiveListTile(
            title: l10n.healthDataUpToDate,
            subtitle: l10n.healthDataLastImport(
              formatHealthTime(context, lastImportAt!),
            ),
            leading: AdaptiveIcon(
              materialIcon: Icons.check_circle,
              cupertinoIcon: CupertinoIcons.checkmark_circle_fill,
              color: colors.primary,
            ),
          )
        else
          AdaptiveListTile(
            title: l10n.healthDataLastImport(
              formatHealthTime(context, lastImportAt!),
            ),
            leading: const AdaptiveIcon(
              materialIcon: Icons.history,
              cupertinoIcon: CupertinoIcons.time,
            ),
          ),
      ],
    );
  }
}
