import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

/// Local data source managing offline culinary bookmark IDs in SharedPreferences.
/// Enforces strict multi-user favorite isolation by prefixing storage keys with the user ID.
class LocalFavoriteSource {
  static const String keyPrefix = 'user_favorites_';

  final SharedPreferences? _preferences;

  LocalFavoriteSource({SharedPreferences? preferences})
      : _preferences = preferences;

  Future<SharedPreferences> get _instance async =>
      _preferences ?? await SharedPreferences.getInstance();

  /// Constructs the isolated storage key for a user: `user_favorites_<userId>`.
  /// Throws [ArgumentError] if [userId] is blank.
  String _getUserKey(String userId) {
    final cleanId = userId.trim();
    if (cleanId.isEmpty) {
      throw ArgumentError('User ID must not be empty');
    }
    return '$keyPrefix$cleanId';
  }

  /// Retrieves the unmodifiable set of favorited food IDs for the specified [userId].
  /// Returns an empty set if the user has no saved favorites.
  Future<Set<String>> getFavoriteIds(String userId) async {
    final prefs = await _instance;
    final key = _getUserKey(userId);
    final rawList = prefs.getStringList(key);
    if (rawList == null || rawList.isEmpty) {
      return <String>{};
    }
    return Set<String>.unmodifiable(rawList);
  }

  /// Verifies whether [foodId] is bookmarked by [userId].
  Future<bool> isFavorite({
    required String userId,
    required String foodId,
  }) async {
    final cleanFoodId = foodId.trim();
    if (cleanFoodId.isEmpty) return false;
    final favorites = await getFavoriteIds(userId);
    return favorites.contains(cleanFoodId);
  }

  /// Adds [foodId] to the favorites of [userId].
  /// Returns `true` upon successful persistence.
  Future<bool> addFavorite({
    required String userId,
    required String foodId,
  }) async {
    final cleanFoodId = foodId.trim();
    if (cleanFoodId.isEmpty) return false;

    final prefs = await _instance;
    final key = _getUserKey(userId);
    final currentList = prefs.getStringList(key) ?? <String>[];
    final currentSet = Set<String>.from(currentList);

    if (currentSet.add(cleanFoodId)) {
      return await prefs.setStringList(key, currentSet.toList());
    }
    return true; // Already present
  }

  /// Removes [foodId] from the favorites of [userId].
  /// Returns `true` upon successful persistence.
  Future<bool> removeFavorite({
    required String userId,
    required String foodId,
  }) async {
    final cleanFoodId = foodId.trim();
    if (cleanFoodId.isEmpty) return false;

    final prefs = await _instance;
    final key = _getUserKey(userId);
    final currentList = prefs.getStringList(key);
    if (currentList == null || currentList.isEmpty) {
      return true;
    }

    final currentSet = Set<String>.from(currentList);
    if (currentSet.remove(cleanFoodId)) {
      return await prefs.setStringList(key, currentSet.toList());
    }
    return true; // Already absent
  }

  /// Toggles favorite status for [foodId] under [userId].
  /// Returns `true` if the item is now favorited, or `false` if removed.
  Future<bool> toggleFavorite({
    required String userId,
    required String foodId,
  }) async {
    final cleanFoodId = foodId.trim();
    if (cleanFoodId.isEmpty) return false;

    final prefs = await _instance;
    final key = _getUserKey(userId);
    final currentList = prefs.getStringList(key) ?? <String>[];
    final currentSet = Set<String>.from(currentList);

    final bool isNowFavorite;
    if (currentSet.contains(cleanFoodId)) {
      currentSet.remove(cleanFoodId);
      isNowFavorite = false;
    } else {
      currentSet.add(cleanFoodId);
      isNowFavorite = true;
    }

    await prefs.setStringList(key, currentSet.toList());
    return isNowFavorite;
  }

  /// Completely clears all favorites stored for [userId].
  Future<bool> clearFavorites(String userId) async {
    final prefs = await _instance;
    final key = _getUserKey(userId);
    return await prefs.remove(key);
  }

  /// Returns the total number of bookmarked dishes for [userId].
  Future<int> getFavoriteCount(String userId) async {
    final favorites = await getFavoriteIds(userId);
    return favorites.length;
  }
}
