import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/map_constants.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/activity_upload_state.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/services/split_tracker.dart';
import 'package:endurain/features/activity/widgets/activity_completion_summary.dart';
import 'package:endurain/features/activity/widgets/activity_idle_start_controls.dart';
import 'package:endurain/features/activity/widgets/activity_stats_display.dart';
import 'package:endurain/features/activity/widgets/activity_upload_status_panel.dart';
import 'package:endurain/features/activity/widgets/recording_stats_view.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

class ActivityRecordingControls extends StatelessWidget {
  const ActivityRecordingControls({
    super.key,
    required this.state,
    required this.selectedActivityType,
    required this.readFavoriteActivityTypes,
    required this.onActivityTypeChanged,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onStop,
    this.onLap,
    this.completedRecord,
    this.uploadStatus = ActivityUploadStatus.idle,
    this.uploadError,
    this.onRetryUpload,
    this.onDone,
    this.onDelete,
    this.onViewHistory,
    this.onOpenLocationSettings,
    this.trailingReservedWidth = 0,
    this.docked = false,
    this.splits,
    this.showsStats = false,
    this.onToggleView,
  });

  final ActivityRecordingState state;

  /// The saved record of a completed recording; until it is stored, the live
  /// stats stay up.
  final LocalActivityRecord? completedRecord;
  final ActivityType selectedActivityType;

  /// The favorite activity types the idle picker lists first.
  final List<ActivityType> Function() readFavoriteActivityTypes;
  final ValueChanged<ActivityType>? onActivityTypeChanged;
  final ValueChanged<ActivityType>? onStart;
  final VoidCallback? onPause;
  final VoidCallback? onResume;
  final VoidCallback? onStop;

  /// Closes the running lap. The button shows for an active recording and is
  /// enabled only while it records.
  final VoidCallback? onLap;
  final ActivityUploadStatus uploadStatus;
  final AppException? uploadError;
  final VoidCallback? onRetryUpload;
  final VoidCallback? onDone;
  final VoidCallback? onDelete;
  final VoidCallback? onViewHistory;
  final VoidCallback? onOpenLocationSettings;
  final double trailingReservedWidth;

  /// Whether the controls fill a panel docked beside the map (a wide window)
  /// instead of floating over its bottom edge.
  final bool docked;

  /// The splits of the active recording, shown with the large stats.
  final SplitProgress? splits;

  /// Whether the large stats cover the whole map area instead of the map,
  /// while the recording is idle or active. A docked panel shows them for an
  /// active recording whatever this says.
  final bool showsStats;

  /// Switches between the large stats and the map; the button is left out
  /// when this is `null`, in a docked panel and once the recording is over.
  final VoidCallback? onToggleView;

  bool get _largeStats =>
      docked ? state.isActive : showsStats && state.canShowStatsView;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controls = _buildControls(l10n);
    final errorMessage = _recordingErrorMessage(l10n);
    final completedRecord = this.completedRecord;
    final isApplePlatform = PlatformUtils.isApplePlatform;
    final overlayColor = isApplePlatform
        ? CupertinoDynamicColor.resolve(
            CupertinoTheme.of(context).barBackgroundColor,
            context,
          )
        : Theme.of(context).colorScheme.surface;

