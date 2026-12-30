import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/utils/error_localizations.dart';
import 'package:endurain/features/health/models/health_metric_import_status.dart';
import 'package:endurain/features/health/widgets/health_data_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// The way to the import of daily health data from the Health tab, with how
/// the import stands.
class HealthDataImportTile extends StatelessWidget {
  const HealthDataImportTile({
    super.key,
    required this.status,
    required this.storeName,
    required this.onOpen,
  });

  final HealthMetricImportStatus status;

  /// Apple Health or Health Connect.
  final String storeName;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasFailed = status.error != null && !status.isRunning;
    return AdaptiveListSection(
      children: [
        AdaptiveListTile(
          title: storeName,
          subtitle: _subtitle(context, l10n),
          leading: hasFailed
              ? AdaptiveIcon(
                  materialIcon: Icons.error_outline,
                  cupertinoIcon: CupertinoIcons.exclamationmark_circle,
                  color: Theme.of(context).colorScheme.error,
                )
              : const AdaptiveIcon(
                  materialIcon: Icons.sync,
                  cupertinoIcon: CupertinoIcons.arrow_2_circlepath,
                ),
          onTap: onOpen,
        ),
      ],
    );
  }

  String _subtitle(BuildContext context, AppLocalizations l10n) {
    // A single value sent again is over at once.
    if (status.progress case final progress? when progress.total > 1) {
      return l10n.healthDataImporting(progress.done, progress.total);
    }
    if (status.error case final error?) {
      return localizedErrorMessage(error, l10n);
    }
    if (status.lastImportAt case final at?) {
      return l10n.healthDataLastImport(formatHealthTime(context, at));
    }
    return l10n.healthDataSettingsSubtitle;
  }
}
