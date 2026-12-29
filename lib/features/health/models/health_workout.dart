import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/health/models/health_route_point.dart';

/// How long after a workout ends an automatic import still waits for a route
/// the platform has not saved yet.
///
/// HealthKit often saves an outdoor workout's route moments after the workout
/// itself, sometimes later (for example when the Apple Watch syncs). A workout
/// is imported only once, so importing it before its route lands would lose
/// the route for good. An hour covers the usual delay without postponing a
/// workout that really has no route for long.
const Duration healthRouteSettlePeriod = Duration(hours: 1);

/// When the first hold of the [held] workouts ends ([HealthWorkout.holdEndsAt]),
/// or `null` without held workouts.
DateTime? firstHoldEnd(Iterable<HealthWorkout> held) {
  DateTime? first;
  for (final workout in held) {
    final end = workout.holdEndsAt;
    if (first == null || end.isBefore(first)) first = end;
  }
  return first;
}

/// An imported workout from the health platform.
///
/// Immutable snapshot of all data read from HealthKit / Health Connect for a
/// single workout session. A workout with a [route] is uploaded as GPX, one
/// without as TCX with its [heartRate]; one whose route Health Connect
/// withholds ([routeWithheld]) is not importable until the user allows it. An
/// automatic import holds back a workout whose route [routeMayArrive] for
/// [healthRouteSettlePeriod] ([isHeldBack]).
class HealthWorkout {
  const HealthWorkout({
    required this.sourceId,
    required this.type,
    required this.startedAt,
    required this.endedAt,
    required this.route,
    this.distanceMeters,
    this.heartRate = const [],
    this.activeDurationSeconds,
    this.routeWithheld = false,
    this.routeMayArrive = false,
    this.originApp,
    this.originName,
  });

  /// Stable OS-assigned UUID that uniquely identifies this workout.
  ///
  /// Used for deduplication: once a workout is imported its [sourceId] is
  /// persisted so it is never re-imported automatically.
  final String sourceId;

  /// The Endurain type the workout is imported as.
  final ActivityType type;

  /// UTC start timestamp of the workout.
  final DateTime startedAt;

  /// UTC end timestamp of the workout.
  final DateTime endedAt;

  /// Total distance covered, in metres. May be null if not recorded.
  final double? distanceMeters;

  /// GPS route points for this workout, ordered by time.
  ///
  /// Empty when the workout has no GPS data (e.g. an indoor treadmill run) or
  /// when [routeWithheld] is true.
  final List<HealthRoutePoint> route;

  /// The workout's heart-rate readings in time order, kept so a workout
  /// without a route still uploads its heart rate.
  final List<TcxTrackPoint> heartRate;

  /// Time spent moving, without pauses, in seconds, when the platform reports
  /// it (HealthKit); otherwise null.
  final double? activeDurationSeconds;

  /// Whether Health Connect withholds the route until the user allows
  /// exercise routes for Endurain (Android). Importing such a workout now
  /// would lose its route for good, as a workout is imported only once.
  final bool routeWithheld;

  /// Whether the platform may still save a route for this workout after the
  /// workout itself: HealthKit does, for a workout it does not mark indoor.
  final bool routeMayArrive;

  /// The bundle id or package name of the app that recorded the workout, sent
  /// with its upload. Null when the platform gives none the server accepts.
  final String? originApp;

  /// The name people know [originApp] by, or null when it is not known.
  final String? originName;

  /// `true` when this workout has at least one GPS route point and is
  /// uploaded as GPX.
  bool get hasRoute => route.isNotEmpty;

  /// Whether the workout can be imported: every workout can, except one whose
  /// route is [routeWithheld].
  bool get isImportable => !routeWithheld;

  /// Whether an automatic import at [now] leaves this workout for a later
  /// pass: it has no route, one may still arrive, and [healthRouteSettlePeriod]
  /// has not passed since it ended. Explicit imports ignore this.
  bool isHeldBack(DateTime now) =>
      routeMayArrive && !hasRoute && now.isBefore(holdEndsAt);

  /// When [healthRouteSettlePeriod] since the workout ended has passed, so an
  /// automatic import no longer holds it back ([isHeldBack]).
  DateTime get holdEndsAt => endedAt.add(healthRouteSettlePeriod);

  /// The moving time in seconds: [activeDurationSeconds] when positive, else
  /// the time from [startedAt] to [endedAt].
  double get movingSeconds {
    final active = activeDurationSeconds;
    if (active != null && active > 0) return active;
    return endedAt.difference(startedAt).inMicroseconds /
        Duration.microsecondsPerSecond;
  }
}
