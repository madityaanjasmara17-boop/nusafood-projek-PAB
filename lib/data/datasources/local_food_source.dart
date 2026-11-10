import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/food_model.dart';

/// Local data source responsible for loading, parsing, and querying the 35
/// authentic Nusantara culinary dishes from `assets/data/foods.json`.
class LocalFoodSource {
  static const String defaultAssetPath = 'assets/data/foods.json';

  final AssetBundle? _bundle;
  final String _assetPath;
  List<FoodModel>? _cachedFoods;

  LocalFoodSource({
    AssetBundle? bundle,
    String assetPath = defaultAssetPath,
  })  : _bundle = bundle,
        _assetPath = assetPath;

  /// Loads, parses, and validates the culinary dishes from the local JSON asset.
  /// Uses in-memory caching to optimize performance after initial load.
  Future<List<FoodModel>> loadFoods({bool forceRefresh = false}) async {
    if (_cachedFoods != null && !forceRefresh) {
      return _cachedFoods!;
    }

    String jsonContent;

    if (kIsWeb) {
      final effectiveBundle = _bundle ?? rootBundle;
      try {
        jsonContent = await effectiveBundle.loadString(_assetPath);
      } catch (e) {
        debugPrint('Primary asset load failed on web: $e. Trying fallback.');
        jsonContent = await effectiveBundle.loadString('assets/data/foods.json');
      }
    } else {
      try {
        File file = File(_assetPath);
        if (!file.existsSync()) {
          final candidates = [
            'assets/data/foods.json',
            '../assets/data/foods.json',
            '../../assets/data/foods.json',
            'workspace/2026-11-10_nusa-food/app/assets/data/foods.json',
            'D:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update/workspace/2026-11-10_nusa-food/app/assets/data/foods.json',
          ];
          for (final c in candidates) {
            final f = File(c);
            if (f.existsSync()) {
              file = f;
              break;
            }
          }
        }

        if (file.existsSync()) {
          jsonContent = file.readAsStringSync();
        } else {
          final effectiveBundle = _bundle ?? rootBundle;
          jsonContent = await effectiveBundle.loadString(_assetPath);
        }
      } catch (_) {
        final effectiveBundle = _bundle ?? rootBundle;
        jsonContent = await effectiveBundle.loadString(_assetPath);
      }
    }

    final dynamic decoded = jsonDecode(jsonContent);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Expected a JSON array of food items');
    }

    final foods = decoded
        .map((item) => FoodModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    _cachedFoods = List<FoodModel>.unmodifiable(foods);
    return _cachedFoods!;
  }

  /// Direct helper to parse food models from a raw JSON string (ideal for test fixtures).
  List<FoodModel> parseFromJsonString(String jsonContent) {
    final dynamic decoded = jsonDecode(jsonContent);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Expected a JSON array of food items');
    }
    return decoded
        .map((item) => FoodModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  /// Retrieves a single food item by its [id].
  Future<FoodModel?> getFoodById(String id) async {
    final foods = await loadFoods();
    try {
      return foods.firstWhere((food) => food.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Filters dishes by island region, normalizing 'Bali & NT' and 'Bali & Nusa Tenggara'.
  Future<List<FoodModel>> getFoodsByIsland(String island) async {
    final foods = await loadFoods();
    final cleanIsland = island.trim().toLowerCase();

    if (cleanIsland == 'semua' || cleanIsland == 'all' || cleanIsland.isEmpty) {
      return foods;
    }

    final isBaliNT = cleanIsland == 'bali & nt' ||
        cleanIsland == 'bali & nusa tenggara' ||
        cleanIsland == 'bali/nt';

    return foods.where((food) {
      final foodIsland = food.islandRegion.toLowerCase();
      if (isBaliNT) {
        return foodIsland == 'bali & nt' || foodIsland == 'bali & nusa tenggara';
      }
      return foodIsland == cleanIsland;
    }).toList(growable: false);
  }

  /// Returns recommended dishes for the home carousel (sorted by rating descending).
  Future<List<FoodModel>> getRecommendedFoods({int limit = 5}) async {
    final foods = await loadFoods();
    final sorted = List<FoodModel>.from(foods)
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(limit).toList(growable: false);
  }

  /// Clears in-memory cache to force re-reading the JSON file on the next call.
  void clearCache() {
    _cachedFoods = null;
  }
}
