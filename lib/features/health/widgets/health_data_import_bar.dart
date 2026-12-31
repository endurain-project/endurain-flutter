import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/models/health_metric_import_status.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:material_ui/material_ui.dart';

/// Starts the import, and while one runs tells how far it is and stops it.
/// Builds nothing when there is nothing to import.
class HealthDataImportBar extends StatelessWidget {
  const HealthDataImportBar({super.key, required this.controller});

  final DailyHealthDataController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final Widget content;
    if (controller.status.progress case final progress?) {
      content = _buildProgress(context, l10n, progress);
    } else {
      final preview = controller.preview;
      if (preview == null || preview.isComplete && preview.records.isEmpty) {
        return const SizedBox.shrink();
      }
      final days = {for (final record in preview.records) record.day}.length;
      content = AdaptiveButton(
        // Days not read yet are imported too, however many they are.
        label: preview.isComplete
            ? l10n.healthDataImportDays(days)
            : l10n.healthDataImport,
        onPressed: controller.isLoadingPreview || !controller.canChange
            ? null
            : controller.startImport,
        expand: true,
      );
    }
    return Padding(padding: readableContentPadding(context), child: content);
  }

  Widget _buildProgress(
    BuildContext context,
    AppLocalizations l10n,
    HealthMetricImportProgress progress,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // A single value sent again is over at once.
              if (progress.total > 1) ...[
                Text(
                  l10n.healthDataImporting(progress.done, progress.total),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: UIConstants.paddingCompact),
              ],
              const AdaptiveProgressBar(),
            ],
          ),
        ),
        const SizedBox(width: UIConstants.paddingStandard),
        AdaptiveButton(
          label: controller.isStopping
              ? l10n.healthDataStopping
              : l10n.healthDataStop,
          variant: AdaptiveButtonVariant.secondary,
          onPressed: controller.isStopping ? null : controller.stopImport,
        ),
      ],
    );
  }
}
