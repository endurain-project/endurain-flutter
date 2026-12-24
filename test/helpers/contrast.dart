import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// The least contrast WCAG 2.1 allows for an icon or another graphic (1.4.11).
const double minIconContrast = 3;

/// The least contrast WCAG 2.1 allows for normal text (1.4.3).
const double minTextContrast = 4.5;

/// The WCAG contrast ratio of two opaque colors, from 1 to 21.
double contrastRatio(Color a, Color b) {
  final luminances = [a.computeLuminance(), b.computeLuminance()];
  return (luminances.reduce(math.max) + 0.05) /
      (luminances.reduce(math.min) + 0.05);
}

/// The contrast of the [icon] as painted against the primary color of the
/// Cupertino theme around it, which fills the button it is on.
double iconContrastOnPrimary(WidgetTester tester, IconData icon) {
  final finder = find.byIcon(icon);
  final painted = tester.widget<RichText>(
    find.descendant(of: finder, matching: find.byType(RichText)),
  );
  return contrastRatio(
    painted.text.style!.color!,
    CupertinoTheme.of(tester.element(finder)).primaryColor,
  );
}
