import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/controllers/health_night_controller.dart';
import 'package:endurain/features/health_records/models/health_data_source.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/features/health_records/screens/health_sources_screen.dart';
import 'package:endurain/features/health_records/widgets/health_day_label.dart';
import 'package:endurain/features/health_records/widgets/health_load_state.dart';
import 'package:endurain/features/health_records/widgets/health_night_measurements.dart';
import 'package:endurain/features/health_records/widgets/health_overview_cards.dart';
import 'package:endurain/features/health_records/widgets/health_sheets.dart';
import 'package:endurain/features/health_records/widgets/health_source_label.dart';
import 'package:endurain/features/health_records/widgets/health_value_text.dart';
import 'package:endurain/features/health_records/widgets/reload_when_shown.dart';
import 'package:endurain/features/health_records/widgets/sleep_stage_chart.dart';
import 'package:endurain/features/health_records/widgets/sleep_stage_table.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// One night: how long, its stages, and what was measured.
class HealthNightScreen extends StatefulWidget {
  const HealthNightScreen({
    super.key,
    required this.createController,
    required this.repositories,
    this.source,
    this.otherSources = 0,
    this.now = DateTime.now,
  });

  final HealthNightController Function() createController;
  final HealthRepositories repositories;

  /// Where the night comes from, or `null` when that is not known.
  final HealthDataSource? source;

  /// How many other sources have a record of the night.
  final int otherSources;
  final DateTime Function() now;

  @override
  State<HealthNightScreen> createState() => _HealthNightScreenState();
}

class _HealthNightScreenState extends State<HealthNightScreen>
    with OwnedControllers, ReloadWhenShown {
  late final HealthNightController _controller;

  @override
  void initState() {
    super.initState();
    _controller = registerController(null, widget.createController);
  }

  @override
  Listenable get changes => widget.repositories.changes;

  @override
  Future<void> reload() async {
    await _controller.load();
    if (_controller.isGone && mounted) Navigator.pop(context);
  }

  /// Shows the records of the night, where it can be changed and deleted.
  Future<void> _openSources() =>
      HealthSheets(widget.repositories, now: widget.now).showDay(
        context,
        HealthMetric.sleep,
        _controller.night.day,
        onOrderSources: () => HealthSourcesScreen.open(
          context,
          widget.repositories,
          metric: HealthMetric.sleep,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final days = HealthDayLabels.of(context, CalendarDay.ofLocal(widget.now()));
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => AdaptiveScaffold(
        title: days.day(_controller.night.day),
        body: RefreshIndicator.adaptive(
          onRefresh: reload,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: readableContentPadding(context),
            children: _content(context, _controller.night),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, SleepRecord night) {
    final l10n = AppLocalizations.of(context)!;
    final source = widget.source;
    const gap = SizedBox(height: UIConstants.paddingMedium);
    return [
      if (_controller.error != null) const HealthRefreshNotice(),
      AdaptiveCard(
        child: Padding(
          padding: const EdgeInsets.all(UIConstants.paddingStandard),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _headline(context, l10n, night),
              if (night.stages.isNotEmpty) ...[
                const SizedBox(height: UIConstants.paddingStandard),
                SleepStageChart(
                  stages: night.stages,
                  clock: (instant) => _clock(l10n, night, instant),
                ),
              ] else if (night.hasStages && _controller.isLoading)
                const Center(child: AdaptiveLoadingIndicator()),
            ],
          ),
        ),
      ),
      if (night.stageSeconds.isNotEmpty) ...[
        gap,
        SleepStageTable(night: night),
      ],
      if (HealthNightMeasurements.hasAny(night)) ...[
        HealthGroupHeader(l10n.healthDuringTheNight),
        HealthNightMeasurements(night: night),
      ],
      gap,
      AdaptiveListSection(
        children: [
          AdaptiveListTile(
            title: source?.localizedLabel(l10n) ?? l10n.healthSources,
            subtitle: widget.otherSources > 0
                ? l10n.healthMoreSources(widget.otherSources)
                : null,
            onTap: _openSources,
          ),
        ],
      ),
    ];
  }

  Widget _headline(
    BuildContext context,
    AppLocalizations l10n,
    SleepRecord night,
  ) {
    final theme = Theme.of(context).textTheme;
    final total = night.totalSeconds;
    final start = night.localStart ?? night.startedAt?.toLocal();
    final end = night.localEnd ?? night.endedAt?.toLocal();
    final time = DateFormat.jm(l10n.localeName);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            start == null || end == null
                ? l10n.healthAsleep
                : l10n.healthAsleepBetween(
                    time.format(start),
                    time.format(end),
                  ),
            style: theme.bodyMedium,
          ),
          HealthValueText(
            total == null ? '\u2013' : context.healthValues.duration(total),
            style: theme.displaySmall,
          ),
          if (night.score case final score?)
            Text(
              night.isScoredByEndurain
                  ? l10n.healthSleepScoreByEndurain('$score')
                  : l10n.healthSleepScore('$score'),
              style: theme.bodyMedium,
            ),
        ],
      ),
    );
  }

  static String _clock(
    AppLocalizations l10n,
    SleepRecord night,
    DateTime instant,
  ) {
    final offset = night.clockOffset;
    return DateFormat.jm(
      l10n.localeName,
    ).format(offset == null ? instant.toLocal() : instant.toUtc().add(offset));
  }
}
