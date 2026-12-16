import 'package:endurain/core/constants/map_constants.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/services/platform/url_launcher_service.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

/// The attribution text for a tile source: the configured [attribution] when
/// the source is not the default one, otherwise the OpenStreetMap credit. A
/// custom source with no known attribution falls back to its host name so the
/// credit is never blank.
@visibleForTesting
String resolveTileAttribution({
  required String tileServerUrl,
  String? attribution,
}) {
  final custom = attribution?.trim();
  if (custom != null && custom.isNotEmpty) {
    return custom;
  }
  if (tileServerUrl == MapConstants.defaultTileServerUrl) {
    return MapAttributionConstants.openStreetMapText;
  }
  final host = Uri.tryParse(tileServerUrl.replaceAll(RegExp(r'[{}]'), ''))
      ?.host;
  return host == null || host.isEmpty
      ? MapAttributionConstants.openStreetMapText
      : '© $host';
}

/// The layers every Endurain map starts with: the raster tile layer for
/// [tileServerUrl] and a credit for the tile source.
///
/// Shared by the live map and the activity route preview so the tile setup
/// and its legally required attribution cannot drift apart. Place the result
/// first among `FlutterMap.children` (spread it); the credit is anchored to
/// the bottom-left so it clears the map's floating action button, and is
/// [MapAttributionConstants.height] tall.
///
/// The default OpenStreetMap source links to the OSM copyright page through
/// [urlLauncher]; a custom source shows [attribution] (from the server
/// settings) as plain text.
List<Widget> buildMapTileLayers({
  required String tileServerUrl,
  String? attribution,
  UrlLauncherService urlLauncher = const UrlLauncherService(),
}) {
  final text = resolveTileAttribution(
    tileServerUrl: tileServerUrl,
    attribution: attribution,
  );
  return [
    TileLayer(
      urlTemplate: tileServerUrl,
      userAgentPackageName: MapConstants.userAgent,
    ),
    _TileAttribution(
      text: text,
      onTap: text == MapAttributionConstants.openStreetMapText
          ? () => urlLauncher.launchExternalApplication(
              MapAttributionConstants.openStreetMapCopyright,
            )
          : null,
    ),
  ];
}

/// The tile credit, always visible, in a box of the fixed
/// [MapAttributionConstants.height] so a screen floating controls over the
/// map can keep that strip free. The text stays on one line and scales down
/// rather than overflow the box or be cut off. It uses the theme's surface
/// colours so it reads in light and dark mode. A linked credit is an
/// [InkWell], so keyboard focus reaches it and Enter or Space opens it, with
/// the 48 dp tap target accessibility asks for.
class _TileAttribution extends StatelessWidget {
  const _TileAttribution({required this.text, required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Align(
      alignment: Alignment.bottomLeft,
      child: SizedBox(
        key: const ValueKey('mapTileCredit'),
        height: MapAttributionConstants.height,
        child: ColoredBox(
          color: colors.surface,
          child: DefaultTextStyle.merge(
            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurface),
            // A node of its own, so the credit does not merge into the map's
            // label.
            child: Semantics(
              container: true,
              child: onTap == null ? _label(Text(text)) : _link(colors),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(Widget text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: UIConstants.paddingCompact),
    child: Center(
      widthFactor: 1,
      child: FittedBox(fit: BoxFit.scaleDown, child: text),
    ),
  );

  /// The Cupertino map screen has no Material ancestor, which the [InkWell]
  /// needs for its ink.
  Widget _link(ColorScheme colors) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: kMinInteractiveDimension),
        child: _label(
          Text(
            text,
            style: TextStyle(
              decoration: TextDecoration.underline,
              decorationColor: colors.onSurface,
            ),
          ),
        ),
      ),
    ),
  );
}
