import 'package:endurain/shared/state/safe_notifier.dart';

/// Tells the health screens in view that this phone changed the health data on
/// the server, whichever screen, sheet or import did it.
class HealthRecordsChanges extends SafeNotifier {
  void announce() => notify();
}
