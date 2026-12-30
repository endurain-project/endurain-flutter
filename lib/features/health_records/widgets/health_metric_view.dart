import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/core/utils/health_day_labels.dart';
import 'package:endurain/features/health_records/controllers/health_metric_controller.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/widgets/health_chart_card.dart';
import 'package:endurain/features/health_records/widgets/health_load_state.dart';
import 'package:endurain/features/health_records/widgets/health_metric_format.dart';
import 'package:endurain/features/health_records/widgets/health_metric_stats.dart';
import 'package:endurain/features/health_records/widgets/health_range_picker.dart';
import 'package:endurain/features/health_records/widgets/health_stats_card.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/lazy_list_section.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:material_ui/material_ui.dart';

/// A metric's page below its title: the range, the chart, the figures and the
/// list.
class HealthMetricView<T> extends StatelessWidget {
  const HealthMetricView({
    super.key,
    required this.controller,
    required this.listHeader,
    required this.itemBuilder,
  });

  final HealthMetricController<T> controller;
  final String listHeader;

  /// One row of the list.
  final Widget Function(BuildContext context, HealthDayLabels days, T entry)
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator.adaptive(
      onRefresh: controller.load,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final days = HealthDayLabels.of(context, controller.today);
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: paddedSlivers(readableContentPadding(context), [
              SliverToBoxAdapter(child: _head(context, days)),
              if (controller.entries.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: SizedBox(height: UIConstants.paddingLarge),
                ),
                LazyListSection(
                  header: listHeader,
                  itemCount: controller.entries.length,
                  itemBuilder: (context, index) =>
                      itemBuilder(context, days, controller.entries[index]),
                ),
              ],
              if (controller.hasMore)
                SliverToBoxAdapter(
                  child: HealthLoadMoreButton(
                    onPressed: controller.isLoading || controller.isLoadingMore
                        ? null
                        : controller.loadMore,
                  ),
                ),
            ]),
          );
        },
      ),
    );
  }

  Widget _head(BuildContext context, HealthDayLabels days) {
    final l10n = AppLocalizations.of(context)!;
    final values = context.healthValues;
    final format = HealthMetricFormat(controller.metric, values);
    final series = controller.series;
    final target = format.target(controller.targets);
    final limitedTo = controller.limitedToDays;
    const gap = SizedBox(height: UIConstants.paddingMedium);

    final Widget content;
    if (series == null) {
      content = HealthLoadState(
        error: controller.isLoading ? null : controller.error,
        onRetry: controller.load,
      );
    } else if (series.points.isEmpty) {
      content = AdaptiveEmptyStateText(message: l10n.healthNoRecords);
    } else {
      final latest = switch (controller.entries.firstOrNull) {
        final HealthDay<HealthRecord> day => day.used,
        _ => null,
      };
      final stats = healthMetricStats(
        l10n: l10n,
        values: values,
        format: format,
        series: series,
        target: target,
        latest: latest,
      );
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HealthChartCard(
            series: series,
            first: controller.firstDay,
            format: format,
            days: days,
            target: target,
            latest: latest,
          ),
          if (stats.isNotEmpty) ...[gap, HealthStatsCard(stats: stats)],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (series != null && controller.error != null)
          const HealthRefreshNotice(),
        HealthRangePicker(
          range: controller.range,
          onChanged: controller.setRange,
        ),
        gap,
        if (limitedTo != null) ...[
          Text(
            l10n.healthLimitedDays(limitedTo),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          gap,
        ],
        content,
      ],
    );
  }
}

/// Adds the next page to a list, and says why when it cannot.
class HealthLoadMoreButton extends StatelessWidget {
  const HealthLoadMoreButton({super.key, required this.onPressed});

  /// `null` while a page is on its way.
  final Future<void> Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    final onPressed = this.onPressed;
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: UIConstants.paddingStandard,
      ),
      child: Center(
        child: AdaptiveButton(
          label: AppLocalizations.of(context)!.activityHistoryLoadMore,
          onPressed: onPressed == null
              ? null
              : () => DialogUtils.showErrorOnFailure(context, onPressed()),
        ),
      ),
    );
  }
}
