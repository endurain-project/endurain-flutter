import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/repositories/split_settings_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:endurain/shared/state/saved_setting.dart';

/// App-lifetime controller for the split preferences.
///
/// Owned by the composition root so the settings page, the announcement
/// configuration built at recording start and the on-screen splits always
/// observe the same value.
class SplitSettingsController extends SafeNotifier {
  SplitSettingsController({required SplitSettingsRepository repository})
    : _repository = repository;

  final SplitSettingsRepository _repository;

  late final SavedSetting<SplitSettings> _settings = SavedSetting(
    initial: const SplitSettings(),
    read: _repository.getSettings,
    write: _repository.setSettings,
    onChanged: notify,
  );

  SplitSettings get settings => _settings.value;

  /// Loads the persisted preference. On any read error the app falls back to
  /// the defaults.
  Future<void> load() async {
    await _settings.load();
    notify();
  }

  Future<void> setInterval(ActivityType type, SplitInterval interval) async {
    // Compared against the stored value, not `intervalFor`: that would
    // substitute the metric default and skip persisting an imperial user's
    // first change when it happened to equal it.
    if (settings.storedIntervalFor(type) == interval) {
      return;
    }
    await _settings.save(settings.withInterval(type, interval));
  }
}
