import 'package:endurain/features/activity/models/recording_screen_view.dart';
import 'package:endurain/features/activity/repositories/recording_screen_settings_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:endurain/shared/state/saved_setting.dart';

/// Route-owned state for the recording-screen settings page.
///
/// The preference is read fresh each time a recording starts, so this
/// controller only lives as long as the page.
class RecordingScreenSettingsController extends SafeNotifier {
  RecordingScreenSettingsController({
    required RecordingScreenSettingsRepository repository,
  }) : _repository = repository;

  final RecordingScreenSettingsRepository _repository;

  late final SavedSetting<RecordingScreenView> _view = SavedSetting(
    initial: RecordingScreenView.stats,
    read: _repository.getView,
    write: _repository.setView,
    onChanged: notify,
  );

  RecordingScreenView get view => _view.value;

  Future<void> load() async {
    await _view.load();
    notify();
  }

  /// Shows [view] at once and stores it ([SavedSetting.save]).
  Future<void> select(RecordingScreenView view) => _view.save(view);
}
