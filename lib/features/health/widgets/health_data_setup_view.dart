import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/widgets/health_data_kind_switches.dart';
import 'package:endurain/features/health/widgets/health_data_range_tile.dart';
import 'package:endurain/features/health/widgets/health_sync_inline_error.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:material_ui/material_ui.dart';

/// The first look at the import of daily health data: what to import and how
/// far back, before the platform asks for access.
class HealthDataSetupView extends StatelessWidget {
  const HealthDataSetupView({super.key, required this.controller});

  final DailyHealthDataController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = controller.storeName;
    return ListView(
      padding: readableContentPadding(context),
      children: [
        Text(
          l10n.healthDataSetupIntro(store),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: UIConstants.paddingStandard),
        HealthDataKindSwitches(controller: controller),
        const SizedBox(height: UIConstants.paddingStandard),
        AdaptiveListSection(
          children: [HealthDataRangeTile(controller: controller)],
        ),
        const SizedBox(height: UIConstants.paddingStandard),
        Text(
          l10n.healthDataSentTo(controller.serverName, store),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (controller.actionError case final error?)
          HealthSyncInlineError(error: error),
        const SizedBox(height: UIConstants.paddingStandard),
        AdaptiveButton(
          label: l10n.healthDataContinue,
          onPressed: controller.canChange && controller.kinds.isNotEmpty
              ? controller.requestAccess
              : null,
          expand: true,
        ),
      ],
    );
  }
}
