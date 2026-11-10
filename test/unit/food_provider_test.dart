import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_food/data/datasources/local_food_source.dart';
import 'package:nusa_food/logic/food_provider.dart';

void main() {
  group('LocalFoodSource & FoodProvider Unit Tests', () {
    late LocalFoodSource foodSource;
    late FoodProvider foodProvider;

    setUp(() {
      foodSource = LocalFoodSource();
      foodProvider = FoodProvider(foodSource: foodSource);
    });

    group('1. Dataset Ingestion & Catalog Completeness (35 Authentic Dishes)', () {
      test('physical assets/data/foods.json exists and contains exactly 35 items', () async {
        final file = File('assets/data/foods.json');
        expect(file.existsSync(), isTrue, reason: 'assets/data/foods.json must exist in project root');

        final foods = await foodSource.loadFoods();
        expect(foods.length, equals(35), reason: 'Canonical catalog must contain exactly 35 authentic dishes');
      });

      test('loadFoods populates provider allFoods and completes loading state', () async {
        expect(foodProvider.isLoading, isFalse);
        expect(foodProvider.allFoods, isEmpty);

        final future = foodProvider.loadFoods();
        await future;

        expect(foodProvider.isLoading, isFalse);
        expect(foodProvider.allFoods.length, equals(35));
        expect(foodProvider.errorMessage, isNull);
      });

      test('every ingested food item has valid domain attributes and unique ID', () async {
        final foods = await foodSource.loadFoods();
        final ids = <String>{};

        for (final food in foods) {
          expect(food.id.trim(), isNotEmpty);
          expect(ids.contains(food.id), isFalse, reason: 'Duplicate ID detected: ${food.id}');
          ids.add(food.id);

          expect(food.name.trim(), isNotEmpty);
          expect(food.originCity.trim(), isNotEmpty);
          expect(food.originProvince.trim(), isNotEmpty);
          expect(food.islandRegion.trim(), isNotEmpty);
          expect(food.category.trim(), isNotEmpty);
          expect(food.imagePath.trim(), isNotEmpty);
          expect(food.rating, inInclusiveRange(4.0, 5.0));
          expect(food.description.trim(), isNotEmpty);
          expect(food.history.trim(), isNotEmpty);
          expect(food.tasteCharacteristics, isNotEmpty);
          expect(food.ingredients, isNotEmpty);
          expect(food.recipeSteps, isNotEmpty);
        }

        expect(ids.length, equals(35));
      });
    });

    group('2. Island Category Filtering & Alias Normalization (QA-03)', () {
      setUp(() async {
        await foodProvider.loadFoods();
      });

      test('default island filter "Semua" returns all 35 dishes', () {
        expect(foodProvider.selectedIsland, equals('Semua'));
        expect(foodProvider.filteredFoods.length, equals(35));
      });

      test('filtering by "Sumatera" returns only dishes from Sumatera island', () {
        final stopwatch = Stopwatch()..start();
        foodProvider.selectIsland('Sumatera');
        stopwatch.stop();

        expect(foodProvider.selectedIsland, equals('Sumatera'));
        expect(foodProvider.filteredFoods.isNotEmpty, isTrue);
        for (final food in foodProvider.filteredFoods) {
          expect(food.islandRegion, equals('Sumatera'));
        }
        expect(stopwatch.elapsedMilliseconds, lessThan(50), reason: 'Filter must resolve in < 50ms');
      });

      test('filtering by "Jawa" returns only dishes from Jawa island', () {
        foodProvider.selectIsland('Jawa');
        expect(foodProvider.filteredFoods.isNotEmpty, isTrue);
        for (final food in foodProvider.filteredFoods) {
          expect(food.islandRegion, equals('Jawa'));
        }
      });

      test('filtering by "Kalimantan" returns only dishes from Kalimantan island', () {
        foodProvider.selectIsland('Kalimantan');
        expect(foodProvider.filteredFoods.isNotEmpty, isTrue);
        for (final food in foodProvider.filteredFoods) {
          expect(food.islandRegion, equals('Kalimantan'));
        }
      });

      test('filtering by "Sulawesi" returns only dishes from Sulawesi island', () {
        foodProvider.selectIsland('Sulawesi');
        expect(foodProvider.filteredFoods.isNotEmpty, isTrue);
        for (final food in foodProvider.filteredFoods) {
          expect(food.islandRegion, equals('Sulawesi'));
        }
      });

      test('filtering by "Bali & Nusa Tenggara" matches alias "Bali & NT"', () {
        foodProvider.selectIsland('Bali & Nusa Tenggara');
        final countFull = foodProvider.filteredFoods.length;
        expect(countFull, greaterThan(0));

        foodProvider.selectIsland('Bali & NT');
        final countAlias = foodProvider.filteredFoods.length;
        expect(countAlias, equals(countFull), reason: 'Aliases must resolve to identical item counts');
      });

      test('filtering by "Maluku & Papua" returns only dishes from Maluku & Papua', () {
        foodProvider.selectIsland('Maluku & Papua');
        expect(foodProvider.filteredFoods.isNotEmpty, isTrue);
        for (final food in foodProvider.filteredFoods) {
          expect(food.islandRegion, equals('Maluku & Papua'));
        }
      });

      test('sum of dishes across all 6 distinct island regions equals exactly 35', () {
        final islandChips = [
          'Sumatera',
          'Jawa',
          'Kalimantan',
          'Sulawesi',
          'Bali & Nusa Tenggara',
          'Maluku & Papua',
        ];

        var totalCount = 0;
        final seenIds = <String>{};

        for (final island in islandChips) {
          foodProvider.selectIsland(island);
          final items = foodProvider.filteredFoods;
          totalCount += items.length;
          for (final item in items) {
            seenIds.add(item.id);
          }
        }

        expect(totalCount, equals(35), reason: 'Sum of all island regions must equal 35');
        expect(seenIds.length, equals(35), reason: 'No dish can overlap across multiple island regions');
      });

      test('resetFilters restores "Semua" and renders all 35 dishes', () {
        foodProvider.selectIsland('Sumatera');
        expect(foodProvider.filteredFoods.length, lessThan(35));

        foodProvider.resetFilters();
        expect(foodProvider.selectedIsland, equals('Semua'));
        expect(foodProvider.filteredFoods.length, equals(35));
      });
    });

    group('3. Curated Recommendations Carousel Selection', () {
      test('loadFoods curates top 5 rated dishes in recommendedFoods sorted descending', () async {
        await foodProvider.loadFoods();

        final recommendations = foodProvider.recommendedFoods;
        expect(recommendations.length, equals(5));

        // Verify sorted descending by rating
        for (var i = 0; i < recommendations.length - 1; i++) {
          expect(
            recommendations[i].rating,
            greaterThanOrEqualTo(recommendations[i + 1].rating),
            reason: 'Recommendations must be sorted descending by rating',
          );
        }

        // Ratings must be among highest in catalog (>= 4.8)
        for (final food in recommendations) {
          expect(food.rating, greaterThanOrEqualTo(4.8));
        }
      });
    });

    group('4. Food Lookup Utilities', () {
      setUp(() async {
        await foodProvider.loadFoods();
      });

      test('getFoodById returns correct FoodModel for existing ID', () {
        final food1 = foodProvider.getFoodById('1');
        expect(food1, isNotNull);
        expect(food1!.name, equals('Mie Aceh'));

        final food2 = foodProvider.getFoodById('2');
        expect(food2, isNotNull);
        expect(food2!.name, equals('Bika Ambon'));

        final food3 = foodProvider.getFoodById('3');
        expect(food3, isNotNull);
        expect(food3!.name, equals('Rendang Daging'));
      });

      test('getFoodById returns null for non-existent ID', () {
        final unknown = foodProvider.getFoodById('non_existent_999');
        expect(unknown, isNull);
      });
    });
  });
}
