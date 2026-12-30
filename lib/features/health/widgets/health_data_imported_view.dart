import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/error_localizations.dart';
import 'package:endurain/core/utils/health_day_labels.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/widgets/health_data_label.dart';
import 'package:endurain/features/health/widgets/health_data_status_tile.dart';
import 'package:endurain/features/health/widgets/health_sync_inline_error.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/lazy_list_section.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:material_ui/material_ui.dart';

/// What this phone sent, day by day: each value with its app and when, and
/// what the server did not accept.
class HealthDataImportedView extends StatelessWidget {
  const HealthDataImportedView({super.key, required this.controller});

  final DailyHealthDataController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = <CalendarDay, List<HealthMetricEntry>>{};
    for (final entry in controller.imported) {
      days.putIfAbsent(entry.day, () => []).add(entry);
    }
    final entriesByDay = days.values.toList();

    return RefreshIndicator.adaptive(
      onRefresh: controller.loadImported,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: paddedSlivers(readableContentPadding(context), [
          SliverToBoxAdapter(
            child: HealthDataStatusTile(controller: controller),
          ),
          if (controller.importedError case final error?)
            SliverToBoxAdapter(child: HealthSyncInlineError(error: error))
          else if (days.isEmpty && !controller.isLoadingImported)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: UIConstants.paddingXLarge,
                ),
                child: AdaptiveEmptyStateText(
                  message: l10n.healthDataImportedEmpty,
                ),
              ),
            ),
          SliverList.builder(
            itemCount: entriesByDay.length,
            itemBuilder: (context, index) {
              final entries = entriesByDay[index];
              return Padding(
                padding: const EdgeInsets.only(
                  top: UIConstants.paddingStandard,
                ),
                child: AdaptiveListSection(
                  header: HealthDayLabels.of(
                    context,
                    CalendarDay.ofLocal(DateTime.now()),
                  ).day(entries.first.day),
                  children: [
                    for (final entry in entries)
                      _EntryTile(
                        entry: entry,
                        onRetry: controller.canChange
                            ? () => controller.retry(entry)
                            : null,
                      ),
                  ],
                ),
              );
            },
          ),
          if (controller.hasMoreImported)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: UIConstants.paddingStandard,
                ),
                child: Center(
                  child: AdaptiveButton(
                    label: l10n.activityHistoryLoadMore,
                    variant: AdaptiveButtonVariant.secondary,
                    onPressed: controller.isLoadingImported
                        ? null
                        : controller.loadMoreImported,
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.onRetry});

  final HealthMetricEntry entry;

  /// Sends a refused value again; `null` while that is not possible.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final app = entry.originName ?? entry.key.originApp;
    final value = entry.kind.formatValue(context, entry.value);
    if (entry.error case final error?) {
      return AdaptiveListTile(
        title: entry.kind.localizedLabel(l10n),
        subtitle: [
          '$app · $value',
          localizedErrorMessage(AppException(error), l10n),
        ].join('\n'),
        leading: AdaptiveIcon(
          materialIcon: Icons.error_outline,
          cupertinoIcon: CupertinoIcons.exclamationmark_circle,
          color: theme.colorScheme.error,
        ),
        trailing: Text(
          l10n.tryAgain,
          style: theme.textTheme.labelLarge?.copyWith(
            color: onRetry == null
                ? theme.disabledColor
                : theme.colorScheme.primary,
          ),
        ),
        onTap: onRetry,
      );
    }
    return AdaptiveListTile(
      title: entry.kind.localizedLabel(l10n),
      subtitle: '$app · ${formatHealthTime(context, entry.updatedAt)}',
      leading: entry.kind.icon,
      trailing: Text(value, style: theme.textTheme.bodyLarge),
    );
  }
}
