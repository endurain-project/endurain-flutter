import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/models/identity_provider.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The icon on a single sign-on provider's button: the bundled logo its icon
/// key names, else the icon an administrator uploaded, else a person.
class SsoProviderIcon extends StatelessWidget {
  const SsoProviderIcon({
    super.key,
    required this.provider,
    this.uploadedIconUrl,
  });

  final IdentityProvider provider;

  /// Where the server serves the uploaded icon. Endurain v0.21 has a public
  /// route for it; [IdentityProvider.icon] holds only a built-in key.
  final Uri? uploadedIconUrl;

  static const double _size = 24;

  /// Declared in `pubspec.yaml`, so loading one of these cannot fail.
  static const List<String> _bundledIcons = [
    'authelia',
    'authentik',
    'casdoor',
    'keycloak',
    'pocketid',
  ];

  @override
  Widget build(BuildContext context) {
    final key = provider.icon?.toLowerCase();
    if (_bundledIcons.contains(key)) {
      return SvgPicture.asset(
        'assets/sso/$key.svg',
        width: _size,
        height: _size,
        fit: BoxFit.contain,
      );
    }

    const fallback = AdaptiveIcon(
      materialIcon: Icons.person_outline,
      cupertinoIcon: CupertinoIcons.person_circle,
      size: _size,
    );
    final url = uploadedIconUrl;
    if (url == null) {
      return fallback;
    }
    return Image.network(
      url.toString(),
      width: _size,
      height: _size,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}
