import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/features/activity/controllers/audio_announcement_settings_controller.dart';
import 'package:endurain/features/activity/controllers/split_settings_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:endurain/features/activity/widgets/activity_stats_formatter_scope.dart';
import 'package:endurain/features/activity/widgets/activity_type_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user turn spoken progress announcements on/off, choose whether
/// other audio should duck while an announcement plays, and pick the activity
/// types that announce distance, time, pace, or speed at each split.
///
/// Mirrors `UnitsSettingsScreen`: the app-lifetime
/// [AudioAnnouncementSettingsController] is written to immediately (so a
/// change is reflected the next time a recording starts, even without
/// reopening this screen), and the controller drives the whole subtree via
/// [ListenableBuilder].
class AudioAnnouncementSettingsScreen extends StatelessWidget {
  const AudioAnnouncementSettingsScreen({
    super.key,
    required this.controller,
    required this.splitSettings,
  });

  final AudioAnnouncementSettingsController controller;

  /// The split length an announcement is spoken at, used by the sample.
  final SplitSettingsController splitSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settingsController = controller;
    Future<void> save(Future<void> change) =>
        DialogUtils.showErrorOnFailure(context, change);

    return AdaptiveScaffold(
      title: l10n.audioAnnouncementsTitle,
      body: ListenableBuilder(
        listenable: settingsController,
        builder: (context, _) {
          final settings = settingsController.settings;
          // Registers a dependency on the unit preference, so a units change
          // rebuilds the interval presets.
          final measurementSystem = context.measurementSystem;
          return ListView(
            padding: readableContentPadding(context),
            children: [
              AdaptiveListSection(
                children: [
                  AdaptiveSwitchListTile(
                    title: l10n.audioAnnouncementsMasterSwitch,
                    subtitle: l10n.audioAnnouncementsMasterSwitchSubtitle,
                    value: settings.masterEnabled,
                    onChanged: (enabled) =>
                        save(settingsController.setMasterEnabled(enabled)),
                  ),
                  AdaptiveSwitchListTile(
                    title: l10n.audioAnnouncementsDuckSwitch,
                    subtitle: l10n.audioAnnouncementsDuckSwitchSubtitle,
                    value: settings.duckOtherAudio,
                    onChanged: (duck) =>
                        save(settingsController.setDuckOtherAudio(duck)),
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
                  '${l10n.audioAnnouncementsSplitNote} '
                  '${l10n.audioAnnouncementsAppliesNextRecording}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: UIConstants.paddingLarge),
              Padding(
                padding: const EdgeInsets.only(
                  bottom: UIConstants.paddingCompact,
                ),
                child: Text(
                  l10n.audioAnnouncementsActivitiesHeader,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              for (final type in ActivityType.values) ...[
                _ActivityCard(
                  activityType: type,
                  enabled: settings.enabledFor(type),
                  masterEnabled: settings.masterEnabled,
                  onChanged: (enabled) =>
                      save(settingsController.setEnabledFor(type, enabled)),
                  onPreview: () => _preview(
                    context,
                    controller: settingsController,
                    activityType: type,
                    settings: settings,
                    measurementSystem: measurementSystem,
                  ),
                ),
                const SizedBox(height: UIConstants.paddingMedium),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _preview(
    BuildContext context, {
    required AudioAnnouncementSettingsController controller,
    required ActivityType activityType,
    required AudioAnnouncementSettings settings,
    required MeasurementSystem measurementSystem,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final spoke = await controller.speakPreview(
      AudioAnnouncementConfig.build(
        l10n: l10n,
        settings: settings,
        interval: splitSettings.settings.intervalFor(
          activityType,
          measurementSystem: measurementSystem,
        ),
        activityType: activityType,
        measurementSystem: measurementSystem,
        languageTag: Localizations.localeOf(context).toLanguageTag(),
      ),
    );
    if (spoke || !context.mounted) {
      return;
    }
    await DialogUtils.showMessage(
      context,
      l10n.audioAnnouncementsPreviewUnavailable,
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activityType,
    required this.enabled,
    required this.masterEnabled,
    required this.onChanged,
    required this.onPreview,
  });

  final ActivityType activityType;
  final bool enabled;
  final bool masterEnabled;
  final ValueChanged<bool> onChanged;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Opacity(
      opacity: masterEnabled ? 1 : 0.5,
      child: AdaptiveListSection(
        children: [
          AdaptiveSwitchListTile(
            title: activityType.localizedLabel(l10n),
            value: enabled,
            onChanged: masterEnabled ? onChanged : null,
          ),
          if (enabled)
            Align(
              child: TextButton.icon(
                onPressed: masterEnabled ? onPreview : null,
                icon: const Icon(Icons.volume_up),
                label: Text(l10n.audioAnnouncementsPreview),
              ),
            ),
        ],
      ),
    );
  }
}
