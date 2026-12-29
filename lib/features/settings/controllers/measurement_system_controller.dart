import 'dart:ui';

import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/core/services/platform/device_measurement_system_service.dart';
import 'package:endurain/features/settings/repositories/measurement_settings_repository.dart';
import 'package:endurain/shared/state/measurement_system_scope.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:endurain/shared/state/saved_setting.dart';

/// App-wide unit preference (metric vs imperial).
///
/// Mirrors `LocaleController`: owned by the composition root so the root `App`
/// can listen and rebuild the widget tree when the user switches units in
/// Settings, and every screen reads the same resolved value.
///
/// A `null` [preference] follows the operating-system measurement setting,
/// falling back to [MeasurementSystem.forLocale] when the platform cannot
/// report one.
class MeasurementSystemController extends SafeNotifier
    implements MeasurementSystemSource {
  MeasurementSystemController({
    required MeasurementSettingsRepository repository,
    DeviceMeasurementSystemService deviceMeasurementSystem =
        const UnsupportedDeviceMeasurementSystemService(),
  }) : _repository = repository,
       _deviceMeasurementSystem = deviceMeasurementSystem;

  final MeasurementSettingsRepository _repository;
  final DeviceMeasurementSystemService _deviceMeasurementSystem;

  late final SavedSetting<MeasurementSystem?> _preference = SavedSetting(
    initial: null,
    read: _repository.getMeasurementSystem,
    write: _repository.setMeasurementSystem,
    onChanged: notify,
  );
  MeasurementSystem? _deviceDefault;

  /// The explicit user choice, or `null` to follow the device region.
  MeasurementSystem? get preference => _preference.value;

  /// Loads the persisted preference and the operating-system unit setting.
  /// On any read error the app falls back to the device region.
  Future<void> load() async {
    await Future.wait([_preference.load(), _loadDeviceDefault()]);
    notify();
  }

  Future<void> _loadDeviceDefault() async {
    try {
      _deviceDefault = await _deviceMeasurementSystem.getMeasurementSystem();
    } catch (_) {
      // Follow the device region instead.
    }
  }

  /// Resolves the operating-system setting, falling back to [locale]'s region.
  MeasurementSystem deviceDefault(Locale? locale) {
    return _deviceDefault ?? MeasurementSystem.forLocale(locale);
  }

  /// Resolves the explicit preference, then the device default.
  @override
  MeasurementSystem resolve(Locale? locale) {
    return preference ?? deviceDefault(locale);
  }

  /// Selects [system] (or `null` to follow the device region) and stores it
  /// ([SavedSetting.save]).
  Future<void> setPreference(MeasurementSystem? system) =>
      _preference.save(system);
}
