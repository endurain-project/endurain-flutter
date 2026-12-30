import 'package:endurain/features/health_records/controllers/health_target_controller.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_targets.dart';
import 'package:endurain/features/health_records/widgets/fast_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_form_fields.dart';
import 'package:endurain/features/health_records/widgets/health_form_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_input.dart';
import 'package:endurain/features/health_records/widgets/health_load_state.dart';
import 'package:endurain/features/health_records/widgets/health_metric_format.dart';
import 'package:endurain/features/health_records/widgets/health_metric_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:flutter/widgets.dart';

/// Sets, changes or removes the target of a metric that has one.
class HealthTargetSheet extends StatefulWidget {
  const HealthTargetSheet({
    super.key,
    required this.metric,
    required this.createController,
  });

  final HealthMetric metric;
  final HealthTargetController Function() createController;

  @override
  State<HealthTargetSheet> createState() => _HealthTargetSheetState();
}

class _HealthTargetSheetState extends State<HealthTargetSheet>
    with OwnedControllers {
  late final HealthTargetController _controller;
  late final HealthInput _input = switch (widget.metric) {
    HealthMetric.weight => _number('weight_kg', HealthQuantity.mass),
    HealthMetric.steps => _number('steps', HealthQuantity.count),
    HealthMetric.water => _number('water_ml', HealthQuantity.volume),
    HealthMetric.bowelMovements => _number('poop_count', HealthQuantity.count),
    HealthMetric.sleep => HealthDurationInput('sleep_seconds'),
    HealthMetric.fasting => HealthDurationInput('fasting_seconds'),
    HealthMetric.restingHeartRate || HealthMetric.overnightHrv =>
      throw ArgumentError.value(widget.metric, 'metric'),
  };

  /// What the server takes at most, in its unit.
  double get _highest => switch (widget.metric) {
    HealthMetric.weight => 500,
    HealthMetric.water => 20000,
    HealthMetric.bowelMovements => 20,
    _ => 1000000,
  };

  HealthNumberInput _number(String name, HealthQuantity quantity) =>
      HealthNumberInput(name, quantity, context.healthValues);

  @override
  void initState() {
    super.initState();
    _controller = registerController(
      null,
      widget.createController,
      onChanged: _takeOver,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  void _takeOver() {
    final HealthTargets? targets = _controller.targets;
    if (!mounted || targets == null) return;
    final target = HealthMetricFormat(
      widget.metric,
      context.healthValues,
    ).target(targets);
    switch (_input) {
      case final HealthNumberInput input:
        input.update(target);
      case final HealthDurationInput input:
        input.update(target?.round());
    }
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final changes = changedHealthValues([_input]);
    if (changes.isNotEmpty) await _controller.save(changes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = widget.metric.localizedLabel(l10n);
    final title = l10n.healthTargetTitle(name);
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final error = _controller.error;
        if (error != null && _controller.targets == null) {
          return HealthLoadingSheet(
            title: title,
            child: HealthLoadState(error: error, onRetry: _controller.load),
          );
        }
        return HealthFormSheet(
          title: title,
          onSave: _controller.targets == null ? null : _save,
          children: [
            switch (_input) {
              final HealthNumberInput input => HealthNumberField(
                input: input,
                label: widget.metric == HealthMetric.weight
                    ? name
                    : l10n.healthTargetPerDay,
                lowest: 1,
                highest: _highest,
                autofocus: true,
                helper: l10n.healthTargetHint,
              ),
              final HealthDurationInput input => HealthDurationField(
                input: input,
                label: widget.metric == HealthMetric.fasting
                    ? l10n.healthFastLength
                    : l10n.healthTargetPerDay,
                shortest: const Duration(minutes: 1),
                longest: widget.metric == HealthMetric.fasting
                    ? FastSheet.longest
                    : const Duration(hours: 24),
                helper: l10n.healthTargetHint,
              ),
              _ => const SizedBox.shrink(),
            },
          ],
        );
      },
    );
  }
}
