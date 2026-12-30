import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/date_time_formatting.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/core/utils/health_day_labels.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/models/health_metric_span.dart';
import 'package:endurain/features/health/screens/health_data_day_screen.dart';
import 'package:endurain/features/health/screens/health_data_kinds_screen.dart';
import 'package:endurain/features/health/widgets/health_data_counts.dart';
import 'package:endurain/features/health/widgets/health_data_label.dart';
import 'package:endurain/features/health/widgets/health_data_range_tile.dart';
import 'package:endurain/features/health/widgets/health_data_status_tile.dart';
import 'package:endurain/features/health/widgets/health_sync_inline_error.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/lazy_list_section.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// What to import and the days the server does not have yet.
class HealthDataAvailableView extends StatelessWidget {
  const HealthDataAvailableView({
    super.key,
    required this.controller,
    required this.onOpenHealthConnect,
  });

  final DailyHealthDataController controller;

  /// Opens Endurain's access in Health Connect.
  final VoidCallback onOpenHealthConnect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final preview = controller.preview;
    final records = preview?.records ?? const <HealthMetricRecord>[];
    final days = <CalendarDay, List<HealthMetricRecord>>{};
    for (final record in records) {
      days.putIfAbsent(record.day, () => []).add(record);
    }
    final recordsByDay = days.values.toList();

