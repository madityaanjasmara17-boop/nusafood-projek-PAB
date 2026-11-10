import 'package:flutter/foundation.dart';

/// Represents a traditional Indonesian culinary dish in the Nusa Food catalog.
@immutable
class FoodModel {
  final String id;
  final String name;
  final String originCity;
  final String originProvince;
  final String islandRegion;
  final String category;
  final String imagePath;
  final double rating;
  final String description;
  final String history;
  final List<String> tasteCharacteristics;
  final List<String> ingredients;
  final List<String> recipeSteps;
  final String? funFact;

  const FoodModel({
    required this.id,
    required this.name,
    required this.originCity,
    required this.originProvince,
    required this.islandRegion,
    required this.category,
    required this.imagePath,
    required this.rating,
    required this.description,
    required this.history,
    required this.tasteCharacteristics,
    required this.ingredients,
    required this.recipeSteps,
    this.funFact,
  });

  /// Valid island categories recognized by the application filter system.
  static const Set<String> validIslandRegions = {
    'Sumatera',
    'Jawa',
    'Kalimantan',
    'Sulawesi',
    'Bali & NT',
    'Bali & Nusa Tenggara',
    'Maluku & Papua',
  };

  /// Valid culinary categories recognized across the application.
  static const Set<String> validCategories = {
    'Makanan Berat',
    'Jajanan Khas',
    'Kue Tradisional',
    'Seafood',
    'Makanan Tradisional',
    'Kudapan Manis',
  };

  /// Constructs a [FoodModel] from a JSON map with defensive type parsing.
  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      originCity: (json['originCity'] ?? json['city']) as String? ?? '',
      originProvince: (json['originProvince'] ?? json['province']) as String? ?? '',
      islandRegion: json['islandRegion'] as String? ?? '',
      category: json['category'] as String? ?? '',
      imagePath: json['imagePath'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      history: json['history'] as String? ?? '',
      tasteCharacteristics: (json['tasteCharacteristics'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      ingredients: (json['ingredients'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      recipeSteps: (json['recipeSteps'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      funFact: json['funFact'] as String?,
    );
  }

  /// Serializes the [FoodModel] into a standard JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'originCity': originCity,
      'originProvince': originProvince,
      'islandRegion': islandRegion,
      'category': category,
      'imagePath': imagePath,
      'rating': rating,
      'description': description,
      'history': history,
      'tasteCharacteristics': tasteCharacteristics,
      'ingredients': ingredients,
      'recipeSteps': recipeSteps,
      'funFact': funFact,
    };
  }

  /// Returns a copy of this [FoodModel] with the specified fields replaced.
  /// Pass [clearFunFact: true] to explicitly set [funFact] to null.
  FoodModel copyWith({
    String? id,
    String? name,
    String? originCity,
    String? originProvince,
    String? islandRegion,
    String? category,
    String? imagePath,
    double? rating,
    String? description,
    String? history,
    List<String>? tasteCharacteristics,
    List<String>? ingredients,
    List<String>? recipeSteps,
    String? funFact,
    bool clearFunFact = false,
  }) {
    return FoodModel(
      id: id ?? this.id,
      name: name ?? this.name,
      originCity: originCity ?? this.originCity,
      originProvince: originProvince ?? this.originProvince,
      islandRegion: islandRegion ?? this.islandRegion,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      rating: rating ?? this.rating,
      description: description ?? this.description,
      history: history ?? this.history,
      tasteCharacteristics: tasteCharacteristics != null
          ? List<String>.unmodifiable(tasteCharacteristics)
          : this.tasteCharacteristics,
      ingredients: ingredients != null
          ? List<String>.unmodifiable(ingredients)
          : this.ingredients,
      recipeSteps: recipeSteps != null
          ? List<String>.unmodifiable(recipeSteps)
          : this.recipeSteps,
      funFact: clearFunFact ? null : (funFact ?? this.funFact),
    );
  }

  /// Validates model field constraints according to GDD & QA criteria.
  bool get isValid {
    return id.isNotEmpty &&
        name.isNotEmpty &&
        originCity.isNotEmpty &&
        originProvince.isNotEmpty &&
        validIslandRegions.contains(islandRegion) &&
        validCategories.contains(category) &&
        imagePath.isNotEmpty &&
        rating >= 1.0 &&
        rating <= 5.0 &&
        description.isNotEmpty &&
        history.isNotEmpty &&
        tasteCharacteristics.isNotEmpty &&
        ingredients.isNotEmpty &&
        recipeSteps.isNotEmpty;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FoodModel &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.name == name &&
        other.originCity == originCity &&
        other.originProvince == originProvince &&
        other.islandRegion == islandRegion &&
        other.category == category &&
        other.imagePath == imagePath &&
        other.rating == rating &&
        other.description == description &&
        other.history == history &&
        listEquals(other.tasteCharacteristics, tasteCharacteristics) &&
        listEquals(other.ingredients, ingredients) &&
        listEquals(other.recipeSteps, recipeSteps) &&
        other.funFact == funFact;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      originCity,
      originProvince,
      islandRegion,
      category,
      imagePath,
      rating,
      description,
      history,
      Object.hashAll(tasteCharacteristics),
      Object.hashAll(ingredients),
      Object.hashAll(recipeSteps),
      funFact,
    );
  }

  @override
  String toString() {
    return 'FoodModel(id: $id, name: $name, origin: $originCity, $originProvince, island: $islandRegion, rating: $rating)';
  }
}
