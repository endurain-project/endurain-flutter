import 'package:material_ui/material_ui.dart';

/// Raw design tokens for the Endurain brand & UX guidelines.
///
/// This is the single source of truth for brand colors, radii and border
/// widths. Never hardcode hex values in widgets — reference these tokens or,
/// preferably, the resolved `Theme.of(context)` roles and the `BrandColors`
/// theme extension.
class AppThemeTokens {
  const AppThemeTokens._();

  // --- Brand: teal -------------------------------------------------------
  static const brandLight = Color(0xFFE1F5EE);
  static const brand = Color(0xFF1D9E75);
  static const brandMid = Color(0xFF0F6E56);
  static const brandDark = Color(0xFF085041);
  static const brandDarkForeground = Color(0xFF5DCAA5);
  static const brandDarkSurface = Color(0xFF04342C);

  /// Seed used to derive the harmonious Material color scheme.
  static const primarySeed = brand;

  // --- Semantic accents (identical in light & dark) ----------------------
  static const effort = Color(0xFFEF9F27);
  static const hr = Color(0xFFE24B4A);
  static const info = Color(0xFF378ADD);
  static const goal = Color(0xFF639922);

  // --- Sleep stages, light and dark --------------------------------------
  // Too alike to tell apart by color alone: always beside the stage's name.
  static const sleepAwakeLight = Color(0xFF9CA3AF);
  static const sleepRemLight = Color(0xFF60A5FA);
  static const sleepLightLight = Color(0xFF2563EB);
  static const sleepDeepLight = Color(0xFF1E40AF);
  static const sleepAwakeDark = Color(0xFFA1A1AA);
  static const sleepRemDark = Color(0xFF93C5FD);
  static const sleepLightDark = Color(0xFF3B82F6);
  static const sleepDeepDark = Color(0xFF2563EB);

  // --- Neutrals (light) --------------------------------------------------
  static const lightBackground = Color(0xFFF1EFE8);
  static const lightCard = Color(0xFFFFFFFF);
  static const ink = Color(0xFF2C2C2A);

  // --- Neutrals (dark) ---------------------------------------------------
  static const darkBackground = Color(0xFF18181B);
  static const darkCard = Color(0xFF27272A);
  static const darkForeground = Color(0xFFF4F4F5);
  static const darkMutedForeground = Color(0xFFA1A1AA);

  // --- Destructive -------------------------------------------------------
  static const destructive = hr;

  // --- Hairline borders (no shadows on cards) ----------------------------
  static const hairlineLight = Color(0x14000000); // rgba(0,0,0,0.08)
  static const hairlineDark = Color(0x14FFFFFF); // rgba(255,255,255,0.08)

  // --- Activity-tinted text (reused as the error / muted-variant colors) ---
  static const activityRunningText = Color(0xFFB42318);
  static const activityOtherText = Color(0xFF5F5E5A);

  // --- Radii -------------------------------------------------------------
  static const double radiusCard = 12.0;
  static const double radiusInput = 8.0;

  // --- Borders -----------------------------------------------------------
  static const double focusedBorderWidth = 2.0;
  static const double hairlineWidth = 1.0;

  // --- Typography roles (shared by Material & Cupertino) -----------------
  static const double fontSizeDisplay = 44.0;
  static const double fontSizePageTitle = 26.0;
  static const double fontSizeCardHeading = 22.0;
  static const double fontSizeSection = 18.0;
  static const double fontSizeItem = 15.0;
  static const double fontSizeBody = 14.0;
  static const double fontSizeHint = 13.0;
  static const double fontSizeCaption = 11.0;
}