    return RefreshIndicator.adaptive(
      onRefresh: controller.loadAvailable,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: paddedSlivers(readableContentPadding(context), [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UIConstants.paddingStandard,
              children: [
                _buildSettings(context, l10n),
                if (controller.actionError case final error?)
                  HealthSyncInlineError(error: error),
                if (controller.status.error != null || records.isEmpty)
                  HealthDataStatusTile(controller: controller),
                if (controller.notAllowed.isNotEmpty)
                  _buildAccessNotice(context, l10n),
                if (preview != null)
                  ?_buildLimitNotice(context, l10n, preview.span),
                if (controller.previewError case final error?)
                  _buildPreviewError(l10n, error),
                if (records.isNotEmpty)
                  HealthDataCounts(kinds: controller.kinds, records: records)
                else if (controller.previewError == null)
                  _buildNoRecords(context, l10n),
              ],
            ),
          ),
          if (records.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.only(top: UIConstants.paddingStandard),
              sliver: LazyListSection(
                header: l10n.healthDataNotImported,
                itemCount: recordsByDay.length,
                itemBuilder: (context, index) =>
                    _DayTile(records: recordsByDay[index]),
              ),
            ),
          if (preview != null && !preview.isComplete)
            SliverToBoxAdapter(child: _buildMore(context, l10n, preview)),
        ]),
      ),
    );
  }

  Widget _buildSettings(BuildContext context, AppLocalizations l10n) {
    final kinds = [
      for (final kind in HealthMetricKind.values)
        if (controller.kinds.contains(kind)) kind.localizedLabel(l10n),
    ];
    return AdaptiveListSection(
      children: [
        AdaptiveListTile(
          title: l10n.healthDataWhatToImport,
          subtitle: kinds.isEmpty
              ? l10n.healthDataNothingSelected
              : kinds.join(', '),
          leading: const AdaptiveIcon(
            materialIcon: Icons.monitor_heart_outlined,
            cupertinoIcon: CupertinoIcons.heart,
          ),
          onTap: () => adaptivePush<void>(
            context,
            (_) => HealthDataKindsScreen(controller: controller),
          ),
        ),
        HealthDataRangeTile(controller: controller),
        AdaptiveSwitchListTile(
          title: l10n.healthSyncAutoSyncTitle,
          subtitle: l10n.healthDataAutoSubtitle,
          leading: const AdaptiveIcon(
            materialIcon: Icons.sync,
            cupertinoIcon: CupertinoIcons.arrow_2_circlepath,
          ),
          value: controller.autoImport,
          onChanged: controller.isBusy ? null : controller.setAutoImport,
        ),
      ],
    );
  }

  /// Names what Health Connect keeps from the app. HealthKit never tells, so
  /// iOS has no such notice.
  Widget _buildAccessNotice(BuildContext context, AppLocalizations l10n) {
    final kinds = [
      for (final kind in HealthMetricKind.values)
        if (controller.notAllowed.contains(kind)) kind.localizedLabel(l10n),
    ];
    return _Notice(
      text: l10n.healthDataNotAllowed(kinds.join(', ')),
      action: controller.accessDeclined
          ? _openHealthConnectButton(l10n)
          : AdaptiveButton(
              label: l10n.healthAccessAllow,
              variant: AdaptiveButtonVariant.secondary,
              onPressed: controller.canChange ? controller.requestAccess : null,
            ),
    );
  }

  /// Why the list does not go as far back as the user chose.
  Widget? _buildLimitNotice(
    BuildContext context,
    AppLocalizations l10n,
    HealthMetricSpan span,
  ) => switch (span.limit) {
    HealthMetricLimit.none => null,
    HealthMetricLimit.server => _Notice(
      text: l10n.healthDataServerLimit(
        formatLocalDate(context, span.first.localStart),
      ),
    ),
    HealthMetricLimit.readableHistory
        when defaultTargetPlatform == TargetPlatform.iOS =>
      _Notice(text: l10n.healthDataHistoryLimitIos),
    HealthMetricLimit.readableHistory => _Notice(
      text: l10n.healthDataHistoryLimitAndroid,
      action: controller.historyDeclined
          ? _openHealthConnectButton(l10n)
          : AdaptiveButton(
              label: l10n.healthAccessAllow,
              variant: AdaptiveButtonVariant.secondary,
              onPressed: controller.canChange
                  ? controller.requestHistoryAccess
                  : null,
            ),
    ),
  };

  Widget _openHealthConnectButton(AppLocalizations l10n) => AdaptiveButton(
    label: l10n.healthAccessOpenHealthConnect,
    variant: AdaptiveButtonVariant.secondary,
    onPressed: onOpenHealthConnect,
  );

  Widget _buildPreviewError(AppLocalizations l10n, AppException error) =>
      Column(
        spacing: UIConstants.paddingStandard,
        children: [
          HealthSyncInlineError(error: error),
          AdaptiveButton(
            label: l10n.activityHistoryRefresh,
            variant: AdaptiveButtonVariant.secondary,
            onPressed: controller.loadAvailable,
          ),
        ],
      );

  /// What stands in place of the days when none is listed: that they are
  /// being read, or that there are none.
  Widget _buildNoRecords(BuildContext context, AppLocalizations l10n) {
    if (controller.isLoadingPreview) {
      return const Padding(
        padding: EdgeInsets.all(UIConstants.paddingXLarge),
        child: Center(child: AdaptiveLoadingIndicator()),
      );
    }
    if (controller.kinds.isEmpty) return const SizedBox.shrink();
    // With something imported, no new data is what the status tile tells.
    if (controller.imported.isNotEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        AdaptiveEmptyStateText(message: l10n.healthDataNoneFound),
        // Android tells what is not allowed, which has a notice of its own.
        if (defaultTargetPlatform == TargetPlatform.iOS)
          _Notice(
            text: l10n.healthDataAccessMayBeOffIos,
            action: AdaptiveButton(
              label: l10n.healthSyncReviewAccess,
              variant: AdaptiveButtonVariant.secondary,
              onPressed: () => DialogUtils.showMessage(
                context,
                l10n.healthDataHowToChangeIos,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMore(
    BuildContext context,
    AppLocalizations l10n,
    HealthMetricPreview preview,
  ) => Padding(
    padding: const EdgeInsets.only(top: UIConstants.paddingStandard),
    child: Column(
      spacing: UIConstants.paddingStandard,
      children: [
        if (controller.moreError case final error?)
          HealthSyncInlineError(error: error),
        _Notice(
          text: l10n.healthDataReadSoFar(
            formatLocalDate(context, preview.first.localStart),
          ),
          action: AdaptiveButton(
            label: l10n.activityHistoryLoadMore,
            variant: AdaptiveButtonVariant.secondary,
            onPressed: controller.isLoadingPreview
                ? null
                : controller.loadMoreAvailable,
          ),
        ),
      ],
    ),
  );
}

/// One day, with the values of all its apps.
class _DayTile extends StatelessWidget {
  const _DayTile({required this.records});

  final List<HealthMetricRecord> records;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdaptiveListTile(
      title: HealthDayLabels.of(
        context,
        CalendarDay.ofLocal(DateTime.now()),
      ).day(records.first.day),
      subtitle: [
        for (final kind in HealthMetricKind.values)
          for (final record in records)
            if (record.kind == kind) _describe(context, l10n, record),
      ].join(' · '),
      onTap: () => adaptivePush<void>(
        context,
        (_) => HealthDataDayScreen(records: records),
      ),
    );
  }

  static String _describe(
    BuildContext context,
    AppLocalizations l10n,
    HealthMetricRecord record,
  ) {
    final value = record.kind.formatValue(context, record.value);
    return switch (record.kind) {
      HealthMetricKind.steps => l10n.healthDataStepsValue(
        record.value.round(),
        value,
      ),
      HealthMetricKind.sleep => l10n.healthDataSleepValue(value),
      HealthMetricKind.weight => value,
      HealthMetricKind.water => l10n.healthDataWaterValue(value),
    };
  }
}

/// A short explanation, with what to do about it.
class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Column(
    spacing: UIConstants.paddingCompact,
    children: [
      Text(
        text,
        style: Theme.of(context).textTheme.bodySmall,
        textAlign: TextAlign.center,
      ),
      ?action,
    ],
  );
}
