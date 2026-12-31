import 'package:endurain/features/health_records/controllers/health_day_controller.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/widgets/health_day_form.dart';
import 'package:endurain/features/health_records/widgets/health_form_fields.dart';
import 'package:endurain/features/health_records/widgets/health_input.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:flutter/widgets.dart';

/// Logs the steps of a day, or its weight with the body composition.
class HealthValuesSheet extends StatefulWidget {
  const HealthValuesSheet({super.key, required this.createController});

  final HealthDayController Function() createController;

  @override
  State<HealthValuesSheet> createState() => _HealthValuesSheetState();
}

class _HealthValuesSheetState extends State<HealthValuesSheet>
    with OwnedControllers {
  static const double _mostSteps = 1000000;
  static const double _heaviest = 500;

  late final HealthDayController _controller;
  late final HealthNumberInput _steps = _number('steps', HealthQuantity.count);
  late final HealthNumberInput _weight = _number(
    'weight_kg',
    HealthQuantity.mass,
  );
  late final HealthNumberInput _bodyFat = _number(
    'body_fat_percent',
    HealthQuantity.percent,
  );
  late final HealthNumberInput _bodyWater = _number(
    'body_water_percent',
    HealthQuantity.percent,
  );
  late final HealthNumberInput _muscle = _number(
    'muscle_mass_kg',
    HealthQuantity.mass,
  );
  late final HealthNumberInput _bone = _number(
    'bone_mass_kg',
    HealthQuantity.mass,
  );
  final List<HealthNumberInput> _inputs = [];
  bool _showsComposition = false;

  bool get _isWeight => _controller.metric == HealthMetric.weight;

  HealthNumberInput _number(String name, HealthQuantity quantity) {
    final input = HealthNumberInput(name, quantity, context.healthValues);
    _inputs.add(input);
    return input;
  }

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

  /// Fills in the user's entry of the day.
  void _takeOver() {
    if (!mounted || !_controller.isLoaded) return;
    switch (_controller.ownEntry) {
      case final StepsRecord own:
        _steps.update(own.steps?.toDouble());
      case final WeightRecord own:
        _weight.update(own.kilograms);
        _bodyFat.update(own.bodyFatPercent);
        _bodyWater.update(own.bodyWaterPercent);
        _muscle.update(own.muscleMassKg);
        _bone.update(own.boneMassKg);
        _showsComposition |=
            own.bodyFatPercent != null ||
            own.bodyWaterPercent != null ||
            own.muscleMassKg != null ||
            own.boneMassKg != null;
      default:
        for (final input in _inputs) {
          input.update(null);
        }
    }
  }

  @override
  void dispose() {
    for (final input in _inputs) {
      input.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => HealthDayForm(
        controller: _controller,
        values: () => changedHealthValues(_inputs),
        fields: [
          if (_isWeight)
            HealthNumberField(
              input: _weight,
              label: l10n.healthMetricWeight,
              lowest: 1,
              highest: _heaviest,
              isRequired: true,
              autofocus: true,
            )
          else
            HealthNumberField(
              input: _steps,
              label: l10n.healthMetricSteps,
              lowest: 0,
              highest: _mostSteps,
              isRequired: true,
              autofocus: true,
            ),
        ],
        moreFields: [
          if (_isWeight)
            HealthOptionalFields(
              label: l10n.healthAddComposition,
              isOpen: _showsComposition,
              onOpen: () => setState(() => _showsComposition = true),
              children: [
                for (final (input, label) in [
                  (_bodyFat, l10n.healthBodyFat),
                  (_bodyWater, l10n.healthBodyWater),
                ])
                  HealthNumberField(
                    input: input,
                    label: label,
                    lowest: 0,
                    highest: 100,
                  ),
                for (final (input, label) in [
                  (_muscle, l10n.healthMuscleMass),
                  (_bone, l10n.healthBoneMass),
                ])
                  HealthNumberField(
                    input: input,
                    label: label,
                    lowest: 0,
                    highest: _heaviest,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
