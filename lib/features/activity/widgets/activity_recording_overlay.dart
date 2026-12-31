import 'dart:async';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/features/activity/controllers/activity_recording_controller.dart';
import 'package:endurain/features/activity/controllers/finished_recording_controller.dart';
import 'package:endurain/features/activity/controllers/recording_start_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/services/recording_live_activity_publisher.dart';
import 'package:endurain/features/activity/services/split_tracker.dart';
import 'package:endurain/features/activity/widgets/activity_recording_controls.dart';
import 'package:endurain/features/activity/widgets/activity_stats_formatter_scope.dart';
import 'package:endurain/features/activity/widgets/activity_stop_confirmation_dialog.dart';
import 'package:endurain/features/activity/widgets/activity_type_label.dart';
import 'package:endurain/features/activity/widgets/start_countdown_dialog.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/measurement_system_scope.dart';
import 'package:flutter/widgets.dart';

/// The recording UI that sits on top of the map: the start/pause/stop controls
/// plus what they show (the start countdown, the stop and delete
/// confirmations and the history).
///
/// It is the single entry point the map feature depends on, so the map does not
/// need to know any of these activity pieces. It listens to [controller]
/// itself, which keeps the 1 Hz stats rebuild inside this subtree instead of
/// the whole map.
class ActivityRecordingOverlay extends StatefulWidget {
  const ActivityRecordingOverlay({
    super.key,
    required this.controller,
    required this.createStartController,
    required this.readAudioAnnouncementSettings,
    required this.readSplitSettings,
    required this.readFavoriteActivityTypes,
    required this.historyBuilder,
    this.trailingReservedWidth = 0,
    this.docked = false,
    this.countdownClock,
  });

  final ActivityRecordingController controller;

  /// Width kept free at the trailing edge for the map's floating button.
  final double trailingReservedWidth;

  /// Whether the controls fill a panel docked beside the map instead of
  /// floating over it; see [ActivityRecordingControls.docked].
  final bool docked;

  /// Builds the controller that starts recordings; the overlay owns it.
  final RecordingStartController Function() createStartController;

  /// The current spoken-announcement preferences, read when a recording
  /// starts so a change made in Settings applies to the next one.
  final AudioAnnouncementSettings Function() readAudioAnnouncementSettings;

  /// The current split preferences, read when a recording starts and as it
  /// goes, so a change made in Settings applies to the next split.
  final SplitSettings Function() readSplitSettings;

  /// The favorite activity types, read when the activity picker opens so a
  /// change made in Settings shows the next time.
  final List<ActivityType> Function() readFavoriteActivityTypes;

  /// The activity history page opened from the finished-recording summary.
  final WidgetBuilder historyBuilder;

  /// Clock for the start countdown (tests pass the fake test clock).
  final DateTime Function()? countdownClock;

  @override
  State<ActivityRecordingOverlay> createState() =>
      _ActivityRecordingOverlayState();
}

class _ActivityRecordingOverlayState extends State<ActivityRecordingOverlay> {
  bool _isStopConfirmationOpen = false;

  late final RecordingStartController _startController;

  /// Follows the recording's splits. Lives as long as this overlay, which the
  /// map keeps for the whole session, so no split is missed while the stats
  /// are not on screen.
  final RecordingSplitsTracker _splitsTracker = RecordingSplitsTracker();
  SplitProgress? _splits;

  ActivityRecordingController get _activityController => widget.controller;
  FinishedRecordingController get _finished => _activityController.finished;

  @override
  void initState() {
    super.initState();
    _startController = widget.createStartController();
    _activityController.addListener(_updateSplits);
  }

  @override
  void dispose() {
    _activityController.removeListener(_updateSplits);
    _startController.dispose();
    super.dispose();
  }

