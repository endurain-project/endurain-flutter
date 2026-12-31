import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/app/navigation/app_routes.dart';
import 'package:endurain/core/diagnostics/diagnostics_scope.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.mapTab,
    required this.healthTab,
    required this.settingsTab,
  });

  /// Builds the record tab's screen: the map with the recording UI.
  final WidgetBuilder mapTab;

  /// Builds the health tab's screen: the user's health records.
  final WidgetBuilder healthTab;

  /// Builds the settings tab's screen.
  final WidgetBuilder settingsTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AdaptiveBottomNavigation(
      onTabChanged: (tab) => DiagnosticsScope.of(context).recordBreadcrumbSync(
        DiagnosticsEvents.navigationTabChanged,
        details: {'tab': tab},
      ),
      tabs: [
        AdaptiveTab(
          routeName: AppRoutes.map,
          label: l10n.recordTab,
          materialIcon: Icons.radio_button_checked,
          cupertinoIcon: CupertinoIcons.largecircle_fill_circle,
          builder: mapTab,
        ),
        AdaptiveTab(
          routeName: AppRoutes.health,
          label: l10n.healthTab,
          materialIcon: Icons.monitor_heart,
          cupertinoIcon: CupertinoIcons.heart_fill,
          builder: healthTab,
        ),
        AdaptiveTab(
          routeName: AppRoutes.settings,
          label: l10n.settingsTab,
          materialIcon: Icons.settings,
          cupertinoIcon: CupertinoIcons.settings,
          builder: settingsTab,
        ),
      ],
    );
  }
}
