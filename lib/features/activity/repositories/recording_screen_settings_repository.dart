import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/features/activity/models/recording_screen_view.dart';

/// Persists which [RecordingScreenView] a recording opens on, in
/// [AppPreferencesStore].
class RecordingScreenSettingsRepository {
  const RecordingScreenSettingsRepository({required this.preferences});

  static const String viewKey = 'activity_recording_screen_view';

  final AppPreferencesStore preferences;

  /// The saved view. A missing or malformed value, or a failed read, gives
  /// [RecordingScreenView.stats] so a storage problem never blocks recording.
  Future<RecordingScreenView> getView() async {
    try {
      return RecordingScreenView.fromStored(
        await preferences.read(key: viewKey),
      );
    } catch (_) {
      return RecordingScreenView.stats;
    }
  }

  Future<void> setView(RecordingScreenView view) =>
      preferences.write(key: viewKey, value: view.storedValue);
}
