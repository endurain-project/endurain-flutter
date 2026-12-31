import 'package:material_ui/material_ui.dart';

/// A value with its unit in small letters: **70.4** kg.
///
/// A value of several parts, such as `7 h 28 min`, keeps one size.
class HealthValueText extends StatelessWidget {
  const HealthValueText(this.value, {super.key, this.style});

  final String value;

  /// The style of the number; the one of a card's value by default.
  final TextStyle? style;

  /// A number, then a unit without another number in it.
  static final RegExp _numberAndUnit = RegExp(
    r'^([^\p{L}°/]*\d)([^\d]+)$',
    unicode: true,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final numberStyle = style ?? theme.titleLarge;
    final match = _numberAndUnit.firstMatch(value);
    return Text.rich(
      TextSpan(
        style: numberStyle,
        children: match == null
            ? [TextSpan(text: value)]
            : [
                TextSpan(text: match.group(1)),
                TextSpan(text: match.group(2), style: theme.bodyMedium),
              ],
      ),
    );
  }
}
