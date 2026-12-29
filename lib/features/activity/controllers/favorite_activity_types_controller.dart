import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/repositories/favorite_activity_types_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:endurain/shared/state/saved_setting.dart';

/// App-lifetime controller for the favorite activity types.
///
/// Owned by the composition root so the settings page, the activity picker
/// and the settings sent to the watches always observe the same value.
class FavoriteActivityTypesController extends SafeNotifier {
  FavoriteActivityTypesController({
    required FavoriteActivityTypesRepository repository,
  }) : _repository = repository;

  final FavoriteActivityTypesRepository _repository;

  late final SavedSetting<FavoriteActivityTypes> _favorites = SavedSetting(
    initial: FavoriteActivityTypes.defaults,
    read: _repository.getFavorites,
    write: _repository.setFavorites,
    onChanged: notify,
  );

  FavoriteActivityTypes get favorites => _favorites.value;

  /// Loads the persisted favorites. On any read error the app keeps the
  /// defaults.
  Future<void> load() async {
    await _favorites.load();
    notify();
  }

  /// Makes [type] the favorite at [index] ([FavoriteActivityTypes.withTypeAt])
  /// and saves the favorites.
  Future<void> setTypeAt(int index, ActivityType type) async {
    if (favorites.types[index] == type) {
      return;
    }
    await _favorites.save(favorites.withTypeAt(index, type));
  }
}
