import 'dart:async';

import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/features/activity/controllers/health_heart_rate_settings_controller.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:flutter/widgets.dart';

/// The switch for heart rate from Apple Health, on the Sensors screen. Shows
/// nothing where recordings cannot use it.
class HealthHeartRateSetting extends StatefulWidget {
  const HealthHeartRateSetting({super.key, required this.createController});

  final HealthHeartRateSettingsController Function() createController;

  @override
  State<HealthHeartRateSetting> createState() => _HealthHeartRateSettingState();
}

class _HealthHeartRateSettingState extends State<HealthHeartRateSetting>
    with OwnedControllers {
  late final HealthHeartRateSettingsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = registerController(null, widget.createController);
    unawaited(_controller.load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => _controller.isAvailable
          ? Padding(
              padding: const EdgeInsets.only(top: UIConstants.paddingStandard),
              child: AdaptiveListSection(
                children: [
                  AdaptiveSwitchListTile(
                    title: l10n.activityHealthHeartRateToggleLabel,
                    subtitle: l10n.activityHealthHeartRateToggleDescription,
                    value: _controller.enabled,
                    onChanged: (enabled) => DialogUtils.showErrorOnFailure(
                      context,
                      _controller.setEnabled(enabled),
                    ),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
