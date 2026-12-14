/// Whether the app may use the device location, as the platform reports it.
enum LocationAccess {
  /// Not granted, and the app may still ask.
  denied,

  /// Not granted, and the platform no longer shows the request.
  deniedForever,

  /// Granted while the app is in use.
  whileInUse,

  /// Granted in the background too.
  always,

  /// The platform could not tell.
  unableToDetermine,
}

/// How precise granted location access is.
enum LocationPrecision {
  /// Approximate location only.
  reduced,

  /// Precise location.
  precise,

  /// The platform could not tell.
  unknown,
}

/// A position the device reported.
class LocationFix {
  const LocationFix({
    required this.latitude,
    required this.longitude,
    this.headingDegrees,
  });

  final double latitude;
  final double longitude;

  /// The direction of travel in degrees from north, `null` when the platform
  /// reported none.
  final double? headingDegrees;
}
