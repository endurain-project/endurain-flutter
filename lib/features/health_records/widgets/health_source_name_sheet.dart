import 'package:endurain/features/health_records/models/health_data_source.dart';
import 'package:endurain/features/health_records/widgets/health_form_sheet.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Gives an app or an API key the user's own name for it.
class HealthSourceNameSheet extends StatefulWidget {
  const HealthSourceNameSheet({
    super.key,
    required this.source,
    required this.onRename,
  });

  final HealthDataSource source;

  /// Saves the name; an empty one gives the source its own back.
  final Future<void> Function(String name) onRename;

  @override
  State<HealthSourceNameSheet> createState() => _HealthSourceNameSheetState();
}

class _HealthSourceNameSheetState extends State<HealthSourceNameSheet> {
  static const int _longest = 100;

  late final TextEditingController _name = TextEditingController(
    text: widget.source.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return HealthFormSheet(
      title: l10n.healthRenameSource,
      onSave: () => widget.onRename(_name.text),
      children: [
        AdaptiveTextFormField(
          label: l10n.healthSourceName,
          controller: _name,
          autofocus: true,
          helper: l10n.healthSourceNameHint,
          inputFormatters: [LengthLimitingTextInputFormatter(_longest)],
        ),
      ],
    );
  }
}
