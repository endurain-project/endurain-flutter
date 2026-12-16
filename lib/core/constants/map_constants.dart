import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/theme/app_theme_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Map configuration constants
class MapConstants {
  // Default location (Lisbon, Portugal)
  static const double defaultLatitude = 38.7223;
  static const double defaultLongitude = -9.1393;

  // Zoom levels
  static const double defaultZoom = 13.0;
  static const double initialLoadZoom = 15.0;
  static const double minZoom = 3.0;
  static const double maxZoom = 18.0;

  // User agent
  static const String userAgent = 'com.endurain.endurain';

  // Default tile server URL
  static const String defaultTileServerUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
}

/// Location marker visual constants
class LocationMarkerConstants {
  // Marker dimensions
  static const double markerSize = 40.0;
  static const double borderWidth = 3.0;

  // Directional cone dimensions (relative to radius)
  static const double coneWidthMultiplier = 2.5;
  static const double coneHeightMultiplier = 4.5;
  static const double coneArcRadiusMultiplier = 5.0;

  // Colors
  static const Color activityBlue = AppThemeTokens.primarySeed;
  static const double coneOpacity = 0.3;

  // Floating map controls
  static const double buttonSize = 56.0;
  static const double buttonOuterPadding = 16.0;
}

/// Activity route visual constants
class ActivityRouteConstants {
  static const double strokeWidth = 5.0;
}

/// Attribution shown for the default OpenStreetMap tile source.
class MapAttributionConstants {
  /// Proper-noun legal text required by the OSM tile usage policy; it is not
  /// localized.
  static const String openStreetMapText = '© OpenStreetMap contributors';

  /// Height of the credit's tap target, reaching up from the map's
  /// bottom-left corner.
  static const double height = kMinInteractiveDimension;

  /// Height of the credit's visible chip, flush with the map's bottom edge;
  /// its text scales down to fit.
  static const double chipHeight = 20;

  /// How far controls floating over the map rise above their usual
  /// [LocationMarkerConstants.buttonOuterPadding] margin, so they end
  /// [UIConstants.paddingCompact] above the chip. They cover the upper part
  /// of the credit's tap target, never the chip.
  static const double controlsLift =
      chipHeight +
      UIConstants.paddingCompact -
      LocationMarkerConstants.buttonOuterPadding;

  /// Where the OpenStreetMap attribution links to.
  static final Uri openStreetMapCopyright = Uri.parse(
    'https://www.openstreetmap.org/copyright',
  );
}
