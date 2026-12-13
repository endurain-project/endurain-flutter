import 'package:endurain/core/constants/map_constants.dart';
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
/// [tileServerUrl] and an [ExpandableAttributionLayer] crediting the tile
/// source.
///
/// Shared by the live map and the activity route preview so the tile setup
/// and its legally required attribution cannot drift apart. Place the result
/// first among `FlutterMap.children` (spread it); the attribution is anchored
/// to the bottom-left so it clears the map's floating action button.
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

/// The tile credit, collapsed to an info button until tapped. It uses the
/// theme's surface colours so it reads in light and dark mode, and the
/// button keeps the 48 dp tap target accessibility asks for.
class _TileAttribution extends StatelessWidget {
  const _TileAttribution({required this.text, required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExpandableAttributionLayer(
      alignment: Alignment.bottomLeft,
      initialExpansionDuration: Duration.zero,
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      // The layer fills the button circle with the foreground colour while
      // expanded, so the icon switches to the surface colour to stay visible.
      customButtonIconBuilder: (context, isExpanded) => SizedBox.square(
        dimension: 40,
        child: Icon(
          isExpanded ? Icons.cancel_outlined : Icons.info_outline,
          color: isExpanded ? colors.surface : colors.onSurface,
        ),
      ),
      customButtonTooltipBuilder: (context, child, isExpanded) =>
          Tooltip(message: text, child: child),
      expandedBuilder: (context) => onTap == null
          ? Text(text)
          : GestureDetector(
              onTap: onTap,
              child: Text(
                text,
                style: const TextStyle(decoration: TextDecoration.underline),
              ),
            ),
    );
  }
}
