import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_history_limit.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/models/health_workout_changes.dart';

/// Abstract adapter for health platform access (HealthKit / Health Connect).
///
/// ## Contract
/// - All methods are async and return immediately when the platform is not
///   supported — they MUST NOT block the UI thread.
/// - Failures are surfaced as [AppException] with the appropriate
///   [AppErrorCode] (e.g. `healthReadFailed`, `healthPermissionDenied`).
///   Raw platform exceptions must be caught and wrapped.
/// - Implementations MUST NEVER log coordinates, device identifiers, or any
///   other personally-identifiable information. Diagnostic breadcrumbs should
///   contain only sanitised counts or error codes.
abstract class HealthPlatformAdapter {
  /// Number of workouts in the last read whose route Health Connect withheld
  /// because route access was not granted; they are marked
  /// [HealthWorkout.routeWithheld].
  int get routeConsentDeniedCount;

  /// Whether the platform kept older workouts from the last read. Once it is
  /// [HealthHistoryLimit.reached], windows further back return nothing.
  HealthHistoryLimit get historyLimit;

  /// Returns the current availability of the health platform SDK.
  ///
  /// On platforms that do not support health sync (desktop, web) this returns
  /// [HealthSdkStatus.unsupported] without performing any native call.
  Future<HealthSdkStatus> getSdkStatus();

  /// Directs the user to the platform app store to install the health
  /// provider (Google Health Connect on Android).
  ///
  /// No-op on platforms where the provider is built in or unavailable
  /// (iOS, desktop, web).
  Future<void> installHealthConnect();

  /// Reads all workouts in the given time window from the health platform.
  ///
  /// [start] and [end] are inclusive UTC timestamps defining the lookback
  /// window. Returns an empty list when no workouts are found or when health
  /// sync is unavailable. Never asks the user for access; [historyLimit] tells
  /// whether older workouts may be missing.
  ///
  /// Route data (GPS track points) is fetched and merged into each
  /// [HealthWorkout.route] where available, and each workout keeps its heart
  /// rate in [HealthWorkout.heartRate]. A workout whose route consent has not
  /// been granted has an empty [HealthWorkout.route] and is marked
  /// [HealthWorkout.routeWithheld].
  ///
  /// Workouts whose source id [exclude] returns `true` for (already imported,
  /// for example) are left out before their route and heart rate are merged,
  /// so no heart rate is read for them.
  ///
  /// Throws [AppException] with [AppErrorCode.healthPermissionDenied] when the
  /// platform refuses the read for lack of permission, and with
  /// [AppErrorCode.healthReadFailed] for any other read failure (flagged
  /// [AppException.isTransient] when a retry may succeed).
  Future<List<HealthWorkout>> readWorkouts({
    required DateTime start,
    required DateTime end,
    Future<bool> Function(String sourceId)? exclude,
  });

  /// Returns a token for the workout changes made from now on: a Health
  /// Connect changes token, or HealthKit query anchors.
  ///
  /// Throws [AppException] like [readWorkouts].
  Future<String> workoutChangesToken();

  /// Returns which workouts (and workout routes) were added or changed since
  /// [token], a value from [workoutChangesToken] or an earlier
  /// [HealthWorkoutChanges.nextToken].
  ///
  /// Throws [AppException] like [readWorkouts].
  Future<HealthWorkoutChanges> workoutChangesSince(String token);

  /// Whether health data may be read while the app is not in the foreground.
  ///
  /// HealthKit needs no extra permission. Health Connect needs
  /// `READ_HEALTH_DATA_IN_BACKGROUND`, on versions that have the feature.
  Future<bool> hasBackgroundReadAccess();

  /// Like [hasBackgroundReadAccess], but asks the user for the Health Connect
  /// background permission when it can be granted and is not yet.
  ///
  /// Throws [AppException] with [AppErrorCode.healthUnavailable] when the
  /// health platform is missing.
  Future<bool> requestBackgroundReadAccess();

  /// Whether Health Connect lets the app read past data
  /// (`READ_HEALTH_DATA_HISTORY`), without asking the user anything.
  ///
  /// HealthKit has no such permission.
  Future<bool> hasHistoryAccess();

  /// Like [hasHistoryAccess], but asks the user for access to past data when
  /// it can be granted and is not yet.
  ///
  /// Throws [AppException] with [AppErrorCode.healthUnavailable] when the
  /// health platform is missing.
  Future<bool> requestHistoryAccess();
}

/// [HealthPlatformAdapter] implementation for platforms where health sync is
/// not supported (desktop, web, test host runtime).
///
/// All methods return safe "off" values without making any native calls.
/// This is the graceful degradation path: GPS recording and manual upload
/// continue to work regardless of whether this adapter is active.
class UnsupportedHealthPlatformAdapter implements HealthPlatformAdapter {
  const UnsupportedHealthPlatformAdapter();

  @override
  int get routeConsentDeniedCount => 0;

  @override
  HealthHistoryLimit get historyLimit => HealthHistoryLimit.none;

  @override
  Future<HealthSdkStatus> getSdkStatus() async => HealthSdkStatus.unsupported;

  @override
  Future<void> installHealthConnect() async {}

  @override
  Future<List<HealthWorkout>> readWorkouts({
    required DateTime start,
    required DateTime end,
    Future<bool> Function(String sourceId)? exclude,
  }) async => const [];

  @override
  Future<String> workoutChangesToken() async =>
      throw const AppException(AppErrorCode.healthUnavailable);

  @override
  Future<HealthWorkoutChanges> workoutChangesSince(String token) async =>
      throw const AppException(AppErrorCode.healthUnavailable);

  @override
  Future<bool> hasBackgroundReadAccess() async => false;

  @override
  Future<bool> requestBackgroundReadAccess() async => false;

  @override
  Future<bool> hasHistoryAccess() async => false;

  @override
  Future<bool> requestHistoryAccess() async => false;
}
