import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_food/data/models/food_model.dart';

void main() {
  group('FoodModel Unit Tests', () {
    // Standard mock food JSON matching the 35 authentic dishes specification
    final Map<String, dynamic> validFoodJson = {
      'id': '1',
      'name': 'Mie Aceh',
      'originCity': 'Banda Aceh',
      'originProvince': 'Aceh',
      'islandRegion': 'Sumatera',
      'category': 'Makanan Berat',
      'imagePath': 'assets/images/WhatsApp Image 2026-10-30 at 18.46.39.jpeg',
      'rating': 4.9,
      'description':
          'Mie kuning tebal dengan bumbu kari pedas kaya rempah disajikan bersama udang atau daging dan acar mentimun.',
      'history':
          'Mie Aceh mencerminkan pengaruh budaya masa lampau di tanah Rencong, memadukan cita rasa kari khas India dengan mie kuning bertekstur kenyal pengaruh Tiongkok.',
      'tasteCharacteristics': ['Pedas', 'Gurih', 'Kaya Rempah'],
      'ingredients': [
        'Mie Kuning Basah',
        'Daging Sapi',
        'Udang Basah',
        'Bawang Merah',
        'Bawang Putih',
        'Kapulaga',
        'Bunga Lawang',
        'Kayu Manis',
        'Cabai Merah',
      ],
      'recipeSteps': [
        'Haluskan bumbu rempah seperti cabai, bawang merah, bawang putih, dan rempah aromatik.',
        'Tumis bumbu halus dengan sedikit minyak hingga harum dan matang sempurna.',
        'Masukkan irisan daging sapi dan udang, aduk hingga berubah warna.',
        'Tuangkan sedikit kaldu sapi, lalu masukkan mie kuning dan sayuran.',
        'Masak hingga kuah meresap dan bumbu kari menyelimuti seluruh untaian mie.',
      ],
      'funFact':
          'Mie Aceh memiliki tiga varian penyajian tradisional: goreng kering, kuah basah (becek), dan kuah sup kari kental.',
    };

    group('1. JSON Deserialization (fromJson)', () {
      test('should deserialize a fully populated valid JSON map into a FoodModel', () {
        final model = FoodModel.fromJson(validFoodJson);

        expect(model.id, '1');
        expect(model.name, 'Mie Aceh');
        expect(model.originCity, 'Banda Aceh');
        expect(model.originProvince, 'Aceh');
        expect(model.islandRegion, 'Sumatera');
        expect(model.category, 'Makanan Berat');
        expect(model.imagePath, 'assets/images/WhatsApp Image 2026-10-30 at 18.46.39.jpeg');
        expect(model.rating, 4.9);
        expect(model.description, contains('Mie kuning tebal'));
        expect(model.history, contains('pengaruh budaya masa lampau'));
        expect(model.tasteCharacteristics, ['Pedas', 'Gurih', 'Kaya Rempah']);
        expect(model.ingredients.length, 9);
        expect(model.recipeSteps.length, 5);
        expect(model.funFact, contains('tiga varian penyajian'));
        expect(model.isValid, isTrue);
      });

      test('should support city and province alias keys in JSON', () {
        final aliasJson = {
          'id': '1',
          'name': 'Mie Aceh',
          'city': 'Banda Aceh',
          'province': 'Aceh',
          'islandRegion': 'Sumatera',
          'category': 'Makanan Berat',
          'imagePath': 'assets/images/WhatsApp Image 2026-10-30 at 18.46.39.jpeg',
          'rating': 4.9,
          'description': 'Desc',
          'history': 'History',
          'tasteCharacteristics': ['Pedas'],
          'ingredients': ['Mie'],
          'recipeSteps': ['Step 1'],
        };
        final model = FoodModel.fromJson(aliasJson);
        expect(model.originCity, 'Banda Aceh');
        expect(model.originProvince, 'Aceh');
      });

      test('should safely coerce integer ID to String', () {
        final jsonWithIntId = Map<String, dynamic>.from(validFoodJson);
        jsonWithIntId['id'] = 14;

        final model = FoodModel.fromJson(jsonWithIntId);
        expect(model.id, '14');
      });

      test('should safely coerce integer rating to double', () {
        final jsonWithIntRating = Map<String, dynamic>.from(validFoodJson);
        jsonWithIntRating['rating'] = 5;

        final model = FoodModel.fromJson(jsonWithIntRating);
        expect(model.rating, 5.0);
        expect(model.rating, isA<double>());
      });

      test('should handle null or omitted funFact gracefully', () {
        final jsonWithoutFunFact = Map<String, dynamic>.from(validFoodJson);
        jsonWithoutFunFact['funFact'] = null;

        final model = FoodModel.fromJson(jsonWithoutFunFact);
        expect(model.funFact, isNull);
        expect(model.isValid, isTrue);

        final jsonWithOmittedKey = Map<String, dynamic>.from(validFoodJson);
        jsonWithOmittedKey.remove('funFact');

        final modelOmitted = FoodModel.fromJson(jsonWithOmittedKey);
        expect(modelOmitted.funFact, isNull);
        expect(modelOmitted.isValid, isTrue);
      });

      test('should fallback missing list fields to empty lists', () {
        final jsonWithNullLists = Map<String, dynamic>.from(validFoodJson);
        jsonWithNullLists['tasteCharacteristics'] = null;
        jsonWithNullLists['ingredients'] = null;
        jsonWithNullLists['recipeSteps'] = null;

        final model = FoodModel.fromJson(jsonWithNullLists);
        expect(model.tasteCharacteristics, isEmpty);
        expect(model.ingredients, isEmpty);
        expect(model.recipeSteps, isEmpty);
        expect(model.isValid, isFalse); // Non-empty lists are required for valid model
      });
    });

    group('2. JSON Serialization (toJson)', () {
      test('should serialize FoodModel into Map containing all expected keys', () {
        final model = FoodModel.fromJson(validFoodJson);
        final jsonOutput = model.toJson();

        expect(jsonOutput['id'], '1');
        expect(jsonOutput['name'], 'Mie Aceh');
        expect(jsonOutput['originCity'], 'Banda Aceh');
        expect(jsonOutput['originProvince'], 'Aceh');
        expect(jsonOutput['islandRegion'], 'Sumatera');
        expect(jsonOutput['category'], 'Makanan Berat');
        expect(jsonOutput['imagePath'], 'assets/images/WhatsApp Image 2026-10-30 at 18.46.39.jpeg');
        expect(jsonOutput['rating'], 4.9);
        expect(jsonOutput['tasteCharacteristics'], ['Pedas', 'Gurih', 'Kaya Rempah']);
        expect(jsonOutput['ingredients'], isA<List>());
        expect(jsonOutput['recipeSteps'], isA<List>());
        expect(jsonOutput['funFact'], contains('tiga varian penyajian'));
      });

      test('should preserve null funFact in toJson output', () {
        final model = FoodModel.fromJson(validFoodJson).copyWith(clearFunFact: true);
        final jsonOutput = model.toJson();

        expect(jsonOutput.containsKey('funFact'), isTrue);
        expect(jsonOutput['funFact'], isNull);
      });
    });

    group('3. Serialization Round-Trip Symmetry', () {
      test('toJson -> fromJson should preserve exact object equality', () {
        final original = FoodModel.fromJson(validFoodJson);
        final serialized = original.toJson();
        final reconstructed = FoodModel.fromJson(serialized);

        expect(reconstructed, equals(original));
        expect(reconstructed.hashCode, equals(original.hashCode));
      });

      test('toJson -> fromJson with null funFact preserves object equality', () {
        final original = FoodModel.fromJson(validFoodJson).copyWith(clearFunFact: true);
        final serialized = original.toJson();
        final reconstructed = FoodModel.fromJson(serialized);

        expect(reconstructed, equals(original));
        expect(reconstructed.funFact, isNull);
        expect(reconstructed.hashCode, equals(original.hashCode));
      });

      test('jsonEncode -> jsonDecode -> fromJson preserves full data integrity', () {
        final original = FoodModel.fromJson(validFoodJson);
        final encodedString = jsonEncode(original.toJson());
        final decodedMap = jsonDecode(encodedString) as Map<String, dynamic>;
        final reconstructed = FoodModel.fromJson(decodedMap);

        expect(reconstructed, equals(original));
      });
    });

    group('4. Field Validations & Domain Invariants', () {
      test('should validate recognized island regions', () {
        final validIslands = [
          'Sumatera',
          'Jawa',
          'Kalimantan',
          'Sulawesi',
          'Bali & NT',
          'Bali & Nusa Tenggara',
          'Maluku & Papua',
        ];

        for (final island in validIslands) {
          final model = FoodModel.fromJson(validFoodJson).copyWith(islandRegion: island);
          expect(model.isValid, isTrue, reason: 'Island "$island" should be valid');
        }

        final invalidModel = FoodModel.fromJson(validFoodJson).copyWith(islandRegion: 'Antartika');
        expect(invalidModel.isValid, isFalse, reason: 'Unknown island should invalidate model');
      });

      test('should validate recognized categories', () {
        final validCats = [
          'Makanan Berat',
          'Jajanan Khas',
          'Kue Tradisional',
          'Seafood',
          'Makanan Tradisional',
          'Kudapan Manis',
        ];

        for (final cat in validCats) {
          final model = FoodModel.fromJson(validFoodJson).copyWith(category: cat);
          expect(model.isValid, isTrue, reason: 'Category "$cat" should be valid');
        }

        final invalidCategory = FoodModel.fromJson(validFoodJson).copyWith(category: 'Fast Food');
        expect(invalidCategory.isValid, isFalse);
      });

      test('should validate rating bounds (1.0 to 5.0)', () {
        final modelValidMin = FoodModel.fromJson(validFoodJson).copyWith(rating: 1.0);
        expect(modelValidMin.isValid, isTrue);

        final modelValidMax = FoodModel.fromJson(validFoodJson).copyWith(rating: 5.0);
        expect(modelValidMax.isValid, isTrue);

        final modelInvalidLow = FoodModel.fromJson(validFoodJson).copyWith(rating: 0.9);
        expect(modelInvalidLow.isValid, isFalse);

        final modelInvalidHigh = FoodModel.fromJson(validFoodJson).copyWith(rating: 5.1);
        expect(modelInvalidHigh.isValid, isFalse);
      });

      test('should require non-empty ingredients and recipe steps', () {
        final emptyIngredients = FoodModel.fromJson(validFoodJson).copyWith(ingredients: []);
        expect(emptyIngredients.isValid, isFalse);

        final emptySteps = FoodModel.fromJson(validFoodJson).copyWith(recipeSteps: []);
        expect(emptySteps.isValid, isFalse);

        final emptyTaste = FoodModel.fromJson(validFoodJson).copyWith(tasteCharacteristics: []);
        expect(emptyTaste.isValid, isFalse);
      });

      test('should require non-empty text properties', () {
        expect(FoodModel.fromJson(validFoodJson).copyWith(name: '').isValid, isFalse);
        expect(FoodModel.fromJson(validFoodJson).copyWith(originCity: '').isValid, isFalse);
        expect(FoodModel.fromJson(validFoodJson).copyWith(originProvince: '').isValid, isFalse);
        expect(FoodModel.fromJson(validFoodJson).copyWith(description: '').isValid, isFalse);
        expect(FoodModel.fromJson(validFoodJson).copyWith(history: '').isValid, isFalse);
        expect(FoodModel.fromJson(validFoodJson).copyWith(imagePath: '').isValid, isFalse);
      });
    });

    group('5. Value Equality and HashCode', () {
      test('two distinct instances with identical values and distinct lists evaluate to equal', () {
        const modelA = FoodModel(
          id: '1',
          name: 'Mie Aceh',
          originCity: 'Banda Aceh',
          originProvince: 'Aceh',
          islandRegion: 'Sumatera',
          category: 'Makanan Berat',
          imagePath: 'assets/images/image.jpeg',
          rating: 4.9,
          description: 'Desc',
          history: 'History',
          tasteCharacteristics: ['Pedas', 'Gurih'],
          ingredients: ['Mie', 'Daging'],
          recipeSteps: ['Step 1', 'Step 2'],
          funFact: 'Trivia',
        );

        final modelB = FoodModel(
          id: '1',
          name: 'Mie Aceh',
          originCity: 'Banda Aceh',
          originProvince: 'Aceh',
          islandRegion: 'Sumatera',
          category: 'Makanan Berat',
          imagePath: 'assets/images/image.jpeg',
          rating: 4.9,
          description: 'Desc',
          history: 'History',
          tasteCharacteristics: List<String>.from(['Pedas', 'Gurih']),
          ingredients: List<String>.from(['Mie', 'Daging']),
          recipeSteps: List<String>.from(['Step 1', 'Step 2']),
          funFact: 'Trivia',
        );

        expect(identical(modelA, modelB), isFalse);
        expect(modelA == modelB, isTrue);
        expect(modelA.hashCode, equals(modelB.hashCode));
      });

      test('modifying any property breaks equality', () {
        final modelA = FoodModel.fromJson(validFoodJson);
        final modelB = modelA.copyWith(name: 'Mie Aceh Spesial');

        expect(modelA == modelB, isFalse);
        expect(modelA.hashCode != modelB.hashCode, isTrue);
      });

      test('modifying a list item breaks equality', () {
        final modelA = FoodModel.fromJson(validFoodJson);
        final modelB = modelA.copyWith(
          tasteCharacteristics: ['Manis', 'Gurih'],
        );

        expect(modelA == modelB, isFalse);
      });
    });

    group('6. Immutability and copyWith', () {
      test('copyWith updates specified field while retaining all other values', () {
        final original = FoodModel.fromJson(validFoodJson);
        final updated = original.copyWith(rating: 5.0);

        expect(updated.rating, 5.0);
        expect(updated.name, original.name);
        expect(updated.id, original.id);
        expect(updated.ingredients, original.ingredients);
        expect(updated.funFact, original.funFact);
      });

      test('copyWith clearFunFact clears funFact while preserving others', () {
        final original = FoodModel.fromJson(validFoodJson);
        expect(original.funFact, isNotNull);

        final cleared = original.copyWith(clearFunFact: true);
        expect(cleared.funFact, isNull);
        expect(cleared.name, original.name);
      });
    });

    group('7. Physical foods.json Dataset Verification', () {
      test('loads and validates all 35 authentic dishes from assets/data/foods.json', () async {
        final file = File('assets/data/foods.json');
        expect(file.existsSync(), isTrue, reason: 'assets/data/foods.json must exist');

        final content = await file.readAsString();
        final rawList = jsonDecode(content) as List<dynamic>;

        expect(rawList.length, 35, reason: 'Dataset must contain exactly 35 dishes');

        final seenIds = <String>{};
        final islandCounts = <String, int>{};

        for (var i = 0; i < rawList.length; i++) {
          final itemJson = rawList[i] as Map<String, dynamic>;
          final food = FoodModel.fromJson(itemJson);

          expect(food.isValid, isTrue, reason: 'Dish #${i + 1} (${food.name}) failed validation');
          expect(seenIds.contains(food.id), isFalse, reason: 'Duplicate ID: ${food.id}');
          seenIds.add(food.id);

          islandCounts[food.islandRegion] = (islandCounts[food.islandRegion] ?? 0) + 1;

          // Verify image file physically exists in assets/images/
          final imgFile = File(food.imagePath);
          expect(
            imgFile.existsSync(),
            isTrue,
            reason: 'Image file for ${food.name} does not exist at ${food.imagePath}',
          );
        }

        // Verify all 6 island regions are represented in the 35 dishes
        expect(islandCounts.containsKey('Sumatera'), isTrue);
        expect(islandCounts.containsKey('Jawa'), isTrue);
        expect(islandCounts.containsKey('Kalimantan'), isTrue);
        expect(islandCounts.containsKey('Sulawesi'), isTrue);
        expect(islandCounts.containsKey('Bali & NT'), isTrue);
        expect(islandCounts.containsKey('Maluku & Papua'), isTrue);

        expect(seenIds.length, 35);
      });
    });
  });
}
