import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Picks the scheme (HTTPS or HTTP) of the server address on the login
/// screen: a segmented control on Apple platforms, a dropdown elsewhere.
class ServerProtocolSelector extends StatelessWidget {
  const ServerProtocolSelector({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    if (PlatformUtils.isApplePlatform) {
      return CupertinoFormRow(
        // Large text does not leave room for both on one line; the control then
        // goes below the label instead of cutting "HTTPS" and "HTTP" alike.
        child: OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          overflowSpacing: UIConstants.paddingSmall,
          children: [
            Text(label, style: CupertinoTheme.of(context).textTheme.textStyle),
            CupertinoSlidingSegmentedControl<String>(
              groupValue: value,
              children: const {'https': Text('HTTPS'), 'http': Text('HTTP')},
              onValueChanged: (selected) {
                if (selected != null) {
                  onChanged(selected);
                }
              },
            ),
          ],
        ),
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: const [
        DropdownMenuItem(value: 'https', child: Text('HTTPS')),
        DropdownMenuItem(value: 'http', child: Text('HTTP')),
      ],
      onChanged: (selected) {
        if (selected != null) {
          onChanged(selected);
        }
      },
    );
  }
}
