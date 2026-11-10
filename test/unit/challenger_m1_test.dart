import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_food/data/models/food_model.dart';
import 'package:nusa_food/data/models/user_model.dart';
import 'package:nusa_food/data/models/auth_session_model.dart';

void main() {
  group('CHALLENGER-M1-1: FoodModel Deep Value Equality & HashCode Consistency', () {
    final baseFoodJson = {
      'id': '1',
      'name': 'Rendang',
      'originCity': 'Padang',
      'originProvince': 'Sumatera Barat',
      'islandRegion': 'Sumatera',
      'category': 'Makanan Berat',
      'imagePath': 'assets/images/rendang.jpeg',
      'rating': 5.0,
      'description': 'Daging sapi dimasak perlahan dalam santan dan rempah.',
      'history': 'Kuliner warisan Minangkabau yang mendunia.',
      'tasteCharacteristics': ['Gurih', 'Pedas', 'Kaya Rempah'],
      'ingredients': ['Daging Sapi', 'Santan Kelapa', 'Cabai Merah', 'Lengkuas'],
      'recipeSteps': [
        'Tumis bumbu halus bersama daun aromatik.',
        'Masukkan santan kental dan aduk perlahan.',
        'Masak dengan api kecil hingga santan berminyak dan daging menghitam.',
      ],
      'funFact': 'Dinobatkan sebagai salah satu makanan terlezat di dunia.',
    };

    test('Two distinct instances with identical content have deep value equality and equal hashCode', () {
      final food1 = FoodModel.fromJson(Map<String, dynamic>.from(baseFoodJson));
      final food2 = FoodModel.fromJson(Map<String, dynamic>.from(baseFoodJson));

      // 1. Instances must NOT be identical in memory
      expect(identical(food1, food2), isFalse, reason: 'Instances must occupy distinct heap allocations');

      // 2. Value equality operator must return true
      expect(food1 == food2, isTrue, reason: 'FoodModel == FoodModel must evaluate to true for identical fields');
      expect(food1, equals(food2));

      // 3. HashCode must be strictly identical
      expect(food1.hashCode, equals(food2.hashCode), reason: 'Equal objects must produce identical hashCode');

      // 4. Set deduplication behavior
      final foodSet = <FoodModel>{food1, food2};
      expect(foodSet.length, equals(1), reason: 'Set should recognize equality and deduplicate to length 1');
      expect(foodSet.contains(food2), isTrue);

      // 5. Map key lookup behavior
      final foodMap = <FoodModel, String>{food1: 'verified_entry'};
      expect(foodMap.containsKey(food2), isTrue, reason: 'Map key lookup with equal instance must succeed');
      expect(foodMap[food2], equals('verified_entry'));
    });

    test('Modifying an element in ingredients causes deep inequality and distinct hash in Set/Map', () {
      final foodOriginal = FoodModel.fromJson(baseFoodJson);

      // Modify one ingredient item
      final modifiedIngredients = List<String>.from(foodOriginal.ingredients);
      modifiedIngredients[0] = 'Daging Kerbau';

      final foodModified = foodOriginal.copyWith(ingredients: modifiedIngredients);

      expect(foodOriginal == foodModified, isFalse, reason: 'Changing an ingredient must break equality');
      expect(foodOriginal.hashCode != foodModified.hashCode, isTrue, reason: 'Hash codes should differ');

      final foodSet = <FoodModel>{foodOriginal, foodModified};
      expect(foodSet.length, equals(2), reason: 'Set must hold both distinct models');

      // Reordering ingredients must also break equality (order matters in lists)
      final reorderedIngredients = foodOriginal.ingredients.reversed.toList();
      final foodReordered = foodOriginal.copyWith(ingredients: reorderedIngredients);

      expect(foodOriginal == foodReordered, isFalse, reason: 'Reordering ingredients must break equality');
      expect(<FoodModel>{foodOriginal, foodReordered}.length, equals(2));
    });

    test('Modifying an element in recipeSteps causes deep inequality and distinct hash in Set/Map', () {
      final foodOriginal = FoodModel.fromJson(baseFoodJson);

      // Modify one recipe step
      final modifiedSteps = List<String>.from(foodOriginal.recipeSteps);
      modifiedSteps[1] = 'Gunakan api besar hingga mendidih cepat.';

      final foodModified = foodOriginal.copyWith(recipeSteps: modifiedSteps);

      expect(foodOriginal == foodModified, isFalse, reason: 'Changing a recipe step must break equality');
      expect(foodOriginal.hashCode != foodModified.hashCode, isTrue, reason: 'Hash codes should differ');

      final foodSet = <FoodModel>{foodOriginal, foodModified};
      expect(foodSet.length, equals(2), reason: 'Set must hold both distinct models');

      // Adding a step must break equality
      final extendedSteps = List<String>.from(foodOriginal.recipeSteps)..add('Sajikan dengan nasi hangat.');
      final foodExtended = foodOriginal.copyWith(recipeSteps: extendedSteps);

      expect(foodOriginal == foodExtended, isFalse, reason: 'Adding a recipe step must break equality');
      expect(<FoodModel>{foodOriginal, foodExtended}.length, equals(2));
    });

    test('Modifying tasteCharacteristics causes deep inequality', () {
      final foodOriginal = FoodModel.fromJson(baseFoodJson);
      final modifiedTaste = List<String>.from(foodOriginal.tasteCharacteristics)..removeLast();
      final foodModified = foodOriginal.copyWith(tasteCharacteristics: modifiedTaste);

      expect(foodOriginal == foodModified, isFalse);
      expect(<FoodModel>{foodOriginal, foodModified}.length, equals(2));
    });

    test('Null versus non-null funFact correctly affects equality', () {
      final foodWithFunFact = FoodModel.fromJson(baseFoodJson);
      final foodWithoutFunFact = foodWithFunFact.copyWith(clearFunFact: true);

      expect(foodWithFunFact == foodWithoutFunFact, isFalse);
      expect(foodWithFunFact.hashCode != foodWithoutFunFact.hashCode, isTrue);

      final foodWithoutFunFact2 = foodWithFunFact.copyWith(clearFunFact: true);
      expect(foodWithoutFunFact == foodWithoutFunFact2, isTrue);
      expect(foodWithoutFunFact.hashCode, equals(foodWithoutFunFact2.hashCode));
    });

    test('List immutability stress: copyWith produces unmodifiable list or preserves defensive copy', () {
      final food = FoodModel.fromJson(baseFoodJson);
      final mutableList = ['A', 'B', 'C'];
      final updatedFood = food.copyWith(ingredients: mutableList);

      // Mutate the original external list
      mutableList.add('D');

      // The FoodModel ingredients must NOT have changed if copyWith protected it
      expect(updatedFood.ingredients.contains('D'), isFalse,
          reason: 'FoodModel should not be affected by external mutation of passed list');
    });
  });

  group('CHALLENGER-M1-2: UserModel Deep Value Equality & HashCode Consistency', () {
    final fixedDateTime = DateTime.parse('2026-11-10T14:30:00.000Z');
    final validUserJson = {
      'id': 'usr_test_001',
      'name': 'Aditya Nugraha',
      'email': 'aditya@nusafood.id',
      'passwordHash': 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      'createdAt': fixedDateTime.toIso8601String(),
    };

    test('Two distinct UserModel instances with identical content have deep value equality and equal hashCode', () {
      final user1 = UserModel.fromJson(Map<String, dynamic>.from(validUserJson));
      final user2 = UserModel.fromJson(Map<String, dynamic>.from(validUserJson));

      expect(identical(user1, user2), isFalse, reason: 'Must be distinct heap instances');
      expect(user1 == user2, isTrue, reason: 'Value equality must be true');
      expect(user1, equals(user2));
      expect(user1.hashCode, equals(user2.hashCode), reason: 'Hash codes must match exactly');

      // Set test
      final set = <UserModel>{user1, user2};
      expect(set.length, equals(1), reason: 'Set should deduplicate identical UserModel instances');

      // Map test
      final map = <UserModel, String>{user1: 'active'};
      expect(map.containsKey(user2), isTrue);
      expect(map[user2], equals('active'));
    });

    test('Modifying any property breaks equality and separates in Set', () {
      final userOriginal = UserModel.fromJson(validUserJson);

      final variations = [
        userOriginal.copyWith(id: 'usr_different'),
        userOriginal.copyWith(name: 'Aditya Pratama'),
        userOriginal.copyWith(email: 'different@nusafood.id'),
        userOriginal.copyWith(passwordHash: 'different_hash_value'),
        userOriginal.copyWith(createdAt: fixedDateTime.add(const Duration(seconds: 1))),
      ];

      for (var i = 0; i < variations.length; i++) {
        final variant = variations[i];
        expect(userOriginal == variant, isFalse, reason: 'Variation #$i must not equal original');
        expect(userOriginal.hashCode != variant.hashCode, isTrue,
            reason: 'Variation #$i should have distinct hashCode');
        expect(<UserModel>{userOriginal, variant}.length, equals(2),
            reason: 'Set must hold both original and variation #$i');
      }
    });

    test('DateTime timezone representation: verify UTC vs local isAtSameMomentAs and hashCode contract', () {
      final dtUtc = DateTime.utc(2026, 11, 10, 14, 30, 0);
      final dtLocal = dtUtc.toLocal();

      // They represent the exact same moment in time
      expect(dtUtc.isAtSameMomentAs(dtLocal), isTrue);

      final userUtc = UserModel(
        id: 'usr_tz',
        name: 'Test Timezone',
        email: 'tz@nusafood.id',
        passwordHash: 'hash',
        createdAt: dtUtc,
      );

      final userLocal = UserModel(
        id: 'usr_tz',
        name: 'Test Timezone',
        email: 'tz@nusafood.id',
        passwordHash: 'hash',
        createdAt: dtLocal,
      );

      expect(userUtc == userLocal, isTrue);
      expect(userUtc.hashCode, equals(userLocal.hashCode),
          reason: 'DART CONTRACT: If a == b, a.hashCode must equal b.hashCode');
      expect(<UserModel>{userUtc, userLocal}.length, equals(1));
    });
  });

  group('CHALLENGER-M1-3: UserModel.toSafeJson() Security & Integrity', () {
    final fixedDateTime = DateTime.parse('2026-11-10T14:30:00.000Z');
    const sensitiveHash = '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918';
    final user = UserModel(
      id: 'usr_sec_007',
      name: 'Dewi Sartika',
      email: 'dewi.sartika@nusafood.id',
      passwordHash: sensitiveHash,
      createdAt: fixedDateTime,
    );

    test('toSafeJson() map strictly omits passwordHash key', () {
      final safeMap = user.toSafeJson();

      expect(safeMap.containsKey('passwordHash'), isFalse, reason: 'passwordHash key MUST NOT be present');
      expect(safeMap['passwordHash'], isNull);
    });

    test('jsonEncode(toSafeJson()) contains no passwordHash key or sensitive hash value', () {
      final safeString = jsonEncode(user.toSafeJson());

      // 1. Must not contain the key name "passwordHash"
      expect(safeString.contains('passwordHash'), isFalse,
          reason: 'Serialized safe JSON must not contain "passwordHash"');

      // 2. Must not contain the sensitive hash value
      expect(safeString.contains(sensitiveHash), isFalse,
          reason: 'Serialized safe JSON must not contain the raw hash value');
    });

    test('toSafeJson() retains all non-sensitive fields intact', () {
      final safeMap = user.toSafeJson();

      expect(safeMap['id'], equals('usr_sec_007'));
      expect(safeMap['name'], equals('Dewi Sartika'));
      expect(safeMap['email'], equals('dewi.sartika@nusafood.id'));
      expect(safeMap['createdAt'], equals(fixedDateTime.toIso8601String()));
      expect(safeMap.length, equals(4), reason: 'Safe JSON should contain exactly 4 non-sensitive fields');
    });

    test('toJson() retains passwordHash for local database persistence while toSafeJson() omits it', () {
      final fullMap = user.toJson();
      final safeMap = user.toSafeJson();

      expect(fullMap.containsKey('passwordHash'), isTrue);
      expect(fullMap['passwordHash'], equals(sensitiveHash));

      expect(safeMap.containsKey('passwordHash'), isFalse);
    });
  });

  group('CHALLENGER-M1-4: AuthSessionModel Serialization and State Transitions', () {
    final fixedTimestamp = DateTime.parse('2026-11-10T15:00:00.000Z');

    test('Transition: unauthenticated -> authenticated via factory', () {
      final unauthenticated = AuthSessionModel.unauthenticated();

      expect(unauthenticated.isLoggedIn, isFalse);
      expect(unauthenticated.userId, isNull);
      expect(unauthenticated.userName, isNull);
      expect(unauthenticated.email, isNull);
      expect(unauthenticated.lastActiveAt, isNull);

      final authenticated = AuthSessionModel.authenticated(
        userId: 'usr_auth_1',
        userName: 'Gajah Mada',
        email: 'gajah.mada@nusafood.id',
        lastActiveAt: fixedTimestamp,
      );

      expect(authenticated.isLoggedIn, isTrue);
      expect(authenticated.userId, equals('usr_auth_1'));
      expect(authenticated.userName, equals('Gajah Mada'));
      expect(authenticated.email, equals('gajah.mada@nusafood.id'));
      expect(authenticated.lastActiveAt, equals(fixedTimestamp));
    });

    test('Transition: unauthenticated -> authenticated via fromUser', () {
      final user = UserModel(
        id: 'usr_from_user',
        name: 'Hayam Wuruk',
        email: 'hayam@nusafood.id',
        passwordHash: 'dummy_hash',
        createdAt: DateTime.now(),
      );

      final session = AuthSessionModel.fromUser(user);

      expect(session.isLoggedIn, isTrue);
      expect(session.userId, equals('usr_from_user'));
      expect(session.userName, equals('Hayam Wuruk'));
      expect(session.email, equals('hayam@nusafood.id'));
      expect(session.lastActiveAt, isNotNull);
    });

    test('Transition: authenticated -> unauthenticated via copyWith(clearUserData: true)', () {
      final authenticated = AuthSessionModel.authenticated(
        userId: 'usr_logout_test',
        userName: 'Raden Wijaya',
        email: 'raden@nusafood.id',
        lastActiveAt: fixedTimestamp,
      );

      final loggedOut = authenticated.copyWith(clearUserData: true);

      expect(loggedOut.isLoggedIn, isFalse);
      expect(loggedOut.userId, isNull);
      expect(loggedOut.userName, isNull);
      expect(loggedOut.email, isNull);
      expect(loggedOut.lastActiveAt, isNull);
      expect(loggedOut, equals(AuthSessionModel.unauthenticated()));
    });

    test('Serialization roundtrip: unauthenticated state', () {
      final session = AuthSessionModel.unauthenticated();
      final jsonMap = session.toJson();
      final restored = AuthSessionModel.fromJson(jsonMap);

      expect(restored.isLoggedIn, isFalse);
      expect(restored.userId, isNull);
      expect(restored.userName, isNull);
      expect(restored.email, isNull);
      expect(restored.lastActiveAt, isNull);
      expect(restored, equals(session));
      expect(restored.hashCode, equals(session.hashCode));
    });

    test('Serialization roundtrip: authenticated state with full metadata', () {
      final session = AuthSessionModel.authenticated(
        userId: 'usr_roundtrip_99',
        userName: 'Ki Hajar Dewantara',
        email: 'kihajar@nusafood.id',
        lastActiveAt: fixedTimestamp,
      );

      final jsonMap = session.toJson();
      final jsonString = jsonEncode(jsonMap);
      final decodedMap = jsonDecode(jsonString) as Map<String, dynamic>;
      final restored = AuthSessionModel.fromJson(decodedMap);

      expect(restored.isLoggedIn, isTrue);
      expect(restored.userId, equals('usr_roundtrip_99'));
      expect(restored.userName, equals('Ki Hajar Dewantara'));
      expect(restored.email, equals('kihajar@nusafood.id'));
      expect(restored.lastActiveAt!.isAtSameMomentAs(fixedTimestamp), isTrue);
      expect(restored, equals(session));
      expect(restored.hashCode, equals(session.hashCode));
    });

    test('Defensive deserialization: malformed or empty JSON gracefully falls back', () {
      final emptySession = AuthSessionModel.fromJson(const {});
      expect(emptySession.isLoggedIn, isFalse);
      expect(emptySession.userId, isNull);
      expect(emptySession.lastActiveAt, isNull);

      final malformedDateSession = AuthSessionModel.fromJson(const {
        'isLoggedIn': true,
        'userId': 'usr_bad_date',
        'lastActiveAt': 'invalid-date-format-string',
      });
      expect(malformedDateSession.isLoggedIn, isTrue);
      expect(malformedDateSession.userId, equals('usr_bad_date'));
      expect(malformedDateSession.lastActiveAt, isNull, reason: 'Invalid date must fallback to null without throwing');
    });

    test('Equality and HashCode consistency for AuthSessionModel', () {
      final session1 = AuthSessionModel.authenticated(
        userId: 'usr_eq',
        userName: 'Sultan Hasanuddin',
        email: 'hasanuddin@nusafood.id',
        lastActiveAt: fixedTimestamp,
      );
      final session2 = AuthSessionModel.authenticated(
        userId: 'usr_eq',
        userName: 'Sultan Hasanuddin',
        email: 'hasanuddin@nusafood.id',
        lastActiveAt: fixedTimestamp,
      );

      expect(identical(session1, session2), isFalse);
      expect(session1, equals(session2));
      expect(session1.hashCode, equals(session2.hashCode));

      final set = <AuthSessionModel>{session1, session2};
      expect(set.length, equals(1));

      final map = <AuthSessionModel, String>{session1: 'valid'};
      expect(map[session2], equals('valid'));
    });
  });
}
