import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_food/data/models/food_model.dart';

void main() {
  group('Empirical Challenge - Milestone 1 Verification Harness', () {
    const validIslandRegions = {
      'Sumatera',
      'Jawa',
      'Kalimantan',
      'Sulawesi',
      'Bali & NT',
      'Maluku & Papua',
    };

    const validCategories = {
      'Makanan Berat',
      'Jajanan Khas',
      'Kue Tradisional',
      'Seafood',
      'Makanan Tradisional',
      'Kudapan Manis',
    };

    late List<dynamic> rawJsonList;
    late File jsonFile;

    setUpAll(() async {
      jsonFile = File('assets/data/foods.json');
      expect(
        jsonFile.existsSync(),
        isTrue,
        reason: 'CRITICAL: assets/data/foods.json does not physically exist!',
      );

      final content = await jsonFile.readAsString();
      expect(content.trim().isNotEmpty, isTrue);

      final decoded = jsonDecode(content);
      expect(decoded, isA<List<dynamic>>());
      rawJsonList = decoded as List<dynamic>;
    });

    test('CHALLENGE 1: Total dish count is exactly 35', () {
      expect(
        rawJsonList.length,
        equals(35),
        reason: 'Dataset must contain exactly 35 dishes as per GDD/PRD specifications. Found: ${rawJsonList.length}',
      );
    });

    test('CHALLENGE 2: All 35 dishes parse cleanly into FoodModel without runtime exceptions', () {
      final models = <FoodModel>[];
      for (var i = 0; i < rawJsonList.length; i++) {
        final raw = rawJsonList[i];
        expect(raw, isA<Map<String, dynamic>>(), reason: 'Item index $i is not a JSON Map');

        try {
          final model = FoodModel.fromJson(raw as Map<String, dynamic>);
          expect(model.id.isNotEmpty, isTrue, reason: 'Dish #$i has empty ID');
          expect(model.name.isNotEmpty, isTrue, reason: 'Dish #$i (${model.id}) has empty name');
          models.add(model);
        } catch (e, st) {
          fail('Failed to parse dish at index $i: $e\n$st');
        }
      }
      expect(models.length, equals(35));
    });

    test('CHALLENGE 3: All 35 dishes have unique IDs and unique dish names', () {
      final seenIds = <String>{};
      final seenNames = <String>{};

      for (var i = 0; i < rawJsonList.length; i++) {
        final model = FoodModel.fromJson(rawJsonList[i] as Map<String, dynamic>);

        expect(
          seenIds.contains(model.id),
          isFalse,
          reason: 'Duplicate dish ID detected: "${model.id}" at index $i (Dish: "${model.name}")',
        );
        seenIds.add(model.id);

        expect(
          seenNames.contains(model.name.toLowerCase().trim()),
          isFalse,
          reason: 'Duplicate dish name detected: "${model.name}" at index $i',
        );
        seenNames.add(model.name.toLowerCase().trim());
      }
      expect(seenIds.length, equals(35));
    });

    test('CHALLENGE 4: All 35 imagePath files physically exist on disk and have non-zero size', () {
      final imagePaths = <String>{};

      for (var i = 0; i < rawJsonList.length; i++) {
        final model = FoodModel.fromJson(rawJsonList[i] as Map<String, dynamic>);

        expect(
          model.imagePath.trim().isNotEmpty,
          isTrue,
          reason: 'Dish "${model.name}" has empty imagePath',
        );

        // Path must start with assets/images/
        expect(
          model.imagePath.startsWith('assets/images/'),
          isTrue,
          reason: 'Dish "${model.name}" imagePath must start with "assets/images/". Found: "${model.imagePath}"',
        );

        final file = File(model.imagePath);
        expect(
          file.existsSync(),
          isTrue,
          reason: 'Physical image file does NOT exist on disk: "${model.imagePath}" for dish "${model.name}"',
        );

        final fileSize = file.lengthSync();
        expect(
          fileSize > 1024,
          isTrue,
          reason: 'Image file "${model.imagePath}" is unexpectedly small ($fileSize bytes) or empty',
        );

        imagePaths.add(model.imagePath);
      }

      expect(imagePaths.length, equals(35), reason: 'Every dish must have a unique image path');
    });

    test('CHALLENGE 5: Ratings are strictly bounded between 1.0 and 5.0 (inclusive)', () {
      for (var i = 0; i < rawJsonList.length; i++) {
        final model = FoodModel.fromJson(rawJsonList[i] as Map<String, dynamic>);
        expect(
          model.rating >= 1.0 && model.rating <= 5.0,
          isTrue,
          reason: 'Dish "${model.name}" rating out of bounds [1.0, 5.0]: ${model.rating}',
        );
        expect(
          model.rating.isNaN,
          isFalse,
          reason: 'Dish "${model.name}" rating is NaN',
        );
        expect(
          model.rating.isInfinite,
          isFalse,
          reason: 'Dish "${model.name}" rating is Infinite',
        );
      }
    });

    test('CHALLENGE 6: Island regions strictly match the 6 specified geographic regions', () {
      final regionDistribution = <String, int>{};

      for (var i = 0; i < rawJsonList.length; i++) {
        final model = FoodModel.fromJson(rawJsonList[i] as Map<String, dynamic>);
        expect(
          validIslandRegions.contains(model.islandRegion),
          isTrue,
          reason: 'Dish "${model.name}" has invalid islandRegion: "${model.islandRegion}". Expected one of: $validIslandRegions',
        );

        regionDistribution[model.islandRegion] = (regionDistribution[model.islandRegion] ?? 0) + 1;
      }

      // Verify all 6 regions are represented
      for (final region in validIslandRegions) {
        expect(
          regionDistribution.containsKey(region),
          isTrue,
          reason: 'Region "$region" has ZERO dishes represented in the dataset!',
        );
        expect(
          regionDistribution[region]! > 0,
          isTrue,
          reason: 'Region "$region" count must be > 0. Found: ${regionDistribution[region]}',
        );
      }
    });

    test('CHALLENGE 7: Categories strictly conform to recognized valid categories', () {
      final categoryDistribution = <String, int>{};

      for (var i = 0; i < rawJsonList.length; i++) {
        final model = FoodModel.fromJson(rawJsonList[i] as Map<String, dynamic>);
        expect(
          validCategories.contains(model.category),
          isTrue,
          reason: 'Dish "${model.name}" has invalid category: "${model.category}". Expected one of: $validCategories',
        );
        categoryDistribution[model.category] = (categoryDistribution[model.category] ?? 0) + 1;
      }

      expect(categoryDistribution.keys.length, equals(6));
    });

    test('CHALLENGE 8: Ingredients list is non-empty, contains no blank strings, and has reasonable depth', () {
      for (var i = 0; i < rawJsonList.length; i++) {
        final model = FoodModel.fromJson(rawJsonList[i] as Map<String, dynamic>);

        expect(
          model.ingredients.isNotEmpty,
          isTrue,
          reason: 'Dish "${model.name}" has empty ingredients list',
        );

        expect(
          model.ingredients.length >= 3,
          isTrue,
          reason: 'Dish "${model.name}" has too few ingredients (${model.ingredients.length}). Expected at least 3.',
        );

        for (var j = 0; j < model.ingredients.length; j++) {
          final ing = model.ingredients[j];
          expect(
            ing.trim().isNotEmpty,
            isTrue,
            reason: 'Dish "${model.name}" ingredient #$j is blank or whitespace',
          );
        }
      }
    });

    test('CHALLENGE 9: Recipe steps list is non-empty, contains no blank strings, and has sequential instructions', () {
      for (var i = 0; i < rawJsonList.length; i++) {
        final model = FoodModel.fromJson(rawJsonList[i] as Map<String, dynamic>);

        expect(
          model.recipeSteps.isNotEmpty,
          isTrue,
          reason: 'Dish "${model.name}" has empty recipeSteps list',
        );

        expect(
          model.recipeSteps.length >= 3,
          isTrue,
          reason: 'Dish "${model.name}" has too few recipe steps (${model.recipeSteps.length}). Expected at least 3.',
        );

        for (var j = 0; j < model.recipeSteps.length; j++) {
          final step = model.recipeSteps[j];
          expect(
            step.trim().isNotEmpty,
            isTrue,
            reason: 'Dish "${model.name}" recipe step #$j is blank or whitespace',
          );
        }
      }
    });

    test('CHALLENGE 10: Taste characteristics list is non-empty and contains non-blank tags', () {
      for (var i = 0; i < rawJsonList.length; i++) {
        final model = FoodModel.fromJson(rawJsonList[i] as Map<String, dynamic>);

        expect(
          model.tasteCharacteristics.isNotEmpty,
          isTrue,
          reason: 'Dish "${model.name}" has empty tasteCharacteristics list',
        );

        for (var j = 0; j < model.tasteCharacteristics.length; j++) {
          final taste = model.tasteCharacteristics[j];
          expect(
            taste.trim().isNotEmpty,
            isTrue,
            reason: 'Dish "${model.name}" taste characteristic #$j is blank',
          );
        }
      }
    });

    test('CHALLENGE 11: Text metadata (originCity, originProvince, description, history) are detailed and non-empty', () {
      for (var i = 0; i < rawJsonList.length; i++) {
        final model = FoodModel.fromJson(rawJsonList[i] as Map<String, dynamic>);

        expect(model.originCity.trim().isNotEmpty, isTrue, reason: 'Dish "${model.name}" originCity empty');
        expect(model.originProvince.trim().isNotEmpty, isTrue, reason: 'Dish "${model.name}" originProvince empty');
        expect(
          model.description.trim().length >= 20,
          isTrue,
          reason: 'Dish "${model.name}" description is too brief (${model.description.length} chars)',
        );
        expect(
          model.history.trim().length >= 30,
          isTrue,
          reason: 'Dish "${model.name}" history is too brief (${model.history.length} chars)',
        );

        if (model.funFact != null) {
          expect(
            model.funFact!.trim().isNotEmpty,
            isTrue,
            reason: 'Dish "${model.name}" funFact is empty string instead of null',
          );
        }
      }
    });

    test('CHALLENGE 12: Full JSON round-trip serialization symmetry across all 35 models', () {
      for (var i = 0; i < rawJsonList.length; i++) {
        final original = FoodModel.fromJson(rawJsonList[i] as Map<String, dynamic>);
        final serialized = original.toJson();
        final reconstructed = FoodModel.fromJson(serialized);

        expect(
          reconstructed,
          equals(original),
          reason: 'Serialization symmetry failed for dish "${original.name}" (ID: ${original.id})',
        );
        expect(
          reconstructed.hashCode,
          equals(original.hashCode),
          reason: 'HashCode symmetry failed for dish "${original.name}"',
        );
        expect(
          reconstructed.isValid,
          isTrue,
          reason: 'Reconstructed model isValid is false for dish "${original.name}"',
        );
      }
    });
  });
}
