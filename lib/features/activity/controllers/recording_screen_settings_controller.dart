import 'package:endurain/features/activity/models/recording_screen_view.dart';
import 'package:endurain/features/activity/repositories/recording_screen_settings_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// Route-owned state for the recording-screen settings page.
///
/// The preference is read fresh each time a recording starts, so this
/// controller only lives as long as the page.
class RecordingScreenSettingsController extends SafeNotifier {
  RecordingScreenSettingsController({
    required RecordingScreenSettingsRepository repository,
  }) : _repository = repository;

  final RecordingScreenSettingsRepository _repository;

  RecordingScreenView _view = RecordingScreenView.stats;

  RecordingScreenView get view => _view;

  Future<void> load() async {
    _view = await _repository.getView();
    notify();
  }

  /// Shows [view] at once and saves it.
  Future<void> select(RecordingScreenView view) async {
    if (_view == view) {
      return;
    }
    _view = view;
    notify();
    await _repository.setView(view);
  }
}
