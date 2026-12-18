import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/identity_provider.dart';
import 'package:endurain/features/auth/widgets/sso_provider_icon.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// A sign-in button for each of the server's single sign-on [providers],
/// under an "or" divider when the server also takes a username and password
/// ([showDivider]).
class SsoProviderButtons extends StatelessWidget {
  const SsoProviderButtons({
    super.key,
    required this.providers,
    required this.showDivider,
    required this.uploadedIconUrl,
    required this.onSelected,
  });

  final List<IdentityProvider> providers;
  final bool showDivider;

  /// Where the server serves the icon an administrator uploaded for a
  /// provider, or `null` when it has none.
  final Uri? Function(IdentityProvider provider) uploadedIconUrl;
  final void Function(IdentityProvider provider) onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDivider) ...[
          const SizedBox(height: UIConstants.paddingLarge),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: UIConstants.paddingStandard,
                ),
                child: Text(l10n.ssoOrDivider),
              ),
              const Expanded(child: Divider()),
            ],
          ),
        ],
        const SizedBox(height: UIConstants.paddingStandard),
        for (final provider in providers) ...[
          AdaptiveButton(
            label: l10n.ssoSignInWith(provider.name),
            icon: SsoProviderIcon(
              provider: provider,
              uploadedIconUrl: uploadedIconUrl(provider),
            ),
            onPressed: () => onSelected(provider),
            expand: true,
          ),
          const SizedBox(height: UIConstants.paddingMedium),
        ],
      ],
    );
  }
}
