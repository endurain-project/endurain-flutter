import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/date_time_formatting.dart';
import 'package:endurain/core/utils/error_localizations.dart';
import 'package:endurain/features/activity/controllers/local_activity_history_controller.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/widgets/activity_average_pace_or_speed.dart';
import 'package:endurain/features/activity/widgets/activity_stats_formatter_scope.dart';
import 'package:endurain/features/activity/widgets/activity_type_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// The summary of a recorded activity on its details screen: type, times,
/// distance, speeds, points and upload and activity file status.
class ActivityDetailsSummary extends StatelessWidget {
  const ActivityDetailsSummary({
    super.key,
    required this.record,
    required this.controller,
  });

  final LocalActivityRecord record;
  final LocalActivityHistoryController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formatter = context.statsFormatter;
    final average = averagePaceOrSpeed(
      record,
      l10n: l10n,
      formatter: formatter,
      locale: locale,
    );

    return AdaptiveListSection(
      header: l10n.activityHistorySummary,
      children: [
        AdaptiveListTile(
          title: l10n.activityHistoryType,
          subtitle: record.activityType.localizedLabel(l10n),
        ),
        AdaptiveListTile(
          title: l10n.activityHistoryStartedAt,
          subtitle: formatLocalDateTime(context, record.startedAt),
        ),
        AdaptiveListTile(
          title: l10n.activityHistoryEndedAt,
          subtitle: formatLocalDateTime(context, record.endedAt),
        ),
        AdaptiveListTile(
          title: l10n.activityHistoryDurationLabel,
          subtitle: formatter.formatDuration(record.durationSeconds),
        ),
        if (record.elapsedDurationSeconds != record.durationSeconds)
          AdaptiveListTile(
            title: l10n.activityStatElapsedTime,
            subtitle: formatter.formatDuration(record.elapsedDurationSeconds),
          ),
        AdaptiveListTile(
          title: l10n.activityHistoryDistanceLabel,
          subtitle: formatter.formatDistance(
            record.distanceMeters,
            locale: locale,
          ),
        ),
        AdaptiveListTile(title: average.label, subtitle: average.value),
        if (record.maxSpeedMetersPerSecond != null)
          AdaptiveListTile(
            title: l10n.activityStatMaxSpeed,
            subtitle: formatter.formatSpeed(
              record.maxSpeedMetersPerSecond,
              locale: locale,
            ),
          ),
        if (record.elevationGainMeters != null)
          AdaptiveListTile(
            title: l10n.activityStatElevationGain,
            subtitle: formatter.formatElevation(
              record.elevationGainMeters,
              locale: locale,
            ),
          ),
        AdaptiveListTile(
          title: l10n.activityHistoryPointCount,
          subtitle: record.pointCount.toString(),
        ),
        AdaptiveListTile(
          title: l10n.activityHistoryUploadStatusLabel,
          subtitle: _uploadStatusDetails(context, l10n, record),
        ),
        FutureBuilder<bool>(
          future: controller.hasActivityFile(record),
          builder: (context, snapshot) {
            final hasActivityFile = snapshot.data ?? false;
            return AdaptiveListTile(
              title: l10n.activityHistoryFileStatus,
              subtitle: hasActivityFile
                  ? l10n.activityHistoryFileAvailable
                  : l10n.activityHistoryFileMissing,
            );
          },
        ),
      ],
    );
  }
}

String _uploadStatusDetails(
  BuildContext context,
  AppLocalizations l10n,
  LocalActivityRecord record,
) {
  final details = <String>[_uploadStatusLabel(l10n, record.uploadStatus)];
  if (record.lastUploadAttemptAt != null) {
    details.add(formatLocalDateTime(context, record.lastUploadAttemptAt!));
  }
  if (record.lastUploadErrorCode case final code?) {
    details.add(localizedErrorMessage(AppException(code), l10n));
  }
  return details.join('\n');
}

String _uploadStatusLabel(
  AppLocalizations l10n,
  LocalActivityUploadStatus status,
) {
  return switch (status) {
    LocalActivityUploadStatus.pending => l10n.activityUploadStatusPending,
    LocalActivityUploadStatus.uploaded => l10n.activityUploadStatusUploaded,
    LocalActivityUploadStatus.failed => l10n.activityUploadStatusFailed,
  };
}
