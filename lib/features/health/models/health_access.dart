import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';

/// What the app may do with Apple Health or Health Connect on this device:
/// save recordings, and read workouts for the import.
class HealthAccess {
  const HealthAccess({
    required this.sdkStatus,
    this.canSave = false,
    this.readDetails = const HealthDataAccessDetails.systemManaged(),
    this.needsRequest = false,
  });

  final HealthSdkStatus sdkStatus;

  /// Whether recordings may be saved; both platforms report it.
  final bool canSave;

  /// The reads the import uses. Only Health Connect reports them per type.
  final HealthDataAccessDetails readDetails;

  /// Whether the access request would ask the user for something. When it
  /// would not, what is missing can only be allowed in the platform's
  /// settings.
  final bool needsRequest;

  /// Whether something the app uses is known not to be allowed.
  bool get hasMissingAccess => !canSave || readDetails.hasKnownMissing;
}
