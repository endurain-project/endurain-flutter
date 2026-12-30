import 'package:endurain/core/utils/health_value_formatter.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// What the user types into a form, beside what the server has.
///
/// Only what the user changed is sent, so a value they did not touch is never
/// rounded to what the field shows.
abstract class HealthInput {
  HealthInput(this.name);

  /// The server's name of the value.
  final String name;

  /// Whether the user made it differ from what the server has.
  bool get isChanged;

  /// What was typed, in the server's unit; `null` when that is nothing.
  Object? get value;

  void dispose();
}

/// The values of [inputs] that the user changed, by the server's names.
Map<String, Object?> changedHealthValues(Iterable<HealthInput> inputs) => {
  for (final input in inputs)
    if (input.isChanged) input.name: input.value,
};

/// What a number counts, which decides its unit and how it is typed.
enum HealthQuantity {
  count,
  percent,
  heartRate,
  mass,
  volume;

  /// Whether the server takes whole numbers only.
  bool get isWhole =>
      this == HealthQuantity.count || this == HealthQuantity.heartRate;
}

/// A number, typed in the user's unit.
class HealthNumberInput extends HealthInput {
  HealthNumberInput(super.name, this.quantity, this._values);

  final HealthQuantity quantity;
  final HealthValueFormatter _values;
  final TextEditingController controller = TextEditingController();
  String _stored = '';

  /// Takes over what the server has. What the user typed stays.
  void update(double? stored) {
    final keepsTyped = isChanged;
    _stored = stored == null ? '' : _values.editable(_shown(stored));
    if (!keepsTyped) controller.text = _stored;
  }

  /// Fills in [number], in the server's unit, for the user.
  void fill(double number) =>
      controller.text = _values.editable(_shown(number));

  @override
  bool get isChanged => controller.text.trim() != _stored;

  /// What was typed in the server's unit, or `null` when it is no number.
  double? get number {
    final typed = _values.parse(controller.text);
    return switch (quantity) {
      _ when typed == null => null,
      HealthQuantity.mass => _values.kilograms(typed),
      HealthQuantity.volume => _values.milliliters(typed),
      _ => typed,
    };
  }

  @override
  Object? get value => quantity.isWhole ? number?.round() : number;

  /// [label] with the unit the number is typed in.
  String labelWithUnit(AppLocalizations l10n, String label) => switch (_unit) {
    final unit? => l10n.healthFieldUnit(label, unit),
    null => label,
  };

  /// [value], in the server's unit, as the user would type it.
  String bound(double value) => quantity.isWhole
      ? _values.integer(value.round())
      : _values.editable(_shown(value));

  double _shown(double value) => switch (quantity) {
    HealthQuantity.mass => _values.massNumber(value),
    HealthQuantity.volume => _values.volumeNumber(value),
    _ => value,
  };

  String? get _unit => switch (quantity) {
    HealthQuantity.count => null,
    HealthQuantity.percent => '%',
    HealthQuantity.heartRate => _values.heartRateUnit,
    HealthQuantity.mass => _values.massUnit,
    HealthQuantity.volume => _values.volumeUnit,
  };

  @override
  void dispose() => controller.dispose();
}

/// A length of time, typed in hours and minutes.
class HealthDurationInput extends HealthInput {
  HealthDurationInput(super.name);

  final TextEditingController hours = TextEditingController();
  final TextEditingController minutes = TextEditingController();
  int? _storedSeconds;

  /// Takes over what the server has. What the user typed stays.
  void update(int? storedSeconds) {
    final keepsTyped = isChanged;
    _storedSeconds = storedSeconds;
    if (!keepsTyped) _show(_storedMinutes);
  }

  /// Fills in [seconds] for the user.
  void fill(int? seconds) =>
      _show(seconds == null ? null : seconds ~/ Duration.secondsPerMinute);

  void _show(int? total) {
    hours.text = total == null ? '' : '${total ~/ Duration.minutesPerHour}';
    minutes.text = total == null ? '' : '${total % Duration.minutesPerHour}';
  }

  int? get _minutes {
    final hours = int.tryParse(this.hours.text);
    final minutes = int.tryParse(this.minutes.text);
    if (hours == null && minutes == null) return null;
    return (hours ?? 0) * Duration.minutesPerHour + (minutes ?? 0);
  }

  int? get _storedMinutes => switch (_storedSeconds) {
    final seconds? => (seconds / Duration.secondsPerMinute).round(),
    null => null,
  };

  @override
  bool get isChanged => _minutes != _storedMinutes;

  /// The length in seconds the server will have once the changes are saved.
  int? get savedSeconds => isChanged ? value : _storedSeconds;

  /// The length in seconds.
  @override
  int? get value => switch (_minutes) {
    final minutes? => minutes * Duration.secondsPerMinute,
    null => null,
  };

  @override
  void dispose() {
    hours.dispose();
    minutes.dispose();
  }
}

/// A text of any length up to [maxLength].
class HealthNotesInput extends HealthInput {
  HealthNotesInput(super.name);

  /// The most the server takes.
  static const int maxLength = 500;

  final TextEditingController controller = TextEditingController();
  String _stored = '';

  /// Takes over what the server has. What the user typed stays.
  void update(String? stored) {
    final keepsTyped = isChanged;
    _stored = stored ?? '';
    if (!keepsTyped) controller.text = _stored;
  }

  @override
  bool get isChanged => controller.text.trim() != _stored.trim();

  @override
  String? get value {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  @override
  void dispose() => controller.dispose();
}

/// Something picked from a list or a calendar.
class HealthPickedInput<T> extends HealthInput {
  HealthPickedInput(super.name, this._encode, {this.picked});

  /// Writes a value as the server takes it.
  final Object Function(T value) _encode;

  /// What is picked now, or `null` for nothing.
  T? picked;
  T? _stored;

  /// Takes over what the server has. What the user picked stays.
  void update(T? stored) {
    final keepsPicked = isChanged;
    _stored = stored;
    if (!keepsPicked) picked = stored;
  }

  @override
  bool get isChanged => picked != _stored;

  @override
  Object? get value => switch (picked) {
    final picked? => _encode(picked),
    null => null,
  };

  @override
  void dispose() {}
}
