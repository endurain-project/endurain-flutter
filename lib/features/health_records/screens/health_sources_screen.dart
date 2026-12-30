import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/date_time_formatting.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/features/health_records/controllers/health_sources_controller.dart';
import 'package:endurain/features/health_records/models/health_data_source.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/features/health_records/widgets/health_load_state.dart';
import 'package:endurain/features/health_records/widgets/health_metric_label.dart';
import 'package:endurain/features/health_records/widgets/health_page.dart';
import 'package:endurain/features/health_records/widgets/health_source_label.dart';
import 'package:endurain/features/health_records/widgets/health_source_name_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_source_order_list.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

/// Where the health data comes from, and which source is used first.
class HealthSourcesScreen extends StatefulWidget {
  const HealthSourcesScreen({super.key, required this.createController});

  final HealthSourcesController Function() createController;

  /// Opens the page with the order of [metric], for one that has an order.
  static Future<void> open(
    BuildContext context,
    HealthRepositories repositories, {
    HealthMetric metric = HealthMetric.steps,
  }) => pushHealthPage(
    context,
    repositories,
    (_) => HealthSourcesScreen(
      createController: () => HealthSourcesController(
        repository: repositories.sources,
        metric: metric,
      ),
    ),
  );

  @override
  State<HealthSourcesScreen> createState() => _HealthSourcesScreenState();
}

class _HealthSourcesScreenState extends State<HealthSourcesScreen>
    with OwnedControllers {
  late final HealthSourcesController _controller;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller = registerController(null, widget.createController);
    unawaited(_controller.load());
  }

  /// Whether an order that is not saved may go.
  Future<bool> _mayDiscard() async {
    if (!_controller.hasUnsavedOrder) return true;
    final l10n = AppLocalizations.of(context)!;
    return DialogUtils.showConfirmDialog(
      context,
      title: l10n.healthOrderUnsavedTitle,
      message: l10n.healthOrderUnsavedMessage,
      confirmText: l10n.activityDiscard,
      isDestructive: true,
    );
  }

  Future<void> _setMetric(HealthMetric metric) async {
    if (metric != _controller.metric && await _mayDiscard()) {
      await _controller.setMetric(metric);
    }
  }

  Future<void> _leave() async {
    if (await _mayDiscard() && mounted) Navigator.pop(context);
  }

  Future<void> _saveOrder(AppLocalizations l10n) async {
    setState(() => _isSaving = true);
    AppException? failure;
    try {
      await _controller.saveOrder();
    } on AppException catch (error) {
      failure = error;
    }
    if (!mounted) return;
    setState(() => _isSaving = false);
    await (failure == null
        ? DialogUtils.showMessage(context, l10n.healthOrderSaved)
        : DialogUtils.showErrorDialog(context, failure));
  }

  Future<void> _rename(HealthDataSource source) => showAdaptiveSheet<void>(
    context: context,
    builder: (_) => HealthSourceNameSheet(
      source: source,
      onRename: (name) => _controller.rename(source.id, name),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => PopScope(
        canPop: !_controller.hasUnsavedOrder && !_isSaving,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !_isSaving) unawaited(_leave());
        },
        child: AdaptiveScaffold(
          title: l10n.healthSources,
          body: ListView(
            padding: readableContentPadding(context),
            children: _content(context, l10n),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, AppLocalizations l10n) {
    final sources = _controller.sources;
    const gap = SizedBox(height: UIConstants.paddingStandard);
    if (sources == null) {
      return [
        HealthLoadState(error: _controller.error, onRetry: _controller.load),
      ];
    }
    if (sources.isEmpty) {
      return [AdaptiveEmptyStateText(message: l10n.healthNoRecords)];
    }
    final isOrderRead = _controller.ordered.isNotEmpty;
    return [
      if (_controller.error != null && isOrderRead) const HealthRefreshNotice(),
      Text(
        l10n.healthSourcesOrderNote,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      gap,
      AdaptiveSegmentedControl<HealthMetric>(
        labels: {
          for (final metric in HealthSourcesController.metrics)
            metric: metric.localizedLabel(l10n),
        },
        selected: _controller.metric,
        onChanged: _setMetric,
      ),
      gap,
      if (isOrderRead)
        AbsorbPointer(
          absorbing: _isSaving,
          child: HealthSourceOrderList(
            sources: _controller.ordered,
            onMove: _controller.move,
          ),
        )
      else
        HealthLoadState(error: _controller.error, onRetry: _controller.load),
      gap,
      AdaptiveButton(
        label: l10n.healthSaveOrder,
        expand: true,
        onPressed: _controller.hasUnsavedOrder && !_isSaving
            ? () => _saveOrder(l10n)
            : null,
      ),
      const SizedBox(height: UIConstants.paddingLarge),
      AdaptiveListSection(
        header: l10n.healthYourSources,
        children: [
          for (final source in sources) _sourceTile(context, l10n, source),
        ],
      ),
    ];
  }

  Widget _sourceTile(
    BuildContext context,
    AppLocalizations l10n,
    HealthDataSource source,
  ) {
    final (material, cupertino) = switch (source.kind) {
      HealthDataSourceKind.manual => (
        Icons.edit_note,
        CupertinoIcons.square_pencil,
      ),
      HealthDataSourceKind.provider => (
        Icons.sync,
        CupertinoIcons.arrow_2_circlepath,
      ),
      _ => (Icons.smartphone, CupertinoIcons.device_phone_portrait),
    };
    return AdaptiveListTile(
      leading: AdaptiveIcon(
        materialIcon: material,
        cupertinoIcon: cupertino,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: source.localizedLabel(l10n),
      subtitle: [
        ?source.originApp ?? source.appId,
        l10n.healthSourceSince(formatLocalDate(context, source.createdAt)),
      ].join(' \u00b7 '),
      trailing: source.kind == HealthDataSourceKind.client
          ? AdaptiveBarButton(
              label: l10n.healthRenameSource,
              materialIcon: Icons.edit_outlined,
              cupertinoIcon: CupertinoIcons.pencil,
              onPressed: () => _rename(source),
            )
          : null,
    );
  }
}
