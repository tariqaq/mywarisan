import '../../data/models/activity_model.dart';

/// Favorites Store - Singleton for managing saved activities
class FavoritesStore {
  static final FavoritesStore _instance = FavoritesStore._internal();
  factory FavoritesStore() => _instance;
  FavoritesStore._internal();

  final Set<String> _favoriteIds = {};
  final List<Activity> _favorites = [];

  /// Check if an activity is favorited
  bool isFavorite(String activityId) => _favoriteIds.contains(activityId);

  /// Get all favorite activities
  List<Activity> get favorites => List.unmodifiable(_favorites);

  /// Get count of favorites
  int get count => _favorites.length;

  /// Add activity to favorites
  void addFavorite(Activity activity) {
    if (!_favoriteIds.contains(activity.id)) {
      _favoriteIds.add(activity.id);
      _favorites.insert(0, activity);
    }
  }

  /// Remove activity from favorites
  void removeFavorite(String activityId) {
    _favoriteIds.remove(activityId);
    _favorites.removeWhere((a) => a.id == activityId);
  }

  /// Toggle favorite status
  bool toggleFavorite(Activity activity) {
    if (isFavorite(activity.id)) {
      removeFavorite(activity.id);
      return false;
    } else {
      addFavorite(activity);
      return true;
    }
  }

  /// Clear all favorites
  void clearAll() {
    _favoriteIds.clear();
    _favorites.clear();
  }
}
