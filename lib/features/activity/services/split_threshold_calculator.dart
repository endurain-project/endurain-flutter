/// A split boundary a cumulative value reached, see
/// [SplitThresholdCalculator.latestCrossing].
class SplitCrossing {
  const SplitCrossing({
    required this.thresholdIndex,
    required this.interpolationFraction,
  });

  /// The boundary's position: 1 for the first boundary, 2 for the second.
  final int thresholdIndex;

  /// Where between the previous and the new sample the boundary falls: 0 at
  /// the previous sample, 1 at the new one.
  final double interpolationFraction;
}

/// Pure calculation of the latest split boundary a cumulative value (distance
/// in metres, or elapsed time in seconds) crossed.
///
/// Mirrors `AnnouncementThresholdCalculator` in Kotlin and Swift, which fires
/// the spoken announcements; all three are pinned by
/// `test/fixtures/announcement_threshold_vectors.json`, so a split on screen
/// closes where the announcement is spoken.
///
/// Boundaries are multiples of the interval: 1x, 2x, 3x, ... A boundary is
/// crossed the first time the cumulative value reaches or passes it. When a
/// gap skips several, only the latest is returned.
abstract final class SplitThresholdCalculator {
  /// The latest boundary crossed between [previousCumulative] and
  /// [newCumulative] that is past [lastCrossedIndex], or `null` when none.
  static SplitCrossing? latestCrossing({
    required double intervalValue,
    required double previousCumulative,
    required double newCumulative,
    required int lastCrossedIndex,
  }) {
    if (intervalValue <= 0 || !intervalValue.isFinite) {
      return null;
    }
    if (newCumulative <= previousCumulative) {
      return null;
    }
    if (!previousCumulative.isFinite || !newCumulative.isFinite) {
      return null;
    }

    // The highest boundary multiple already covered by newCumulative.
    final newIndex = (newCumulative / intervalValue).floor();
    final startIndex = lastCrossedIndex + 1 > 1 ? lastCrossedIndex + 1 : 1;
    if (newIndex < startIndex) {
      return null;
    }

    final thresholdValue = intervalValue * newIndex;
    final span = newCumulative - previousCumulative;
    final fraction = ((thresholdValue - previousCumulative) / span).clamp(
      0.0,
      1.0,
    );
    return SplitCrossing(
      thresholdIndex: newIndex,
      interpolationFraction: fraction,
    );
  }
}
