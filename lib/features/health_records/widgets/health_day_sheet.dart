import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/features/health_records/controllers/health_day_controller.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/widgets/health_day_label.dart';
import 'package:endurain/features/health_records/widgets/health_form_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_load_state.dart';
import 'package:endurain/features/health_records/widgets/health_metric_format.dart';
import 'package:endurain/features/health_records/widgets/health_metric_label.dart';
import 'package:endurain/features/health_records/widgets/health_source_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

/// What the user wants to do next about a day.
enum HealthDayAction { logOwn, orderSources }

/// What every source says of a day, and which one Endurain uses. Resolves to
/// what the user goes on to do, if anything.
class HealthDaySheet extends StatefulWidget {
  const HealthDaySheet({super.key, required this.createController});

  final HealthDayController Function() createController;

  @override
  State<HealthDaySheet> createState() => _HealthDaySheetState();
}

class _HealthDaySheetState extends State<HealthDaySheet> with OwnedControllers {
  late final HealthDayController _controller;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _controller = registerController(null, widget.createController);
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  Future<void> _delete(AppLocalizations l10n, HealthRecord record) async {
    final source = _controller.source(record.sourceId)?.localizedLabel(l10n);
    final confirmed = await DialogUtils.showConfirmDialog(
      context,
      title: l10n.healthDeleteTitle,
      message: record.isOwnEntry || source == null
          ? l10n.healthDeleteMessage
          : l10n.healthDeleteImportedMessage(source),
      confirmText: l10n.healthDelete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _isBusy = true);
    await DialogUtils.showErrorOnFailure(context, _controller.delete(record));
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (_controller.isLoaded && _controller.records.isEmpty) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final title = HealthDayLabels.of(
          context,
          _controller.today,
        ).day(_controller.day);
        final error = _controller.error;
        if (!_controller.isLoaded || error != null) {
          return HealthLoadingSheet(
            title: title,
            child: HealthLoadState(error: error, onRetry: _controller.load),
          );
        }
        return PopScope(
          canPop: !_isBusy,
          child: AdaptiveSheet(
            title: title,
            closeLabel: l10n.activityDone,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                UIConstants.paddingStandard,
                UIConstants.paddingCompact,
                UIConstants.paddingStandard,
                UIConstants.paddingStandard,
              ),
              child: AbsorbPointer(
                absorbing: _isBusy,
                child: _content(context, l10n),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, AppLocalizations l10n) {
    final records = _controller.records;
    final metric = _controller.metric;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UIConstants.paddingStandard,
      children: [
        if (records.isEmpty)
          AdaptiveEmptyStateText(message: l10n.healthNoRecords)
        else
          AdaptiveListSection(
            children: [
              for (final record in records) _recordTile(context, l10n, record),
            ],
          ),
        if (records.length > 1) ...[
          Text(
            l10n.healthDaySourcesNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          AdaptiveButton(
            label: l10n.healthChangeOrder,
            variant: AdaptiveButtonVariant.secondary,
            expand: true,
            onPressed: () =>
                Navigator.pop(context, HealthDayAction.orderSources),
          ),
        ],
        if (_controller.ownEntry == null)
          AdaptiveButton(
            label: l10n.healthLogMetric(metric.localizedLabel(l10n)),
            expand: true,
            onPressed: () => Navigator.pop(context, HealthDayAction.logOwn),
          ),
      ],
    );
  }

  Widget _recordTile(
    BuildContext context,
    AppLocalizations l10n,
    HealthRecord record,
  ) {
    final values = context.healthValues;
    final format = HealthMetricFormat(_controller.metric, values);
    final value = format.of(record);
    final isUsed =
        _controller.records.length > 1 && record == _controller.records.first;
    return AdaptiveListTile(
      title: value == null ? '\u2013' : format.value(value),
      subtitle: [
        ?_controller.source(record.sourceId)?.localizedLabel(l10n),
        if (record is WeightRecord) ...[
          if (record.bodyFatPercent case final fat?)
            '${l10n.healthBodyFat} ${values.percent(fat, decimals: 1)}',
          if (record.bodyWaterPercent case final water?)
            '${l10n.healthBodyWater} ${values.percent(water, decimals: 1)}',
          if (record.muscleMassKg case final muscle?)
            '${l10n.healthMuscleMass} ${values.weight(muscle)}',
          if (record.boneMassKg case final bone?)
            '${l10n.healthBoneMass} ${values.weight(bone)}',
        ],
      ].join(' \u00b7 '),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isUsed) _UsedBadge(label: l10n.healthUsed),
          if (record.isOwnEntry)
            AdaptiveBarButton(
              label: l10n.healthEditEntry,
              materialIcon: Icons.edit_outlined,
              cupertinoIcon: CupertinoIcons.pencil,
              onPressed: () => Navigator.pop(context, HealthDayAction.logOwn),
            ),
          AdaptiveBarButton(
            label: l10n.healthDeleteEntry,
            materialIcon: Icons.delete_outline,
            cupertinoIcon: CupertinoIcons.delete,
            onPressed: () => _delete(l10n, record),
          ),
        ],
      ),
    );
  }
}

/// Marks the record Endurain uses.
class _UsedBadge extends StatelessWidget {
  const _UsedBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: theme.colorScheme.primaryContainer,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: UIConstants.paddingCompact,
          vertical: UIConstants.paddingSmall,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
