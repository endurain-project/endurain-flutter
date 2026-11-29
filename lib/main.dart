import 'dart:async';

import 'package:endurain/app.dart';
import 'package:endurain/app/app_services.dart';
import 'package:endurain/app/app_startup.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  // The composition root owns the single production [AppServices] instance and
  // passes it down to the root [App].
  // There is no global instance: composition code passes services down through
  // constructors, and `App` builds its own fallback only when constructed
  // without one (tests).
  // Holding the instance here also keeps the same diagnostics object available
  // to the root-zone error handler below, which runs outside the widget tree.
  final services = AppServices(config: AppStartup.configFromEnvironment());
  final startup = AppStartup(services);

  await runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await startup.prepare();
    startup.installErrorHandlers();
    runApp(App(services: services));
    startup.startBackgroundWork();
  }, startup.recordUncaughtError);
}

/// Entry point of the headless engine that the native background trigger
/// (WorkManager on Android, a HealthKit background delivery on iOS) starts
/// when the app is not running: imports new health workouts without UI and
/// reports back, so the platform can destroy the engine.
@pragma('vm:entry-point')
Future<void> healthBackgroundSyncMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = AppServices(config: AppStartup.configFromEnvironment());
  await AppStartup(services).runHealthBackgroundSync();
}
