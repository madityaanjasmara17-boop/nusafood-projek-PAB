import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../data/datasources/local_food_source.dart';
import '../data/models/food_model.dart';

/// State management provider for the Nusantara culinary catalog,
/// horizontal island filtering, sorting, and curated recommendation carousel.
class FoodProvider extends ChangeNotifier {
  final LocalFoodSource _foodSource;

  List<FoodModel> _allFoods = const [];
  List<FoodModel> _recommendedFoods = const [];
  String _selectedIsland = 'Semua';
  String _selectedCategory = 'Semua';
  String _selectedTaste = 'Semua';
  String _sortBy = 'default';
  bool _isLoading = false;
  String? _errorMessage;

  /// The standard 7 island filter chips defined in GDD 3.2.
  static const List<String> islandFilterChips = [
    'Semua',
    'Sumatera',
    'Jawa',
    'Kalimantan',
    'Sulawesi',
    'Bali & Nusa Tenggara',
    'Maluku & Papua',
  ];

  /// Standard culinary taste filter chips.
  static const List<String> tasteFilterChips = [
    'Semua',
    'Pedas',
    'Manis',
    'Gurih',
    'Asam',
    'Segar',
    'Kaya Rempah',
    'Legit',
  ];

  /// Available sorting options for the home catalog.
  static const Map<String, String> sortOptions = {
    'default': 'Rekomendasi',
    'rating': 'Rating Tertinggi',
    'name': 'Nama A–Z',
    'simple': 'Bahan Tersimpel',
  };

  FoodProvider({required LocalFoodSource foodSource})
      : _foodSource = foodSource;

  // --- Getters ---

  List<FoodModel> get allFoods => _allFoods;
  List<FoodModel> get recommendedFoods => _recommendedFoods;
  String get selectedIsland => _selectedIsland;
  String get selectedCategory => _selectedCategory;
  String get selectedTaste => _selectedTaste;
  String get sortBy => _sortBy;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get hasActiveFilters =>
      _selectedIsland != 'Semua' ||
      _selectedCategory != 'Semua' ||
      _selectedTaste != 'Semua' ||
      _sortBy != 'default';

  /// Evaluates whether a [food] matches given filter criteria.
  bool _matchesCriteria(
    FoodModel food, {
    required String island,
    required String category,
    required String taste,
  }) {
    final cleanIsland = island.trim().toLowerCase();
    final cleanCategory = category.trim().toLowerCase();
    final cleanTaste = taste.trim().toLowerCase();

    // 1. Island filter evaluation
    final bool matchesIsland;
    if (cleanIsland == 'semua' || cleanIsland.isEmpty) {
      matchesIsland = true;
    } else if (cleanIsland == 'bali & nusa tenggara' ||
        cleanIsland == 'bali & nt' ||
        cleanIsland == 'bali/nt') {
      final fi = food.islandRegion.toLowerCase();
      matchesIsland = fi == 'bali & nt' || fi == 'bali & nusa tenggara';
    } else {
      matchesIsland = food.islandRegion.toLowerCase() == cleanIsland;
    }
    if (!matchesIsland) return false;

    // 2. Category filter evaluation
    final bool matchesCategory;
    if (cleanCategory == 'semua' || cleanCategory.isEmpty) {
      matchesCategory = true;
    } else {
      matchesCategory = food.category.toLowerCase() == cleanCategory;
    }
    if (!matchesCategory) return false;

    // 3. Taste characteristic filter evaluation
    final bool matchesTaste;
    if (cleanTaste == 'semua' || cleanTaste.isEmpty) {
      matchesTaste = true;
    } else {
      matchesTaste = food.tasteCharacteristics.any(
        (t) =>
            t.toLowerCase().contains(cleanTaste) ||
            cleanTaste.contains(t.toLowerCase()),
      );
    }

    return matchesTaste;
  }

  /// Counts dishes matching temporary filter selections (for live filter sheet preview).
  int countMatchingFilters({
    required String island,
    required String category,
    required String taste,
  }) {
    return _allFoods
        .where(
          (f) => _matchesCriteria(
            f,
            island: island,
            category: category,
            taste: taste,
          ),
        )
        .length;
  }

