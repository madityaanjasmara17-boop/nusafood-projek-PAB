import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/datasources/local_favorite_source.dart';
import '../data/datasources/local_food_source.dart';
import '../data/models/food_model.dart';

/// Contract interface for favorite state management according to PROJECT.md.
abstract class IFavoriteProvider {
  Set<String> get favoriteFoodIds;
  List<FoodModel> get favoriteFoods;
  bool isFavorite(String foodId);
  Future<void> toggleFavorite(FoodModel food);
  Future<void> loadFavorites(String userId);
}

/// Reactive provider managing per-user isolated bookmarks and UI sync.
class FavoriteProvider extends ChangeNotifier implements IFavoriteProvider {
  final LocalFavoriteSource _favoriteSource;
  final LocalFoodSource? _foodSource;

  String? _currentUserId;
  Set<String> _favoriteFoodIds = <String>{};
  final Map<String, FoodModel> _foodRegistry = <String, FoodModel>{};
  FoodModel? _lastRemovedFood;
  bool _isLoading = false;
  String? _errorMessage;

  FavoriteProvider({
    required LocalFavoriteSource favoriteSource,
    LocalFoodSource? foodSource,
  })  : _favoriteSource = favoriteSource,
        _foodSource = foodSource;

  // --- Getters ---

  @override
  Set<String> get favoriteFoodIds => Set<String>.unmodifiable(_favoriteFoodIds);

  @override
  List<FoodModel> get favoriteFoods {
    return _favoriteFoodIds
        .map((id) => _foodRegistry[id])
        .whereType<FoodModel>()
        .toList(growable: false);
  }

  String? get currentUserId => _currentUserId;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get favoriteCount => _favoriteFoodIds.length;
  FoodModel? get lastRemovedFood => _lastRemovedFood;

  @override
  bool isFavorite(String foodId) {
    return _favoriteFoodIds.contains(foodId.trim());
  }

  /// Updates or registers known [FoodModel] items into the registry
  /// so that [favoriteFoods] can return complete domain entities.
  void updateAvailableFoods(Iterable<FoodModel> foods) {
    for (final food in foods) {
      _foodRegistry[food.id] = food;
    }
    notifyListeners();
  }

  /// Loads favorites for the specified [userId], strictly isolating data.
  @override
  Future<void> loadFavorites(String userId) async {
    final cleanId = userId.trim();
    if (cleanId.isEmpty) {
      clear();
      return;
    }

    _currentUserId = cleanId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Auto-populate registry if food source is available
      if (_foodRegistry.isEmpty && _foodSource != null) {
        final allFoods = await _foodSource.loadFoods();
        for (final food in allFoods) {
          _foodRegistry[food.id] = food;
        }
      }

      final ids = await _favoriteSource.getFavoriteIds(cleanId);
      _favoriteFoodIds = Set<String>.from(ids);
    } catch (e) {
      _errorMessage = 'Gagal memuat favorit: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Toggles favorite status for a [FoodModel].
  /// Uses optimistic UI updates for instant heart-beat animation,
  /// then asynchronously persists changes to SharedPreferences.
  @override
  Future<void> toggleFavorite(FoodModel food) async {
    if (_currentUserId == null || _currentUserId!.isEmpty) {
      _errorMessage = 'Pengguna belum login';
      notifyListeners();
      return;
    }

    final userId = _currentUserId!;
    final foodId = food.id;

    // Cache model in registry
    _foodRegistry[foodId] = food;

    final wasFavorite = _favoriteFoodIds.contains(foodId);

    // Optimistic UI state update
    if (wasFavorite) {
      _favoriteFoodIds.remove(foodId);
      _lastRemovedFood = food;
    } else {
      _favoriteFoodIds.add(foodId);
      if (_lastRemovedFood?.id == foodId) {
        _lastRemovedFood = null;
      }
    }
    notifyListeners();

    // Asynchronous local storage update
    try {
      await _favoriteSource.toggleFavorite(userId: userId, foodId: foodId);
    } catch (e) {
      // Revert optimistic update on persistence failure
      if (wasFavorite) {
        _favoriteFoodIds.add(foodId);
      } else {
        _favoriteFoodIds.remove(foodId);
      }
      _errorMessage = 'Gagal menyimpan perubahan favorit: $e';
      notifyListeners();
    }
  }

  /// Restores the most recently unfavorited item (supports SnackBar "Batalkan" / Undo).
  Future<bool> undoRemoveFavorite() async {
    final food = _lastRemovedFood;
    if (food == null || _currentUserId == null) return false;

    _lastRemovedFood = null;
    await toggleFavorite(food);
    return true;
  }

  /// Clears in-memory favorites upon user logout to prevent cross-account leakage.
  void clear() {
    _currentUserId = null;
    _favoriteFoodIds = <String>{};
    _lastRemovedFood = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
