import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/repositories/favorite_activity_types_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// App-lifetime controller for the favorite activity types.
///
/// Owned by the composition root so the settings page, the activity picker
/// and the settings sent to the watches always observe the same value.
class FavoriteActivityTypesController extends SafeNotifier {
  FavoriteActivityTypesController({
    required FavoriteActivityTypesRepository repository,
  }) : _repository = repository;

  final FavoriteActivityTypesRepository _repository;

  FavoriteActivityTypes _favorites = FavoriteActivityTypes.defaults;

  FavoriteActivityTypes get favorites => _favorites;

  /// Loads the persisted favorites. On any read error the app keeps the
  /// defaults.
  Future<void> load() async {
    try {
      _favorites = await _repository.getFavorites();
    } catch (_) {
      _favorites = FavoriteActivityTypes.defaults;
    }
    notify();
  }

  /// Makes [type] the favorite at [index] ([FavoriteActivityTypes.withTypeAt])
  /// and saves the favorites.
  Future<void> setTypeAt(int index, ActivityType type) async {
    if (_favorites.types[index] == type) {
      return;
    }
    _favorites = _favorites.withTypeAt(index, type);
    notify();
    await _repository.setFavorites(_favorites);
  }
}