  /// Returns foods filtered by current island chip, optional category, taste, and sort order.
  List<FoodModel> get filteredFoods {
    final filtered = _allFoods
        .where(
          (food) => _matchesCriteria(
            food,
            island: _selectedIsland,
            category: _selectedCategory,
            taste: _selectedTaste,
          ),
        )
        .toList();

    switch (_sortBy) {
      case 'rating':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'name':
        filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case 'simple':
        filtered.sort((a, b) => a.ingredients.length.compareTo(b.ingredients.length));
        break;
      default:
        break;
    }

    return List<FoodModel>.unmodifiable(filtered);
  }

  /// Returns related dishes from the same island or category (excluding [currentFood]).
  List<FoodModel> getRelatedFoods(FoodModel currentFood, {int limit = 6}) {
    final sameIsland = _allFoods
        .where(
          (f) =>
              f.id != currentFood.id &&
              f.islandRegion.toLowerCase() ==
                  currentFood.islandRegion.toLowerCase(),
        )
        .toList();
    final sameCategory = _allFoods
        .where(
          (f) =>
              f.id != currentFood.id &&
              f.islandRegion.toLowerCase() !=
                  currentFood.islandRegion.toLowerCase() &&
              f.category.toLowerCase() == currentFood.category.toLowerCase(),
        )
        .toList();

    final combined = <FoodModel>[...sameIsland, ...sameCategory];
    return combined.take(limit).toList(growable: false);
  }

  /// Picks a random dish from the catalog (optionally avoiding [excludeId]).
  FoodModel? getRandomFood({String? excludeId}) {
    if (_allFoods.isEmpty) return null;
    final candidates = _allFoods.length > 1 && excludeId != null
        ? _allFoods.where((f) => f.id != excludeId).toList()
        : _allFoods;
    if (candidates.isEmpty) return _allFoods.first;
    final random = Random();
    return candidates[random.nextInt(candidates.length)];
  }

  /// Loads all 35 traditional dishes from [LocalFoodSource],
  /// populates the catalog, and curates recommendations.
  Future<void> loadFoods({bool forceRefresh = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final foods = await _foodSource.loadFoods(forceRefresh: forceRefresh);
      _allFoods = foods;

      // Curate recommendations: Top rated dishes sorted descending (limit 5)
      final sortedByRating = List<FoodModel>.from(foods)
        ..sort((a, b) => b.rating.compareTo(a.rating));
      _recommendedFoods = List<FoodModel>.unmodifiable(sortedByRating.take(5));
    } catch (e) {
      _errorMessage = 'Gagal memuat katalog kuliner: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Selects an island filter chip and notifies listeners within <50ms.
  void selectIsland(String island) {
    final clean = island.trim();
    if (_selectedIsland == clean) return;
    _selectedIsland = clean;
    notifyListeners();
  }

  /// Selects a culinary category filter.
  void selectCategory(String category) {
    final clean = category.trim();
    if (_selectedCategory == clean) return;
    _selectedCategory = clean;
    notifyListeners();
  }

  /// Selects a culinary taste filter.
  void selectTaste(String taste) {
    final clean = taste.trim();
    if (_selectedTaste == clean) return;
    _selectedTaste = clean;
    notifyListeners();
  }

  /// Sets the active sorting order for the culinary catalog.
  void setSortBy(String sortKey) {
    if (_sortBy == sortKey || !sortOptions.containsKey(sortKey)) return;
    _sortBy = sortKey;
    notifyListeners();
  }

  /// Batch applies island, category, and taste filters in one notification.
  void applyFilters({String? island, String? category, String? taste}) {
    bool changed = false;
    if (island != null && _selectedIsland != island.trim()) {
      _selectedIsland = island.trim();
      changed = true;
    }
    if (category != null && _selectedCategory != category.trim()) {
      _selectedCategory = category.trim();
      changed = true;
    }
    if (taste != null && _selectedTaste != taste.trim()) {
      _selectedTaste = taste.trim();
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }

  /// Resets all filters and sorting to default.
  void resetFilters() {
    if (_selectedIsland == 'Semua' &&
        _selectedCategory == 'Semua' &&
        _selectedTaste == 'Semua' &&
        _sortBy == 'default') {
      return;
    }
    _selectedIsland = 'Semua';
    _selectedCategory = 'Semua';
    _selectedTaste = 'Semua';
    _sortBy = 'default';
    notifyListeners();
  }

  /// Quick lookup for a food item by its unique ID.
  FoodModel? getFoodById(String id) {
    try {
      return _allFoods.firstWhere((food) => food.id == id);
    } catch (_) {
      return null;
    }
  }
}
