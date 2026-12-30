import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/error_localizations.dart';
import 'package:endurain/features/health_records/widgets/health_message.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// Shown while there are no values yet: the wait for them, or why they could
/// not be read.
class HealthLoadState extends StatelessWidget {
  const HealthLoadState({
    super.key,
    required this.error,
    required this.onRetry,
  });

  /// `null` while loading.
  final AppException? error;

  /// Tries again after [error].
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    if (error == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(UIConstants.paddingXLarge),
          child: AdaptiveLoadingIndicator(),
        ),
      );
    }
    final l10n = AppLocalizations.of(context)!;
    return HealthMessage(
      icon: const AdaptiveIcon(
        materialIcon: Icons.cloud_off,
        cupertinoIcon: CupertinoIcons.wifi_slash,
      ),
      title: l10n.healthLoadFailedTitle,
      message: localizedErrorMessage(error, l10n),
      actions: [
        AdaptiveButton(label: l10n.tryAgain, onPressed: onRetry, expand: true),
      ],
    );
  }
}

/// Above values that are still shown after refreshing them failed.
class HealthRefreshNotice extends StatelessWidget {
  const HealthRefreshNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: UIConstants.paddingMedium),
        child: Row(
          children: [
            AdaptiveIcon(
              materialIcon: Icons.cloud_off,
              cupertinoIcon: CupertinoIcons.wifi_slash,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: UIConstants.paddingCompact),
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.healthRefreshFailed,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
