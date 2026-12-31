import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/widgets/health_data_kind_switches.dart';
import 'package:endurain/features/health/widgets/health_sync_inline_error.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:material_ui/material_ui.dart';

/// Changes what is imported, once the import was set up.
class HealthDataKindsScreen extends StatelessWidget {
  const HealthDataKindsScreen({super.key, required this.controller});

  /// The one of the screen that opened this one.
  final DailyHealthDataController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdaptiveScaffold(
      title: l10n.healthDataWhatToImport,
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => ListView(
          padding: readableContentPadding(context),
          children: [
            HealthDataKindSwitches(controller: controller),
            const SizedBox(height: UIConstants.paddingStandard),
            Text(
              l10n.healthDataSentTo(
                controller.serverName,
                controller.storeName,
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (controller.actionError case final error?)
              HealthSyncInlineError(error: error),
          ],
        ),
      ),
    );
  }
}
