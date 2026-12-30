import 'dart:async';

import 'package:endurain/core/utils/health_day_labels.dart';
import 'package:endurain/features/health_records/controllers/health_metric_controller.dart';
import 'package:endurain/features/health_records/controllers/health_night_controller.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/features/health_records/screens/health_night_screen.dart';
import 'package:endurain/features/health_records/screens/health_sources_screen.dart';
import 'package:endurain/features/health_records/widgets/health_day_tile.dart';
import 'package:endurain/features/health_records/widgets/health_metric_actions.dart';
import 'package:endurain/features/health_records/widgets/health_metric_format.dart';
import 'package:endurain/features/health_records/widgets/health_metric_label.dart';
import 'package:endurain/features/health_records/widgets/health_metric_view.dart';
import 'package:endurain/features/health_records/widgets/health_page.dart';
import 'package:endurain/features/health_records/widgets/health_screen_frame.dart';
import 'package:endurain/features/health_records/widgets/health_sheets.dart';
import 'package:endurain/features/health_records/widgets/health_source_label.dart';
import 'package:endurain/features/health_records/widgets/reload_when_shown.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:flutter/widgets.dart';

/// A metric with one value per day: its chart and its days.
class HealthMetricScreen extends StatefulWidget {
  const HealthMetricScreen({
    super.key,
    required this.metric,
    required this.repositories,
    this.embedded = false,
    this.now = DateTime.now,
  });

  final HealthMetric metric;
  final HealthRepositories repositories;

  /// Whether the screen is shown beside the Health tab.
  final bool embedded;
  final DateTime Function() now;

  @override
  State<HealthMetricScreen> createState() => _HealthMetricScreenState();
}

class _HealthMetricScreenState extends State<HealthMetricScreen>
    with OwnedControllers, ReloadWhenShown {
  late final HealthMetricController<HealthDay<HealthRecord>> _controller;
  late final HealthSheets _sheets = HealthSheets(
    widget.repositories,
    now: widget.now,
  );

  @override
  void initState() {
    super.initState();
    _controller = registerController(
      null,
      () => HealthMetricController(
        metric: widget.metric,
        repository: widget.repositories.records,
        sources: widget.repositories.sources,
        readPage: ({from, page = 1}) => widget.repositories.records.days(
          widget.metric,
          from: from,
          page: page,
        ),
        now: widget.now,
      ),
    );
  }

  @override
  Listenable get changes => widget.repositories.changes;

  @override
  Future<void> reload() => _controller.load();

  void _open(HealthDay<HealthRecord> day) {
    final used = day.used;
    if (used is SleepRecord) {
      _openNight(used, otherSources: day.records.length - 1);
      return;
    }
    unawaited(
      _sheets.showDay(
        context,
        widget.metric,
        day.day,
        onOrderSources: () => HealthSourcesScreen.open(
          context,
          widget.repositories,
          metric: widget.metric,
        ),
      ),
    );
  }

  void _openNight(SleepRecord night, {required int otherSources}) {
    unawaited(
      pushHealthPage(
        context,
        widget.repositories,
        (context) => HealthNightScreen(
          repositories: widget.repositories,
          source: _controller.source(night.sourceId),
          now: widget.now,
          createController: () => HealthNightController(
            night: night,
            otherSources: otherSources,
            repository: widget.repositories.records,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isNightly = switch (widget.metric) {
      HealthMetric.sleep ||
      HealthMetric.restingHeartRate ||
      HealthMetric.overnightHrv => true,
      _ => false,
    };
    return HealthScreenFrame(
      title: widget.metric.localizedLabel(l10n),
      embedded: widget.embedded,
      actions: healthMetricActions(context, _sheets, widget.metric),
      child: HealthMetricView(
        controller: _controller,
        listHeader: isNightly ? l10n.healthNights : l10n.healthDays,
        itemBuilder: _dayTile,
      ),
    );
  }

  Widget _dayTile(
    BuildContext context,
    HealthDayLabels days,
    HealthDay<HealthRecord> day,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final format = HealthMetricFormat(widget.metric, context.healthValues);
    final used = day.used;
    final value = format.of(used);
    final others = day.records.length - 1;
    return HealthValueTile(
      title: days.day(day.day),
      subtitle: [
        ?_controller.source(used.sourceId)?.localizedLabel(l10n),
        if (others > 0) l10n.healthMoreSources(others),
      ].join(' \u00b7 '),
      value: value == null ? '\u2013' : format.value(value),
      onTap: () => _open(day),
    );
  }
}