  void _updateSplits() {
    if (!mounted) {
      return;
    }
    final state = _activityController.state;
    _splits = _splitsTracker.update(
      state,
      widget.readSplitSettings().intervalFor(
        state.activityType ?? _activityController.selectedActivityType,
        measurementSystem: context.currentMeasurementSystem,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Resolved here rather than at start, so a recording recovered after a
    // restart and a change of language or units reach the Live Activity too.
    final l10n = AppLocalizations.of(context)!;
    _activityController.configureLiveActivity(
      RecordingLiveActivityLabels(
        formatter: context.statsFormatter,
        numberLocale: context.numberFormatLocale,
        activityTypes: {
          for (final type in ActivityType.values)
            type: type.localizedLabel(l10n),
        },
        distance: l10n.activityStatDistance,
        pace: l10n.activityStatPace,
        speed: l10n.activityStatSpeed,
        paused: l10n.activityPausedIndicator,
        autoPaused: l10n.activityAutoPausedIndicator,
        stale: l10n.activityLiveActivityStale,
      ),
    );
  }

  Future<void> _confirmStopActivity() async {
    final state = _activityController.state;
    if (_isStopConfirmationOpen || (!state.isActive && !state.canRecover)) {
      return;
    }

    _isStopConfirmationOpen = true;
    final action = await showActivityStopConfirmationDialog(context);
    _isStopConfirmationOpen = false;

    if (!mounted) {
      return;
    }

    switch (action) {
      case ActivityStopAction.cancel:
        return;
      case ActivityStopAction.stop:
        await _activityController.stop();
      case ActivityStopAction.discard:
        await _activityController.discard();
    }
  }

  Future<bool?> _askHealthHeartRate() {
    final l10n = AppLocalizations.of(context)!;
    return DialogUtils.showChoiceDialog(
      context,
      title: l10n.activityHealthHeartRateQuestionTitle,
      message: l10n.activityHealthHeartRateQuestionMessage,
      confirmText: l10n.activityHealthHeartRateQuestionAccept,
      cancelText: l10n.activityHealthHeartRateQuestionDecline,
    );
  }

  Future<void> _startActivity(ActivityType type) async {
    final l10n = AppLocalizations.of(context)!;
    final measurementSystem = context.currentMeasurementSystem;
    try {
      await _startController.start(
        type,
        announcements: AudioAnnouncementConfig.build(
          l10n: l10n,
          settings: widget.readAudioAnnouncementSettings(),
          interval: widget.readSplitSettings().intervalFor(
            type,
            measurementSystem: measurementSystem,
          ),
          activityType: type,
          measurementSystem: measurementSystem,
          languageTag: context.numberFormatLocale,
        ),
        startedMessage: l10n.audioAnnouncementsRecordingStarted,
        showCountdown: ({required seconds, onCue}) => showStartCountdownDialog(
          context,
          seconds: seconds,
          activityType: type,
          now: widget.countdownClock,
          onCue: onCue,
        ),
        askHealthHeartRate: _askHealthHeartRate,
      );
    } on AppException catch (error) {
      if (mounted) {
        await DialogUtils.showErrorDialog(context, error);
      }
    }
  }

  Future<void> _deleteCompletedActivity() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await DialogUtils.showConfirmDialog(
      context,
      title: l10n.activityDeleteLocalConfirmTitle,
      message: l10n.activityDeleteLocalConfirmMessage,
      confirmText: l10n.activityDeleteLocal,
      isDestructive: true,
    );
    if (!mounted || !confirmed) {
      return;
    }
    await _activityController.discard();
  }

  void _openActivityHistory() {
    unawaited(adaptivePush<void>(context, widget.historyBuilder));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_activityController, _finished]),
      builder: (context, _) => ActivityRecordingControls(
        state: _activityController.state,
        completedRecord: _finished.record,
        selectedActivityType: _activityController.selectedActivityType,
        readFavoriteActivityTypes: widget.readFavoriteActivityTypes,
        trailingReservedWidth: widget.trailingReservedWidth,
        docked: widget.docked,
        splits: _splits,
        showsStats: _activityController.showsStats,
        onToggleView: _activityController.toggleScreenView,
        onActivityTypeChanged: _activityController.selectActivityType,
        onStart: _startActivity,
        onPause: _activityController.pause,
        onResume: _activityController.resume,
        onStop: _confirmStopActivity,
        onLap: _activityController.markLap,
        uploadStatus: _finished.uploadStatus,
        uploadError: _finished.uploadError,
        onRetryUpload: _finished.upload,
        onDone: _activityController.clearCompleted,
        onDelete: _deleteCompletedActivity,
        onViewHistory: _openActivityHistory,
        onOpenLocationSettings: _activityController.openLocationSettings,
      ),
    );
  }
}