    final errorWidgets = <Widget>[
      if (errorMessage != null) ...[
        // Announced when it appears: a recording can fail on its own. The key
        // makes the same error a new node, and so announced, when it returns.
        Semantics(
          key: ObjectKey(state.errorOccurrence),
          liveRegion: true,
          child: Text(
            errorMessage,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
        // Only the system settings can grant these.
        if (state.lastError ==
                ActivityRecordingError.locationPermissionDeniedForever ||
            state.lastError ==
                ActivityRecordingError.locationPrecisionRequired) ...[
          const SizedBox(height: 8),
          AdaptiveButton(
            label: l10n.activityOpenSettings,
            onPressed: onOpenLocationSettings,
            variant: AdaptiveButtonVariant.secondary,
            icon: const AdaptiveIcon(
              materialIcon: Icons.settings,
              cupertinoIcon: CupertinoIcons.settings,
              size: 20,
            ),
          ),
        ],
        const SizedBox(height: 8),
      ],
    ];
    final autoPausedIndicator =
        state.status == ActivityRecordingStatus.paused && state.isAutoPaused
        ? Padding(
            padding: const EdgeInsets.only(top: 4),
            // Announced when it appears: the recorder paused on its own, so
            // nothing the user did would otherwise tell a screen reader.
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.activityAutoPausedIndicator,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.primary),
                textAlign: TextAlign.center,
              ),
            ),
          )
        : null;
    final toggle = onToggleView;
    final showsToggle = state.canShowStatsView && !docked && toggle != null;
    // In the top corner of both views, clear of the controls at the bottom.
    final toggleButton = showsToggle
        ? Align(
            alignment: AlignmentDirectional.topEnd,
            child: _viewToggleButton(l10n, toggle, showsStats: _largeStats),
          )
        : null;
    final controlWrap = Wrap(
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [...controls],
    );

    if (_largeStats) {
      return _buildLargeStats(
        context,
        overlayColor: overlayColor,
        topWidgets: [?toggleButton, ...errorWidgets],
        autoPausedIndicator: autoPausedIndicator,
        controlWrap: controlWrap,
      );
    }

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...errorWidgets,
        if (state.status == ActivityRecordingStatus.completed &&
            completedRecord != null)
          ActivityCompletionSummary(
            record: completedRecord,
            laps: state.recordingLaps,
          )
        else
          ActivityStatsDisplay(state: state),
        ?autoPausedIndicator,
        if (state.isActive ||
            state.status == ActivityRecordingStatus.stopping ||
            state.status == ActivityRecordingStatus.completed)
          const SizedBox(height: 8),
        if (state.status == ActivityRecordingStatus.completed) ...[
          ActivityUploadStatusPanel(
            status: uploadStatus,
            error: uploadError,
            onRetry: onRetryUpload,
            // Both let go of the recorded points, which the save still reads.
            onDone: completedRecord == null ? null : onDone,
            onDelete: completedRecord == null ? null : onDelete,
            onViewHistory: onViewHistory,
          ),
          const SizedBox(height: 8),
        ],
        controlWrap,
      ],
    );

    if (docked) {
      // A full-height panel beside the map on a wide window. It sits at the
      // leading edge, so only that side and the top and bottom insets apply.
      final isLtr = Directionality.of(context) == TextDirection.ltr;
      return ColoredBox(
        key: const ValueKey('activityRecordingControlsPanel'),
        color: overlayColor,
        child: SafeArea(
          left: isLtr,
          right: !isLtr,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(
              LocationMarkerConstants.buttonOuterPadding,
            ),
            child: content,
          ),
        ),
      );
    }

    final overlay = LayoutBuilder(
      builder: (context, constraints) {
        final reserveTrailingSpace =
            trailingReservedWidth > 0 && constraints.maxWidth < 480;
        final availableWidth = reserveTrailingSpace
            ? math.max(0.0, constraints.maxWidth - trailingReservedWidth)
            : constraints.maxWidth;
        final maxWidth = math.min(360.0, availableWidth);
        final maxHeight = math.min(
          360.0,
          math.max(120.0, constraints.maxHeight),
        );

        return Align(
          alignment: reserveTrailingSpace
              ? Alignment.bottomLeft
              : Alignment.bottomCenter,
          child: ConstrainedBox(
            key: const ValueKey('activityRecordingControlsSurface'),
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: maxHeight,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: overlayColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 12,
                    color: Color(0x33000000),
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: content,
                ),
              ),
            ),
          ),
        );
      },
    );

    // The floating location button is positioned as SafeArea inset +
    // buttonOuterPadding on every platform (see AdaptiveScaffold). Mirror that
    // exact model here so the overlay's bottom edge lines up with the floating
    // control on devices with a home indicator or gesture inset. SafeArea
    // consumes the inset and the matching padding is added on top, instead of
    // SafeArea.minimum which would apply max(inset, padding) and drift apart
    // once the inset exceeds the padding.
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(
          LocationMarkerConstants.buttonOuterPadding,
        ),
        child: Stack(children: [overlay, ?toggleButton]),
      ),
    );
  }

  /// The large stats filling the panel, with the controls at its bottom: a
  /// docked panel beside the map, or the whole map area when the stats view is
  /// chosen.
  Widget _buildLargeStats(
    BuildContext context, {
    required Color overlayColor,
    required List<Widget> topWidgets,
    required Widget? autoPausedIndicator,
    required Widget controlWrap,
  }) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    return ColoredBox(
      key: ValueKey(
        docked
            ? 'activityRecordingControlsPanel'
            : 'activityRecordingStatsView',
      ),
      color: overlayColor,
      child: SafeArea(
        // A docked panel sits at the leading edge, so only that side applies.
        left: !docked || isLtr,
        right: !docked || !isLtr,
        child: Padding(
          padding: const EdgeInsets.all(
            LocationMarkerConstants.buttonOuterPadding,
          ),
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...topWidgets,
                    Expanded(
                      child: Center(
                        child: RecordingStatsView(state: state, splits: splits),
                      ),
                    ),
                    ?autoPausedIndicator,
                    const SizedBox(height: 8),
                    controlWrap,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The corner button that switches to the other view, styled like the
  /// location button: to the map from the stats view, to the stats from the
  /// map.
  Widget _viewToggleButton(
    AppLocalizations l10n,
    VoidCallback onPressed, {
    required bool showsStats,
  }) {
    final label = showsStats ? l10n.recordingViewMap : l10n.recordingViewStats;
    return Semantics(
      label: label,
      button: true,
      excludeSemantics: true,
      child: AdaptiveFloatingActionButton(
        onPressed: onPressed,
        tooltip: label,
        materialIcon: showsStats ? Icons.map : Icons.insights,
        cupertinoIcon: showsStats
            ? CupertinoIcons.map
            : CupertinoIcons.chart_bar,
      ),
    );
  }

  List<Widget> _buildControls(AppLocalizations l10n) {
    switch (state.status) {
      case ActivityRecordingStatus.recording:
        return [
          _lapButton(l10n, onLap),
          _controlButton(
            label: l10n.activityPause,
            materialIcon: Icons.pause,
            cupertinoIcon: CupertinoIcons.pause_fill,
            onPressed: onPause,
            variant: AdaptiveButtonVariant.secondary,
          ),
          _controlButton(
            label: l10n.activityStop,
            materialIcon: Icons.stop,
            cupertinoIcon: CupertinoIcons.stop_fill,
            onPressed: onStop,
            destructive: true,
          ),
        ];
      case ActivityRecordingStatus.paused:
      case ActivityRecordingStatus.failed when state.canRecover:
        return [
          _lapButton(l10n, null),
          _controlButton(
            label: l10n.activityResume,
            materialIcon: Icons.play_arrow,
            cupertinoIcon: CupertinoIcons.play_arrow,
            onPressed: onResume,
          ),
          _controlButton(
            label: l10n.activityStop,
            materialIcon: Icons.stop,
            cupertinoIcon: CupertinoIcons.stop_fill,
            onPressed: onStop,
            destructive: true,
          ),
        ];
      case ActivityRecordingStatus.stopping:
        return [
          _controlButton(
            label: l10n.activityStopping,
            materialIcon: Icons.stop,
            cupertinoIcon: CupertinoIcons.stop_fill,
            onPressed: null,
            destructive: true,
          ),
        ];
      case ActivityRecordingStatus.idle:
      case ActivityRecordingStatus.failed:
        return [
          ActivityIdleStartControls(
            selectedActivityType: selectedActivityType,
            readFavoriteActivityTypes: readFavoriteActivityTypes,
            onActivityTypeChanged: onActivityTypeChanged,
            onStart: onStart == null
                ? null
                : () => onStart!(selectedActivityType),
          ),
        ];
      case ActivityRecordingStatus.completed:
        return [];
    }
  }

  String? _recordingErrorMessage(AppLocalizations l10n) {
    if (state.status != ActivityRecordingStatus.failed &&
        state.lastError == null) {
      return null;
    }
    return state.lastError?.localizedMessage(l10n) ??
        l10n.activityRecordingFailed;
  }

  Widget _lapButton(AppLocalizations l10n, VoidCallback? onPressed) {
    return _controlButton(
      label: l10n.activityLap,
      materialIcon: Icons.flag,
      cupertinoIcon: CupertinoIcons.flag_fill,
      onPressed: onPressed,
      variant: AdaptiveButtonVariant.secondary,
    );
  }

  Widget _controlButton({
    required String label,
    required IconData materialIcon,
    required IconData cupertinoIcon,
    required VoidCallback? onPressed,
    AdaptiveButtonVariant variant = AdaptiveButtonVariant.primary,
    bool destructive = false,
  }) {
    // The button's own text is its label; the tooltip only helps a mouse or
    // long-press user, so it stays out of the semantics tree instead of
    // making a screen reader say the label twice.
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: AdaptiveButton(
        label: label,
        onPressed: onPressed,
        variant: variant,
        destructive: destructive,
        icon: AdaptiveIcon(
          materialIcon: materialIcon,
          cupertinoIcon: cupertinoIcon,
          size: 20,
        ),
      ),
    );
  }
}
