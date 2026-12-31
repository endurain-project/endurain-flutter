import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/health_records/controllers/health_day_controller.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/widgets/health_day_form.dart';
import 'package:endurain/features/health_records/widgets/health_form_fields.dart';
import 'package:endurain/features/health_records/widgets/health_input.dart';
import 'package:endurain/features/health_records/widgets/health_source_label.dart';
import 'package:endurain/features/health_records/widgets/health_value_text.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

/// Logs water: adds to the day's total, or sets it.
///
/// The server keeps one total per day and source, so what is added goes on top
/// of the total Endurain shows and is saved as the user's own.
class WaterSheet extends StatefulWidget {
  const WaterSheet({super.key, required this.createController});

  final HealthDayController Function() createController;

  @override
  State<WaterSheet> createState() => _WaterSheetState();
}

class _WaterSheetState extends State<WaterSheet> with OwnedControllers {
  /// The most the server takes for a day.
  static const double _mostMilliliters = 20000;

  /// A cup, a glass, a can and a bottle, in the user's unit.
  static const List<double> _metricAmounts = [150, 250, 330, 500];
  static const List<double> _imperialAmounts = [6, 8, 12, 16];

  late final HealthDayController _controller;
  late final HealthNumberInput _typed = HealthNumberInput(
    'amount_ml',
    HealthQuantity.volume,
    context.healthValues,
  );

  /// What was added with the buttons, before the total was typed over.
  double _added = 0;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _controller = registerController(
      null,
      widget.createController,
      onChanged: _fillIn,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  @override
  void dispose() {
    if (_isTyping) _typed.dispose();
    super.dispose();
  }

  /// The day's total before this, in millilitres.
  double get _before => switch (_controller.records.firstOrNull) {
    final WaterRecord record => record.milliliters ?? 0,
    _ => 0,
  };

  bool get _hasTyped => _isTyping && _typed.isChanged;

  double get _total => _hasTyped ? _typed.number ?? 0 : _before + _added;

  void _add(double milliliters) => setState(() {
    if (_hasTyped) {
      _typed.fill(_total + milliliters);
    } else {
      _added += milliliters;
      _fillIn();
    }
  });

  void _startTyping() => setState(() {
    _isTyping = true;
    _fillIn();
  });

  /// Puts the total in the field. What the user typed there stays, also when
  /// it is for another day than the one they started with.
  void _fillIn() {
    if (!_isTyping || !_controller.isLoaded) return;
    final total = _before + _added;
    _typed.update(total > 0 ? total : null);
  }

  Map<String, Object?> _values() => {'amount_ml': _total};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => HealthDayForm(
        controller: _controller,
        values: _values,
        canSave: _total != _before,
        saveLabel: l10n.healthSaveValue(context.healthValues.water(_total)),
        fields: [
          _headline(context, l10n),
          _amounts(context, l10n),
          if (_isTyping)
            HealthNumberField(
              input: _typed,
              label: l10n.healthWaterTotal,
              lowest: 0,
              highest: _mostMilliliters,
              isRequired: true,
              autofocus: true,
              onChanged: () => setState(() {}),
            )
          else
            AdaptiveListSection(
              children: [
                AdaptiveListTile(
                  title: l10n.healthEnterTotal,
                  onTap: _startTyping,
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _headline(BuildContext context, AppLocalizations l10n) {
    final values = context.healthValues;
    final theme = Theme.of(context).textTheme;
    final used = _controller.records.firstOrNull;
    final before = values.water(_before);
    final source = used == null || used.isOwnEntry
        ? null
        : _controller.source(used.sourceId)?.localizedLabel(l10n);
    return MergeSemantics(
      child: Column(
        children: [
          Semantics(
            liveRegion: true,
            child: HealthValueText(
              values.water(_total),
              style: theme.displaySmall,
            ),
          ),
          if (used != null)
            Text(
              source == null
                  ? l10n.healthWaterOwnNow(before)
                  : l10n.healthWaterNow(before, source),
              textAlign: TextAlign.center,
              style: theme.bodyMedium,
            ),
        ],
      ),
    );
  }

  Widget _amounts(BuildContext context, AppLocalizations l10n) {
    final values = context.healthValues;
    final isImperial = values.system == MeasurementSystem.imperial;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: UIConstants.paddingCompact,
      runSpacing: UIConstants.paddingCompact,
      children: [
        for (final amount in isImperial ? _imperialAmounts : _metricAmounts)
          _amountButton(
            l10n,
            label: values.integer(amount.round()),
            spoken: values.water(values.milliliters(amount)),
            milliliters: values.milliliters(amount),
          ),
      ],
    );
  }

  Widget _amountButton(
    AppLocalizations l10n, {
    required String label,
    required String spoken,
    required double milliliters,
  }) => AdaptiveChip(
    label: l10n.healthAddAmount(label),
    semanticLabel: l10n.healthAddAmount(spoken),
    onPressed: _total + milliliters > _mostMilliliters
        ? null
        : () => _add(milliliters),
  );
}
