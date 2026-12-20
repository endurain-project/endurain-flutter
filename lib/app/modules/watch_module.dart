import 'package:endurain/app/app_infrastructure.dart';
import 'package:endurain/app/modules/activity_module.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';
import 'package:endurain/features/watch/models/watch_settings.dart';
import 'package:endurain/features/watch/repositories/watch_ingestion_ledger.dart';
import 'package:endurain/features/watch/services/watch_companion_service.dart';
import 'package:endurain/features/watch/services/watch_session_ingestion_service.dart';
import 'package:endurain/features/watch/services/watch_transport_adapter.dart';
import 'package:endurain/features/watch/services/watch_transport_channel.dart';
import 'package:flutter/foundation.dart';

/// Wires the companion-watch feature: the platform transport, the idempotent
/// session ingestion, and the app-lifetime coordinator that hands ingested
/// activities to the existing upload queue.
///
/// Depends on [AppInfrastructure] and [ActivityModule]; the watch never talks
/// to the server itself, it only produces activities the phone already knows
/// how to store and upload.
class WatchModule {
  WatchModule({
    required AppInfrastructure infra,
    required ActivityModule activity,
    required Future<ConnectionProfile?> Function() readAccount,
    required Listenable accountChanges,
    Future<void> Function()? saveToHealth,
  }) : _infra = infra,
       _activity = activity,
       _readAccount = readAccount,
       _accountChanges = accountChanges,
       _saveToHealth = saveToHealth;

  final AppInfrastructure _infra;
  final ActivityModule _activity;

  /// The account signed in on the phone, which a watch workout started now
  /// belongs to.
  final Future<ConnectionProfile?> Function() _readAccount;

  /// Fires on sign-in, sign-out and session expiry.
  final Listenable _accountChanges;

  /// Saves the pending recordings to Health, those of the Wear OS app among
  /// them.
  final Future<void> Function()? _saveToHealth;

  /// Durable record of ingested watch sessions, used for deduplication and
  /// to let Health Sync skip workouts a watch session already covers.
  late final WatchIngestionLedger ledger = WatchIngestionLedger(
    preferences: _infra.preferences,
  );

  late final WatchSessionIngestionService ingestion =
      WatchSessionIngestionService(
        repository: _activity.localActivities,
        ledger: ledger,
        finalizer: _activity.finalizer,
        // The Apple Watch app saves its workouts to Health itself; the
        // phone saves those of the Wear OS app.
        watchSavesToHealth: defaultTargetPlatform == TargetPlatform.iOS,
        diagnostics: _infra.diagnostics,
      );

  /// App-lifetime coordinator. Consumers obtain it from the app scope and must
  /// NOT dispose it.
  late final WatchCompanionService companion = WatchCompanionService(
    transport: createTransportAdapter(),
    ingestionService: ingestion,
    readSettings: _readSettings,
    settingsChanges: Listenable.merge([
      _infra.measurementSystemController,
      _activity.splitSettingsController,
      _activity.favoriteActivityTypesController,
      _accountChanges,
    ]),
    onActivitiesIngested: () async {
      await Future.wait([
        _activity.uploadQueue.drain(),
        ?_saveToHealth?.call(),
      ]);
    },
    diagnostics: _infra.diagnostics,
  );

  /// The phone's auto-pause choice, units, splits, favorite activities and
  /// signed-in account, which the watch apps follow. The units resolve against the device
  /// locale, as the app's screens do.
  Future<WatchSettings> _readSettings() async => watchSettingsFor(
    await _activity.autoPauseSettings.getConfig(),
    _infra.measurementSystemController.resolve(
      PlatformDispatcher.instance.locale,
    ),
    _activity.splitSettingsController.settings,
    _activity.favoriteActivityTypesController.favorites,
    await _readAccount(),
  );

  /// The [WatchSettings] that carry the phone's [autoPause] configuration,
  /// [measurementSystem], the split of every activity type in [splits], the
  /// [favorites] and the signed-in [account].
  static WatchSettings watchSettingsFor(
    MovementAutoPauseConfig autoPause,
    MeasurementSystem measurementSystem,
    SplitSettings splits,
    FavoriteActivityTypes favorites,
    ConnectionProfile? account,
  ) => WatchSettings(
    autoPauseEnabled: autoPause.enabled,
    autoPauseDelaySeconds: autoPause.pauseDelay.inSeconds,
    measurementSystem: measurementSystem,
    splitIntervals: {
      for (final type in ActivityType.values)
        type.apiValue: splits
            .intervalFor(type, measurementSystem: measurementSystem)
            .toJson(),
    },
    favoriteActivityTypes: [for (final type in favorites.types) type.apiValue],
    account: account,
  );

  /// Builds the watch transport for the current platform.
  ///
  /// Android and iOS use the platform-channel transport, served by the
  /// WatchConnectivity bridge on iOS and the Wearable Data Layer bridge on
  /// Android. An Android build without the Wear OS link
  /// (`-Pendurain.wearable=false`) answers "unsupported", which keeps it inert.
  /// Every other target (desktop, web) gets the inert fallback.
  ///
  /// `flutter test` reports [TargetPlatform.android] by default, so tests get
  /// the platform-channel transport too; with no native handler registered it
  /// is just as inert.
  WatchTransportAdapter createTransportAdapter() {
    if (isMobilePlatform) {
      return MethodChannelWatchTransport();
    }
    return const UnsupportedWatchTransport();
  }
}
