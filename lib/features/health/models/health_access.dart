import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';

/// What the app may do with Apple Health or Health Connect on this device:
/// save recordings, and read workouts for the import.
class HealthAccess {
  const HealthAccess({
    required this.sdkStatus,
    this.read = const HealthDataAccessDetails.systemManaged([]),
    this.write = const HealthDataAccessDetails(kinds: []),
    this.needsRequest = false,
    this.importAvailable = false,
  });

  final HealthSdkStatus sdkStatus;

  /// What the import reads; only Health Connect reports it.
  final HealthDataAccessDetails read;

  /// What a saved recording holds; both platforms report it.
  final HealthDataAccessDetails write;

  /// Whether the access request would ask the user for something. When it
  /// would not, what is missing can only be allowed in the platform's
  /// settings.
  final bool needsRequest;

  /// Whether the import can be used, which needs a signed-in account; the
  /// reads it uses matter only then.
  final bool importAvailable;

  /// Whether recordings may be saved: writing workouts is all a save needs,
  /// the rest of a recording is saved where it is allowed.
  bool get canSave => write.allowed.contains(HealthDataKind.workouts);

  /// Whether something the user can use is known not to be allowed.
  bool get hasMissingAccess =>
      write.hasKnownMissing || (importAvailable && read.hasKnownMissing);
}
