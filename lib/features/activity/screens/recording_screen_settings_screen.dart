import 'dart:async';

import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/features/activity/controllers/recording_screen_settings_controller.dart';
import 'package:endurain/features/activity/models/recording_screen_view.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user choose what a recording shows when it starts: the large live
/// stats or the map. Either can be switched to while recording.
class RecordingScreenSettingsScreen extends StatefulWidget {
  const RecordingScreenSettingsScreen({
    super.key,
    this.controller,
    this.createController,
  }) : assert(
         controller != null || createController != null,
         'Pass a controller or a factory for one.',
       );

  /// Injected controller (tests); otherwise one is built with
  /// [createController] and owned by the screen.
  final RecordingScreenSettingsController? controller;
  final RecordingScreenSettingsController Function()? createController;

  @override
  State<RecordingScreenSettingsScreen> createState() =>
      _RecordingScreenSettingsScreenState();
}

class _RecordingScreenSettingsScreenState
    extends State<RecordingScreenSettingsScreen>
    with OwnedControllers {
  late final RecordingScreenSettingsController _controller;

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

  Future<void> _select(RecordingScreenView view) =>
      DialogUtils.showErrorOnFailure(context, _controller.select(view));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AdaptiveScaffold(
      title: l10n.recordingScreenSettingsTitle,
      body: ListView(
        padding: readableContentPadding(context),
        children: [
          AdaptiveListSection(
            children: [
              AdaptiveSelectableListTile(
                title: l10n.recordingViewStats,
                selected: _controller.view == RecordingScreenView.stats,
                onTap: () => _select(RecordingScreenView.stats),
              ),
              AdaptiveSelectableListTile(
                title: l10n.recordingViewMap,
                selected: _controller.view == RecordingScreenView.map,
                onTap: () => _select(RecordingScreenView.map),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: UIConstants.paddingCompact,
              left: UIConstants.paddingStandard,
              right: UIConstants.paddingStandard,
            ),
            child: Text(
              l10n.recordingScreenSettingsDescription,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
