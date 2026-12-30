import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/controllers/health_metric_controller.dart';
import 'package:endurain/features/health_records/models/bowel_movement.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/features/health_records/widgets/bowel_movement_label.dart';
import 'package:endurain/features/health_records/widgets/health_day_label.dart';
import 'package:endurain/features/health_records/widgets/health_day_tile.dart';
import 'package:endurain/features/health_records/widgets/health_metric_actions.dart';
import 'package:endurain/features/health_records/widgets/health_metric_view.dart';
import 'package:endurain/features/health_records/widgets/health_screen_frame.dart';
import 'package:endurain/features/health_records/widgets/health_sheets.dart';
import 'package:endurain/features/health_records/widgets/reload_when_shown.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Bowel movements: how many a day, and each entry.
class BowelMovementsScreen extends StatefulWidget {
  const BowelMovementsScreen({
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
  State<BowelMovementsScreen> createState() => _BowelMovementsScreenState();
}

class _BowelMovementsScreenState extends State<BowelMovementsScreen>
    with OwnedControllers, ReloadWhenShown {
  late final HealthMetricController<BowelMovement> _controller;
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
        metric: HealthMetric.bowelMovements,
        repository: widget.repositories.records,
        sources: widget.repositories.sources,
        readPage: ({from, page = 1}) =>
            widget.repositories.records.bowelMovements(from: from, page: page),
        now: widget.now,
      ),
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
      title: l10n.healthMetricBowelMovements,
      embedded: widget.embedded,
      actions: healthMetricActions(
        context,
        _sheets,
        HealthMetric.bowelMovements,
      ),
      child: HealthMetricView(
        controller: _controller,
        listHeader: l10n.healthEntries,
        itemBuilder: _entryTile,
      ),
    );
  }

  Widget _entryTile(
    BuildContext context,
    HealthDayLabels days,
    BowelMovement entry,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return HealthValueTile(
      title: days.day(CalendarDay.ofLocal(entry.occurredAt)),
      subtitle: entry.localizedDetails(l10n),
      value: DateFormat.jm(l10n.localeName).format(entry.occurredAt.toLocal()),
      onTap: () => _sheets.editBowelMovement(context, entry),
    );
  }
}
