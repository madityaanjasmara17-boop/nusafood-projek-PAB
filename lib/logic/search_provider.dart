import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/datasources/local_food_source.dart';
import '../data/models/food_model.dart';

/// State management provider for debounced multi-parameter culinary search.
class SearchProvider extends ChangeNotifier {
  final LocalFoodSource _foodSource;
  Timer? _debounceTimer;

  String _query = '';
  List<FoodModel> _searchResults = const [];
  bool _isSearching = false;
  bool _hasSearched = false;

  /// Popular search suggestion chips defined in GDD 3.4.
  static const List<String> popularSuggestions = [
    'Rendang',
    'Rawon',
    'Gudeg',
    'Pempek',
    'Coto Makassar',
  ];

  SearchProvider({required LocalFoodSource foodSource})
      : _foodSource = foodSource;

  // --- Getters ---
  String get query => _query;
  List<FoodModel> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  bool get hasSearched => _hasSearched;

  /// Updates the query and schedules debounced execution (300ms).
  void onQueryChanged(String newQuery) {
    _query = newQuery;
    _debounceTimer?.cancel();

    final clean = newQuery.trim();
    if (clean.isEmpty) {
      _searchResults = const [];
      _isSearching = false;
      _hasSearched = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      await searchImmediate(clean);
    });
  }

  /// Executes immediate filtering without debounce delay.
  Future<void> searchImmediate(String query) async {
    _query = query;
    _debounceTimer?.cancel();
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) {
      _searchResults = const [];
      _isSearching = false;
      _hasSearched = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _hasSearched = true;
    notifyListeners();

    try {
      final allFoods = await _foodSource.loadFoods();
      _searchResults = allFoods.where((food) {
        final nameMatch = food.name.toLowerCase().contains(clean);
        final cityMatch = food.originCity.toLowerCase().contains(clean);
        final provinceMatch = food.originProvince.toLowerCase().contains(clean);
        final islandMatch = food.islandRegion.toLowerCase().contains(clean);
        final ingredientsMatch = food.ingredients.any(
          (ing) => ing.toLowerCase().contains(clean),
        );
        return nameMatch || cityMatch || provinceMatch || islandMatch || ingredientsMatch;
      }).toList(growable: false);
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// Resets search state and clears active query.
  void clearQuery() {
    _query = '';
    _searchResults = const [];
    _isSearching = false;
    _hasSearched = false;
    _debounceTimer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
