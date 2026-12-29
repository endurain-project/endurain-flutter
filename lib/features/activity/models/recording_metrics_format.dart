/// What the native recorders need to go on counting and formatting the
/// distance and pace or speed of a recording as the recording screen does
/// while Flutter does not run: on Android once the app was swiped away, on the
/// iPhone after iOS relaunched the app in the background.
///
/// The unit templates are localized and still hold the value placeholder. The
/// separators are sent instead of the locale, so the numbers do not depend on
/// the locale data of the phone's system version.
class RecordingMetricsFormat {
  const RecordingMetricsFormat({
    required this.maxSpeedMetersPerSecond,
    required this.showsPace,
    required this.useImperialUnits,
    required this.decimalSeparator,
    required this.groupingSeparator,
    required this.shortDistanceTemplate,
    required this.longDistanceTemplate,
    required this.speedTemplate,
  });

  /// The speed limit the outlier filter applies to the track.
  final double maxSpeedMetersPerSecond;

  /// Whether the recording shows a pace rather than a speed.
  final bool showsPace;
  final bool useImperialUnits;
  final String decimalSeparator;
  final String groupingSeparator;

  /// Metres or feet, for a distance below a full kilometre or mile.
  final String shortDistanceTemplate;

  /// Kilometres or miles.
  final String longDistanceTemplate;

  /// The unit of the pace or speed.
  final String speedTemplate;

  Map<String, Object> toChannelMap() => {
    'maxSpeedMetersPerSecond': maxSpeedMetersPerSecond,
    'showsPace': showsPace,
    'useImperialUnits': useImperialUnits,
    'decimalSeparator': decimalSeparator,
    'groupingSeparator': groupingSeparator,
    'shortDistanceTemplate': shortDistanceTemplate,
    'longDistanceTemplate': longDistanceTemplate,
    'speedTemplate': speedTemplate,
  };

  @override
  bool operator ==(Object other) =>
      other is RecordingMetricsFormat &&
      other.maxSpeedMetersPerSecond == maxSpeedMetersPerSecond &&
      other.showsPace == showsPace &&
      other.useImperialUnits == useImperialUnits &&
      other.decimalSeparator == decimalSeparator &&
      other.groupingSeparator == groupingSeparator &&
      other.shortDistanceTemplate == shortDistanceTemplate &&
      other.longDistanceTemplate == longDistanceTemplate &&
      other.speedTemplate == speedTemplate;

  @override
  int get hashCode => Object.hash(
    maxSpeedMetersPerSecond,
    showsPace,
    useImperialUnits,
    decimalSeparator,
    groupingSeparator,
    shortDistanceTemplate,
    longDistanceTemplate,
    speedTemplate,
  );
}
