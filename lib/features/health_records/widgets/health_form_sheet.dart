import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// The frame of every sheet the user logs or sets something with: its fields,
/// the button that saves them, and the one that deletes an entry there is.
///
/// It closes once the server has what was saved, and stays open with
/// everything typed when that fails.
class HealthFormSheet extends StatefulWidget {
  const HealthFormSheet({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.saveLabel,
    this.note,
    this.onDelete,
  });

  final String title;
  final List<Widget> children;

  /// Sends the fields, which are valid by then. `null` while there is nothing
  /// to save.
  final Future<void> Function()? onSave;

  /// "Save" without one.
  final String? saveLabel;

  /// Said above the save button.
  final String? note;

  /// Deletes the entry; `null` for a new one.
  final Future<void> Function()? onDelete;

  @override
  State<HealthFormSheet> createState() => _HealthFormSheetState();
}

class _HealthFormSheetState extends State<HealthFormSheet> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  bool _isBusy = false;

  Future<void> _save(Future<void> Function() save) async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await _run(save);
  }

  Future<void> _delete(Future<void> Function() delete) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await DialogUtils.showConfirmDialog(
      context,
      title: l10n.healthDeleteTitle,
      message: l10n.healthDeleteMessage,
      confirmText: l10n.healthDelete,
      isDestructive: true,
    );
    if (confirmed && mounted) await _run(delete);
  }

  Future<void> _run(Future<void> Function() send) async {
    setState(() => _isBusy = true);
    AppException? failure;
    try {
      await send();
    } on AppException catch (error) {
      failure = error;
    }
    if (!mounted) return;
    if (failure == null) {
      Navigator.pop(context);
      return;
    }
    setState(() => _isBusy = false);
    await DialogUtils.showErrorDialog(context, failure);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onSave = widget.onSave;
    final onDelete = widget.onDelete;
    return PopScope(
      // What is on its way cannot be taken back.
      canPop: !_isBusy,
      child: AdaptiveSheet(
        title: widget.title,
        closeLabel: l10n.cancel,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              UIConstants.paddingStandard,
              UIConstants.paddingCompact,
              UIConstants.paddingStandard,
              UIConstants.paddingStandard,
            ),
            child: AbsorbPointer(
              absorbing: _isBusy,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UIConstants.paddingStandard,
                children: [
                  ...widget.children,
                  if (widget.note case final note?)
                    Text(note, style: Theme.of(context).textTheme.bodySmall),
                  AdaptiveButton(
                    label: widget.saveLabel ?? l10n.save,
                    expand: true,
                    onPressed: onSave == null || _isBusy
                        ? null
                        : () => _save(onSave),
                  ),
                  if (onDelete != null)
                    AdaptiveButton(
                      label: l10n.healthDeleteEntry,
                      variant: AdaptiveButtonVariant.secondary,
                      destructive: true,
                      expand: true,
                      onPressed: _isBusy ? null : () => _delete(onDelete),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A sheet that has nothing to show yet: the wait, or why it failed.
class HealthLoadingSheet extends StatelessWidget {
  const HealthLoadingSheet({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;

  /// A `HealthLoadState`.
  final Widget child;

  @override
  Widget build(BuildContext context) => AdaptiveSheet(
    title: title,
    closeLabel: AppLocalizations.of(context)!.cancel,
    child: SingleChildScrollView(child: child),
  );
}
