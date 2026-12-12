import 'package:flutter/foundation.dart';

/// A traditional Indonesian culinary dish in the Nusa Food catalog.
///
/// Stores metadata, sensory profile, ingredients, recipe steps, and optional
/// gallery media used across the home, search, favorite, and detail screens.
@immutable
class FoodModel {
  /// The unique identifier of this dish.
  final String id;

  /// The display name of this dish.
  final String name;

  /// The city of origin for this dish.
  final String originCity;

  /// The province of origin for this dish.
  final String originProvince;

  /// The Indonesian archipelago region where this dish originates.
  final String islandRegion;

  /// The culinary category of this dish.
  final String category;

  /// The local asset path for the primary photo of this dish.
  final String imagePath;

  /// The community rating of this dish on a 1.0 to 5.0 scale.
  final double rating;

  /// The narrative description of this dish and its flavor profile.
  final String description;

  /// The historical and cultural background of this dish.
  final String history;

  /// The sensory taste tags that characterize this dish.
  final List<String> tasteCharacteristics;

  /// The list of primary ingredients and spices required for this dish.
  final List<String> ingredients;

  /// The ordered preparation and cooking steps for this dish.
  final List<String> recipeSteps;

  /// An optional cultural trivia or fun fact about this dish.
  final String? funFact;

  /// The recommended serving or culinary hunting hours for this dish.
  final String servingHours;

  /// Optional remote image URLs displayed inside the detail photo gallery.
  final List<String> galleryUrls;

  /// Creates a [FoodModel] instance with all required culinary attributes.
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
    this.servingHours = 'Setiap hari, 08.00 - 21.00 WIB',
    this.galleryUrls = const [],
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

  /// Constructs a [FoodModel] from a JSON [json] map with defensive parsing.
  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      originCity: (json['originCity'] ?? json['city']) as String? ?? '',
      originProvince:
          (json['originProvince'] ?? json['province']) as String? ?? '',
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
      servingHours: json['servingHours'] as String? ??
          'Setiap hari, 08.00 - 21.00 WIB',
      galleryUrls: (json['galleryUrls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  /// Serializes this [FoodModel] into a standard JSON map.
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
      if (servingHours != 'Setiap hari, 08.00 - 21.00 WIB')
        'servingHours': servingHours,
      if (galleryUrls.isNotEmpty) 'galleryUrls': galleryUrls,
    };
  }

  /// Returns a copy of this [FoodModel] with the specified fields replaced.
  ///
  /// Pass `clearFunFact: true` to explicitly set [funFact] to `null`.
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
    String? servingHours,
    List<String>? galleryUrls,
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
      servingHours: servingHours ?? this.servingHours,
      galleryUrls: galleryUrls != null
          ? List<String>.unmodifiable(galleryUrls)
          : this.galleryUrls,
    );
  }

  /// Whether this [FoodModel] satisfies all catalog validation constraints.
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
        other.funFact == funFact &&
        other.servingHours == servingHours &&
        listEquals(other.galleryUrls, galleryUrls);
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
      servingHours,
      Object.hashAll(galleryUrls),
    );
  }

  @override
  String toString() {
    return 'FoodModel(id: $id, name: $name, origin: $originCity, $originProvince, island: $islandRegion, rating: $rating)';
  }
}
