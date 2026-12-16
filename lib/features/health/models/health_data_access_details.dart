import 'package:endurain/features/health/models/health_data_kind.dart';

/// Whether Endurain may use one kind of health data.
enum HealthDataAccessStatus { allowed, needsAttention }

/// What Endurain may read, or write, per kind of health data.
///
/// Health Connect reports every permission, and HealthKit reports writing.
/// HealthKit never tells whether reading is allowed, so its reads are
/// [HealthDataAccessDetails.systemManaged]: the statuses are unknown and must
/// not be shown as facts.
class HealthDataAccessDetails {
  const HealthDataAccessDetails({required this.kinds, this.allowed = const {}})
    : canInspectIndividualPermissions = true;

  const HealthDataAccessDetails.systemManaged(this.kinds)
    : allowed = const {},
      canInspectIndividualPermissions = false;

  /// The kinds the app uses, in the order they are shown.
  final List<HealthDataKind> kinds;

  /// The kinds known to be allowed.
  final Set<HealthDataKind> allowed;

  final bool canInspectIndividualPermissions;

  HealthDataAccessStatus statusOf(HealthDataKind kind) => allowed.contains(kind)
      ? HealthDataAccessStatus.allowed
      : HealthDataAccessStatus.needsAttention;

  /// Whether [kind] may be allowed: known allowed, or not disclosed.
  bool mayBeAllowed(HealthDataKind kind) =>
      !canInspectIndividualPermissions || allowed.contains(kind);

  /// Whether a kind is known not to be allowed; never when the platform does
  /// not tell.
  bool get hasKnownMissing =>
      canInspectIndividualPermissions && kinds.any((k) => !allowed.contains(k));
}
