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
/// the bottom-left so it clears the map's floating action button.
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

/// The tile credit, always visible: a translucent chip of the fixed
/// [MapAttributionConstants.chipHeight], flush with the map's bottom-left
/// corner; controls floating over the map rise by
/// [MapAttributionConstants.controlsLift] to clear it. The text stays on one
/// line and scales down rather than overflow or be cut off; the chip uses the
/// theme's surface colours so it reads in light and dark mode. A linked
/// credit is a [TextButton], so keyboard focus reaches it and Enter or Space
/// opens it; its tap target reaches [MapAttributionConstants.height] up from
/// the chip, the 48 dp accessibility asks for, while only the chip is drawn.
class _TileAttribution extends StatelessWidget {
  const _TileAttribution({required this.text, required this.onTap});

  static const _chipVerticalPadding = 2.0;
  static const _chipPadding = EdgeInsets.symmetric(
    horizontal: UIConstants.paddingCompact,
    vertical: _chipVerticalPadding,
  );
  static const _chipOpacity = 0.85;

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final chipColor = colors.surface.withValues(alpha: _chipOpacity);
    final textStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurface,
    );
    return Align(
      alignment: Alignment.bottomLeft,
      child: SizedBox(
        key: const ValueKey('mapTileCredit'),
        height: MapAttributionConstants.height,
        child: Align(
          alignment: Alignment.bottomLeft,
          widthFactor: 1,
          // A node of its own, so the credit does not merge into the map's
          // label.
          child: Semantics(
            container: true,
            child: onTap == null
                ? _chip(chipColor, textStyle)
                : _link(chipColor, textStyle, colors.onSurface),
          ),
        ),
      ),
    );
  }

  /// Fixed in height, so large text scales down instead of growing the chip
  /// towards the controls above it.
  Widget _chip(Color chipColor, TextStyle? style) => DecoratedBox(
    key: const ValueKey('mapTileCreditChip'),
    decoration: ShapeDecoration(color: chipColor, shape: const _ChipBorder()),
    child: Padding(
      padding: _chipPadding,
      child: SizedBox(
        height: MapAttributionConstants.chipHeight - 2 * _chipVerticalPadding,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(text, style: style),
        ),
      ),
    ),
  );

  /// The button brings its own [Material], which the Cupertino map screen
  /// has no ancestor of. It spans the full tap target with the chip at its
  /// bottom; its shape is the chip's, so press and focus ink stay on the
  /// chip.
  Widget _link(Color chipColor, TextStyle? style, Color foreground) =>
      TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: foreground,
          shape: const _ChipBorder(),
          padding: EdgeInsets.zero,
          minimumSize: const Size(
            kMinInteractiveDimension,
            MapAttributionConstants.height,
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: Alignment.bottomLeft,
        ),
        child: _chip(
          chipColor,
          style?.copyWith(
            decoration: TextDecoration.underline,
            decorationColor: foreground,
          ),
        ),
      );
}

/// The chip's outline: the bottom [MapAttributionConstants.chipHeight] of
/// the box, square where it meets the map's edges and rounded at its free
/// top-right corner.
class _ChipBorder extends OutlinedBorder {
  const _ChipBorder({super.side});

  static const _cornerRadius = Radius.circular(UIConstants.paddingCompact);

  Path _path(Rect rect) => Path()
    ..addRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(
          rect.left,
          rect.bottom - MapAttributionConstants.chipHeight,
          rect.right,
          rect.bottom,
        ),
        topRight: _cornerRadius,
      ),
    );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  /// The chip has no outline to paint.
  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  OutlinedBorder copyWith({BorderSide? side}) =>
      _ChipBorder(side: side ?? this.side);
}
