import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/health/models/health_workout_summary.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// One health-platform workout in the "Available" list, with its selection
/// checkbox (hidden when Health Connect withholds the workout's route).
///
/// A workout without a route is importable and says so in its subtitle, so the
/// user knows it uploads without a map.
class HealthWorkoutRow extends StatelessWidget {
  const HealthWorkoutRow({
    super.key,
    required this.workout,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.noRouteLabel,
    required this.routeWithheldLabel,
    this.onChanged,
  });

  final HealthWorkoutSummary workout;
  final String title;
  final String? subtitle;
  final bool isSelected;

  /// Added to the subtitle of an importable workout without a route.
  final String noRouteLabel;

  /// The subtitle of a workout whose route is withheld.
  final String routeWithheldLabel;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return AdaptiveCheckboxListTile(
      value: workout.isImportable ? isSelected : false,
      onChanged: onChanged,
      showControl: workout.isImportable,
      secondary: _workoutIcon(workout.type),
      title: workout.isImportable
          ? Text(title)
          : Wrap(
              spacing: UIConstants.paddingCompact,
              runSpacing: UIConstants.paddingSmall,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(title),
                _NonImportableBadge(
                  label: AppLocalizations.of(context)!
                      .healthSyncBadgeNonImportable,
                ),
              ],
            ),
      subtitle: workout.isImportable
          ? _importableSubtitle()
          : Text(
              routeWithheldLabel,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
    );
  }

  Widget? _importableSubtitle() {
    final parts = [?subtitle, if (!workout.hasRoute) noRouteLabel];
    return parts.isEmpty ? null : Text(parts.join(' · '));
  }

  Widget _workoutIcon(ActivityType type) {
    final icon = switch (type) {
      ActivityType.run ||
      ActivityType.trailRun ||
      ActivityType.trackRun => Icons.directions_run,
      ActivityType.ride ||
      ActivityType.gravelRide ||
      ActivityType.mtbRide ||
      ActivityType.commutingRide ||
      ActivityType.ebikeRide ||
      ActivityType.ebikeMountainRide => Icons.directions_bike,
      ActivityType.walk => Icons.directions_walk,
      ActivityType.hike => Icons.hiking,
      ActivityType.snowShoeing => Icons.snowshoeing,
      ActivityType.sailing => Icons.sailing,
      ActivityType.rowing => Icons.rowing,
      ActivityType.kayaking || ActivityType.standUpPaddling => Icons.kayaking,
      ActivityType.surf || ActivityType.windsurf => Icons.surfing,
      ActivityType.openWaterSwimming => Icons.pool,
      ActivityType.alpineSki || ActivityType.nordicSki => Icons.downhill_skiing,
      ActivityType.snowboard => Icons.snowboarding,
      ActivityType.iceSkate => Icons.ice_skating,
      ActivityType.inlineSkating => Icons.roller_skating,
      ActivityType.other => Icons.fitness_center,
    };
    return Icon(icon);
  }
}

class _NonImportableBadge extends StatelessWidget {
  const _NonImportableBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground, letterSpacing: 0),
      ),
    );
  }
}
