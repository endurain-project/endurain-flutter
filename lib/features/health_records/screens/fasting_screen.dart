import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/core/utils/health_day_labels.dart';
import 'package:endurain/features/health_records/controllers/fasting_controller.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/features/health_records/widgets/fasting_active_card.dart';
import 'package:endurain/features/health_records/widgets/fasting_label.dart';
import 'package:endurain/features/health_records/widgets/health_day_tile.dart';
import 'package:endurain/features/health_records/widgets/health_load_state.dart';
import 'package:endurain/features/health_records/widgets/health_metric_actions.dart';
import 'package:endurain/features/health_records/widgets/health_metric_view.dart';
import 'package:endurain/features/health_records/widgets/health_screen_frame.dart';
import 'package:endurain/features/health_records/widgets/health_sheets.dart';
import 'package:endurain/features/health_records/widgets/health_stats_card.dart';
import 'package:endurain/features/health_records/widgets/reload_when_shown.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/lazy_list_section.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

/// Fasting: the fast in progress, what the fasts add up to, and each of them.
class FastingScreen extends StatefulWidget {
  const FastingScreen({
    super.key,
    required this.repositories,
    this.embedded = false,
    this.now = DateTime.now,
  });

  final HealthRepositories repositories;

  /// Whether the screen is shown beside the Health tab.
  final bool embedded;
  final DateTime Function() now;

  @override
  State<FastingScreen> createState() => _FastingScreenState();
}

class _FastingScreenState extends State<FastingScreen>
    with OwnedControllers, ReloadWhenShown {
  late final FastingController _controller;
  late final HealthSheets _sheets = HealthSheets(
    widget.repositories,
    now: widget.now,
  );

  @override
  void initState() {
    super.initState();
    _controller = registerController(
      null,
      () =>
          FastingController(repositories: widget.repositories, now: widget.now),
    );
  }

  @override
  Listenable get changes => widget.repositories.changes;

  @override
  Future<void> reload() => _controller.load();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return HealthScreenFrame(
      title: l10n.healthMetricFasting,
      embedded: widget.embedded,
      actions: healthMetricActions(context, _sheets, HealthMetric.fasting),
      child: RefreshIndicator.adaptive(
        onRefresh: _controller.load,
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: paddedSlivers(
              readableContentPadding(context),
              _content(context, l10n),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, AppLocalizations l10n) {
    final stats = _controller.stats;
    if (stats == null) {
      return [
        SliverToBoxAdapter(
          child: HealthLoadState(
            error: _controller.isLoading ? null : _controller.error,
            onRetry: _controller.load,
          ),
        ),
      ];
    }
    final active = _controller.active;
    // The one in progress has the card above.
    final sessions = [
      for (final session in _controller.sessions)
        if (session.id != active?.id) session,
    ];
    final days = HealthDayLabels.of(context, CalendarDay.ofLocal(widget.now()));
    const gap = SliverToBoxAdapter(
      child: SizedBox(height: UIConstants.paddingMedium),
    );
    return [
      if (_controller.error != null)
        const SliverToBoxAdapter(child: HealthRefreshNotice()),
      SliverToBoxAdapter(
        child: active == null
            ? AdaptiveButton(
                label: l10n.healthStartFast,
                expand: true,
                onPressed: () => _sheets.log(context, HealthMetric.fasting),
              )
            : FastingActiveCard(
                fast: active,
                now: widget.now,
                usualTargetSeconds: _controller.targets?.fastingSeconds,
                onEdit: () => _sheets.editFast(context, active),
                onEnd: _controller.isEnding
                    ? null
                    : (status) => _end(l10n, status),
              ),
      ),
      gap,
      if (stats.totalFasts > 0)
        SliverToBoxAdapter(child: HealthStatsCard(stats: _stats(l10n, stats))),
      if (sessions.isNotEmpty) ...[
        const SliverToBoxAdapter(
          child: SizedBox(height: UIConstants.paddingLarge),
        ),
        LazyListSection(
          header: l10n.healthFasts,
          itemCount: sessions.length,
          itemBuilder: (context, index) =>
              _fastTile(l10n, days, sessions[index]),
        ),
      ] else if (active == null)
        SliverToBoxAdapter(
          child: AdaptiveEmptyStateText(message: l10n.healthFastsEmpty),
        ),
      if (_controller.hasMore)
        SliverToBoxAdapter(
          child: HealthLoadMoreButton(
            onPressed: _controller.isLoading || _controller.isLoadingMore
                ? null
                : _controller.loadMore,
          ),
        ),
    ];
  }

  /// Ends the fast in progress; asks first unless it is complete.
  Future<void> _end(AppLocalizations l10n, FastingStatus status) async {
    final (title, message, confirm) = switch (status) {
      FastingStatus.broken => (
        l10n.healthBreakFastTitle,
        l10n.healthBreakFastMessage,
        l10n.healthBreakFast,
      ),
      FastingStatus.cancelled => (
        l10n.healthCancelFastTitle,
        l10n.healthCancelFastMessage,
        l10n.healthCancelFast,
      ),
      _ => (null, null, null),
    };
    if (title != null && message != null && confirm != null) {
      final confirmed = await DialogUtils.showChoiceDialog(
        context,
        title: title,
        message: message,
        confirmText: confirm,
        cancelText: l10n.healthKeepFasting,
        isDestructive: true,
      );
      if (confirmed != true || !mounted) return;
    }
    await DialogUtils.showErrorOnFailure(context, _controller.end(status));
  }

  List<HealthStat> _stats(AppLocalizations l10n, FastingStats stats) {
    final values = context.healthValues;
    return [
      (label: l10n.healthFastTotal, value: values.integer(stats.totalFasts)),
      (
        label: l10n.healthFastStreak,
        value: l10n.healthDayCount(stats.currentStreakDays),
      ),
      (
        label: l10n.healthFastLongestStreak,
        value: l10n.healthDayCount(stats.longestStreakDays),
      ),
      if (stats.averageSeconds case final average?)
        (label: l10n.healthFastAverage, value: values.duration(average)),
      (label: l10n.healthFastTime, value: values.duration(stats.totalSeconds)),
      (
        label: l10n.healthFastCompletion,
        value: values.percent(stats.completionPercent),
      ),
    ];
  }

  Widget _fastTile(
    AppLocalizations l10n,
    HealthDayLabels days,
    FastingSession fast,
  ) {
    final values = context.healthValues;
    return HealthValueTile(
      title: days.day(CalendarDay.ofLocal(fast.startedAt)),
      subtitle: [
        ?fast.type?.localizedLabel(l10n, values),
        ?fast.status?.localizedLabel(l10n),
        ?fast.notes,
      ].join(' \u00b7 '),
      value: values.duration(fast.secondsAt(widget.now())),
      onTap: () => _sheets.editFast(context, fast),
    );
  }
}
