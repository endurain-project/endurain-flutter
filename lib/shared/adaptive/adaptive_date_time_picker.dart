import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/shared/adaptive/adaptive_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for a day from [first] to [last]. Resolves to its midnight, or to
/// `null` when dismissed.
Future<DateTime?> showAdaptiveDatePicker({
  required BuildContext context,
  required String title,
  required DateTime initial,
  required DateTime first,
  required DateTime last,
  required String cancelLabel,
  required String confirmLabel,
}) {
  final start = _within(initial, first, last);
  if (!PlatformUtils.isApplePlatform) {
    return showDatePicker(
      context: context,
      initialDate: start,
      firstDate: first,
      lastDate: last,
      helpText: title,
      cancelText: cancelLabel,
      confirmText: confirmLabel,
    );
  }
  return _showWheels(
    context: context,
    mode: CupertinoDatePickerMode.date,
    title: title,
    initial: start,
    first: first,
    last: last,
    cancelLabel: cancelLabel,
    confirmLabel: confirmLabel,
  ).then(
    (picked) =>
        picked == null ? null : DateTime(picked.year, picked.month, picked.day),
  );
}

/// Asks for a day and a time from [first] to [last], to the minute. A time
/// outside of them becomes the nearest one inside. Resolves to [initial], with
/// its seconds, when its minute is picked, and to `null` when dismissed.
Future<DateTime?> showAdaptiveDateTimePicker({
  required BuildContext context,
  required String title,
  required DateTime initial,
  required DateTime first,
  required DateTime last,
  required String cancelLabel,
  required String confirmLabel,
}) async {
  if (PlatformUtils.isApplePlatform) {
    return _showWheels(
      context: context,
      mode: CupertinoDatePickerMode.dateAndTime,
      title: title,
      initial: _within(initial, first, last),
      first: first,
      last: last,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
    );
  }
  final day = await showAdaptiveDatePicker(
    context: context,
    title: title,
    initial: initial,
    first: first,
    last: last,
    cancelLabel: cancelLabel,
    confirmLabel: confirmLabel,
  );
  if (day == null || !context.mounted) return null;
  final time = await showAdaptiveTimePicker(
    context: context,
    title: title,
    initial: TimeOfDay.fromDateTime(initial),
    cancelLabel: cancelLabel,
    confirmLabel: confirmLabel,
  );
  if (time == null) return null;
  final picked = DateTime(day.year, day.month, day.day, time.hour, time.minute);
  final sinceMinute = initial.difference(picked);
  final isInitial =
      !sinceMinute.isNegative && sinceMinute < const Duration(minutes: 1);
  return _within(isInitial ? initial : picked, first, last);
}

/// Asks for a time of day. Resolves to `null` when dismissed.
Future<TimeOfDay?> showAdaptiveTimePicker({
  required BuildContext context,
  required String title,
  required TimeOfDay initial,
  required String cancelLabel,
  required String confirmLabel,
}) async {
  if (!PlatformUtils.isApplePlatform) {
    return showTimePicker(
      context: context,
      initialTime: initial,
      helpText: title,
      cancelText: cancelLabel,
      confirmText: confirmLabel,
    );
  }
  final picked = await _showWheels(
    context: context,
    mode: CupertinoDatePickerMode.time,
    title: title,
    // Any day will do that has every time of day in every time zone.
    initial: DateTime(2000, 1, 15, initial.hour, initial.minute),
    cancelLabel: cancelLabel,
    confirmLabel: confirmLabel,
  );
  return picked == null ? null : TimeOfDay.fromDateTime(picked);
}

DateTime _within(DateTime value, DateTime first, DateTime last) =>
    value.isBefore(first)
    ? first
    : value.isAfter(last)
    ? last
    : value;

Future<DateTime?> _showWheels({
  required BuildContext context,
  required CupertinoDatePickerMode mode,
  required String title,
  required DateTime initial,
  required String cancelLabel,
  required String confirmLabel,
  DateTime? first,
  DateTime? last,
}) => showAdaptiveSheet<DateTime>(
  context: context,
  builder: (_) => _WheelsSheet(
    mode: mode,
    title: title,
    initial: initial,
    first: first,
    last: last,
    cancelLabel: cancelLabel,
    confirmLabel: confirmLabel,
  ),
);

/// The wheels of an Apple date picker, with a button that takes them.
class _WheelsSheet extends StatefulWidget {
  const _WheelsSheet({
    required this.mode,
    required this.title,
    required this.initial,
    required this.first,
    required this.last,
    required this.cancelLabel,
    required this.confirmLabel,
  });

  final CupertinoDatePickerMode mode;
  final String title;
  final DateTime initial;
  final DateTime? first;
  final DateTime? last;
  final String cancelLabel;
  final String confirmLabel;

  @override
  State<_WheelsSheet> createState() => _WheelsSheetState();
}

class _WheelsSheetState extends State<_WheelsSheet> {
  static const double _wheelsHeight = 216;

  late DateTime _picked = widget.initial;

  @override
  Widget build(BuildContext context) {
    return AdaptiveSheet(
      title: widget.title,
      closeLabel: widget.cancelLabel,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: _wheelsHeight,
              child: CupertinoDatePicker(
                mode: widget.mode,
                initialDateTime: widget.initial,
                minimumDate: widget.first,
                maximumDate: widget.last,
                use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
                onDateTimeChanged: (value) => _picked = value,
              ),
            ),
            CupertinoButton(
              onPressed: () => Navigator.pop(context, _picked),
              child: Text(widget.confirmLabel),
            ),
          ],
        ),
      ),
    );
  }
}
