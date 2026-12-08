import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/datasources/local_food_source.dart';
import '../data/models/food_model.dart';

/// State management provider for debounced multi-parameter culinary search
/// with persistent recent search history.
class SearchProvider extends ChangeNotifier {
  final LocalFoodSource _foodSource;
  Timer? _debounceTimer;

  static const String _keyRecentSearches = 'nusa_food_recent_searches';
  static const int _maxRecentSearches = 6;

  String _query = '';
  List<FoodModel> _searchResults = const [];
  List<String> _recentSearches = [];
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

  /// Quick taste & ingredient discovery chips for effortless browsing.
  static const List<String> quickSpiceTags = [
    'Pedas',
    'Gurih',
    'Manis',
    'Santan',
    'Kunyit',
    'Seafood',
  ];

  SearchProvider({required LocalFoodSource foodSource})
      : _foodSource = foodSource {
    _loadRecentSearches();
  }

  // --- Getters ---
  String get query => _query;
  List<FoodModel> get searchResults => _searchResults;
  List<String> get recentSearches => List<String>.unmodifiable(_recentSearches);
  bool get isSearching => _isSearching;
  bool get hasSearched => _hasSearched;

  Future<void> _loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_keyRecentSearches);
      if (saved != null && saved.isNotEmpty) {
        _recentSearches = List<String>.from(saved.take(_maxRecentSearches));
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyRecentSearches, _recentSearches);
    } catch (_) {}
  }

  /// Records a search term into recent search history.
  void addRecentSearch(String term) {
    final trimmed = term.trim();
    if (trimmed.length < 2) return;
    _recentSearches.removeWhere(
      (item) => item.toLowerCase() == trimmed.toLowerCase(),
    );
    _recentSearches.insert(0, trimmed);
    if (_recentSearches.length > _maxRecentSearches) {
      _recentSearches = _recentSearches.sublist(0, _maxRecentSearches);
    }
    _saveRecentSearches();
    notifyListeners();
  }

  /// Removes a single term from recent search history.
  void removeRecentSearch(String term) {
    _recentSearches.remove(term);
    _saveRecentSearches();
    notifyListeners();
  }

  /// Clears all recent search history.
  void clearRecentSearches() {
    if (_recentSearches.isEmpty) return;
    _recentSearches.clear();
    _saveRecentSearches();
    notifyListeners();
  }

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
      await searchImmediate(clean, recordHistory: false);
    });
  }

  /// Executes immediate filtering without debounce delay.
  Future<void> searchImmediate(
    String query, {
    bool recordHistory = true,
  }) async {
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
        final categoryMatch = food.category.toLowerCase().contains(clean);
        final tasteMatch = food.tasteCharacteristics.any(
          (t) => t.toLowerCase().contains(clean),
        );
        final ingredientsMatch = food.ingredients.any(
          (ing) => ing.toLowerCase().contains(clean),
        );
        return nameMatch ||
            cityMatch ||
            provinceMatch ||
            islandMatch ||
            categoryMatch ||
            tasteMatch ||
            ingredientsMatch;
      }).toList(growable: false);

      if (recordHistory && _searchResults.isNotEmpty) {
        addRecentSearch(query.trim());
      }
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
