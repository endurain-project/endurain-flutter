import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AdaptiveTextFormField extends StatelessWidget {
  const AdaptiveTextFormField({
    super.key,
    required this.label,
    this.placeholder,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onFieldSubmitted,
    this.obscureText = false,
    this.prefixIcon,
    this.suffix,
    this.autofillHints,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofocus = false,
    this.inputFormatters,
    this.maxLines = 1,
    this.helper,
    this.onChanged,
  });

  final String label;
  final String? placeholder;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffix;

  /// Autofill hints (e.g. [AutofillHints.username], [AutofillHints.password])
  /// so password managers such as Bitwarden can recognize and fill this
  /// field. The field should also be wrapped in an [AutofillGroup].
  final Iterable<String>? autofillHints;
  final bool autocorrect;
  final bool enableSuggestions;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;

  /// A line below the field.
  final String? helper;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (PlatformUtils.isApplePlatform) {
      final colorScheme = CupertinoTheme.of(context);
      final labelColor = CupertinoDynamicColor.resolve(
        CupertinoColors.secondaryLabel,
        context,
      );
      final fieldColor = CupertinoDynamicColor.resolve(
        CupertinoColors.secondarySystemGroupedBackground,
        context,
      );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: UIConstants.paddingSmall),
            // The field says it, as its name.
            child: ExcludeSemantics(
              child: Text(
                label.toUpperCase(),
                style: colorScheme.textTheme.textStyle.copyWith(
                  color: labelColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fieldColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Semantics(
                label: label,
                child: CupertinoTextFormFieldRow(
                  controller: controller,
                  placeholder: placeholder,
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  validator: validator,
                  onFieldSubmitted: onFieldSubmitted,
                  obscureText: obscureText,
                  autofillHints: autofillHints,
                  autocorrect: autocorrect,
                  enableSuggestions: enableSuggestions,
                  autofocus: autofocus,
                  inputFormatters: inputFormatters,
                  maxLines: maxLines,
                  onChanged: onChanged,
                  prefix: prefixIcon,
                  padding: const EdgeInsets.symmetric(
                    horizontal: UIConstants.paddingStandard,
                    vertical: UIConstants.paddingMedium,
                  ),
                ),
              ),
            ),
          ),
          if (helper case final helper?)
            Padding(
              padding: const EdgeInsets.only(top: UIConstants.paddingSmall),
              child: Text(
                helper,
                style: colorScheme.textTheme.textStyle.copyWith(
                  color: labelColor,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      );
    }

    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: placeholder,
        helperText: helper,
        helperMaxLines: 3,
        border: const OutlineInputBorder(),
        prefixIcon: prefixIcon,
        suffixIcon: suffix,
      ),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      obscureText: obscureText,
      autofillHints: autofillHints,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      autofocus: autofocus,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      onChanged: onChanged,
    );
  }
}
