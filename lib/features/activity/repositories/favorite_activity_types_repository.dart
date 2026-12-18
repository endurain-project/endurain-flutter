import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';

/// Persists [FavoriteActivityTypes] in [AppPreferencesStore].
class FavoriteActivityTypesRepository {
  const FavoriteActivityTypesRepository({
    required AppPreferencesStore preferences,
  }) : _preferences = preferences;

  static const String _favoritesKey = 'favorite_activity_types_v1';

  final AppPreferencesStore _preferences;

  Future<FavoriteActivityTypes> getFavorites() async {
    return FavoriteActivityTypes.fromJsonString(
      await _preferences.read(key: _favoritesKey),
    );
  }

  Future<void> setFavorites(FavoriteActivityTypes favorites) {
    return _preferences.write(
      key: _favoritesKey,
      value: favorites.toJsonString(),
    );
  }
}
