import 'dart:async';

import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/health/controllers/health_save_settings_controller.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user turn saving recordings to Apple Health or Health Connect on
/// or off, and shows when the app is not allowed to save.
class HealthSaveSettingsScreen extends StatefulWidget {
  const HealthSaveSettingsScreen({
    super.key,
    this.controller,
    this.createController,
  }) : assert(
         controller != null || createController != null,
         'Pass a controller or a factory for one.',
       );

  /// Injected controller (tests); otherwise one is built with
  /// [createController] and owned by the screen.
  final HealthSaveSettingsController? controller;
  final HealthSaveSettingsController Function()? createController;

  @override
  State<HealthSaveSettingsScreen> createState() =>
      _HealthSaveSettingsScreenState();
}

class _HealthSaveSettingsScreenState extends State<HealthSaveSettingsScreen>
    with OwnedControllers {
  late final HealthSaveSettingsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = registerController(
      widget.controller,
      () => widget.createController!(),
      onChanged: _onControllerChanged,
    );
    unawaited(_controller.load());
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isApple = PlatformUtils.isApplePlatform;
    final textTheme = Theme.of(context).textTheme;

    return AdaptiveScaffold(
      title: l10n.healthSaveSettingsTitle,
      body: ListView(
        padding: readableContentPadding(context),
        children: [
          AdaptiveListSection(
            children: [
              AdaptiveSwitchListTile(
                title: l10n.healthSaveToggleLabel,
                subtitle: isApple
                    ? l10n.healthSaveToggleDescriptionIos
                    : l10n.healthSaveToggleDescriptionAndroid,
                value: _controller.enabled,
                onChanged: _controller.isLoaded ? _controller.setEnabled : null,
              ),
            ],
          ),
          if (_controller.isLoaded &&
              _controller.enabled &&
              !_controller.hasAccess)
            Padding(
              padding: const EdgeInsets.all(UIConstants.paddingStandard),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.healthSaveAccessMissing,
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: UIConstants.paddingSmall),
                  Text(
                    isApple
                        ? l10n.healthSaveAccessHintIos
                        : l10n.healthSaveAccessHintAndroid,
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: UIConstants.paddingStandard),
                  AdaptiveButton(
                    label: l10n.healthSaveAllowAccess,
                    onPressed: _controller.isRequesting
                        ? null
                        : _controller.allowAccess,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
