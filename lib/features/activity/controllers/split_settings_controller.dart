import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/repositories/split_settings_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// App-lifetime controller for the split preferences.
///
/// Owned by the composition root so the settings page, the announcement
/// configuration built at recording start and the on-screen splits always
/// observe the same value.
class SplitSettingsController extends SafeNotifier {
  SplitSettingsController({required SplitSettingsRepository repository})
    : _repository = repository;

  final SplitSettingsRepository _repository;

  SplitSettings _settings = const SplitSettings();

  SplitSettings get settings => _settings;

  /// Loads the persisted preference. On any read error the app falls back to
  /// the defaults.
  Future<void> load() async {
    try {
      _settings = await _repository.getSettings();
    } catch (_) {
      _settings = const SplitSettings();
    }
    notify();
  }

  Future<void> setInterval(ActivityType type, SplitInterval interval) async {
    // Compared against the stored value, not `intervalFor`: that would
    // substitute the metric default and skip persisting an imperial user's
    // first change when it happened to equal it.
    if (_settings.storedIntervalFor(type) == interval) {
      return;
    }
    _settings = _settings.withInterval(type, interval);
    notify();
    await _repository.setSettings(_settings);
  }
}
