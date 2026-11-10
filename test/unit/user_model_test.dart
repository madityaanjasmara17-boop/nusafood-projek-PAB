import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_food/data/models/user_model.dart';
import 'package:nusa_food/data/models/auth_session_model.dart';
import 'package:nusa_food/data/models/favorite_entity.dart';

void main() {
  group('UserModel Unit Tests', () {
    final fixedDate = DateTime.parse('2026-11-10T12:00:00.000Z');
    final validUserJson = {
      'id': 'usr_001',
      'name': 'Budi Santoso',
      'email': 'budi@nusafood.id',
      'passwordHash': '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918',
      'createdAt': fixedDate.toIso8601String(),
    };

    test('should deserialize valid JSON map correctly', () {
      final user = UserModel.fromJson(validUserJson);

      expect(user.id, 'usr_001');
      expect(user.name, 'Budi Santoso');
      expect(user.email, 'budi@nusafood.id');
      expect(user.passwordHash, '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918');
      expect(user.createdAt.isAtSameMomentAs(fixedDate), isTrue);
    });

    test('should normalize email to lowercase during fromJson', () {
      final jsonMixedEmail = Map<String, dynamic>.from(validUserJson);
      jsonMixedEmail['email'] = '  BUDI@NusaFood.ID  ';

      final user = UserModel.fromJson(jsonMixedEmail);
      expect(user.email, 'budi@nusafood.id');
    });

    test('toJson -> fromJson round-trip preserves equality', () {
      final original = UserModel.fromJson(validUserJson);
      final jsonOutput = original.toJson();
      final reconstructed = UserModel.fromJson(jsonOutput);

      expect(reconstructed, equals(original));
      expect(reconstructed.hashCode, equals(original.hashCode));
    });

    test('jsonEncode -> jsonDecode preserves data integrity', () {
      final original = UserModel.fromJson(validUserJson);
      final encoded = jsonEncode(original.toJson());
      final decoded = jsonDecode(encoded) as Map<String, dynamic>;
      final reconstructed = UserModel.fromJson(decoded);

      expect(reconstructed, equals(original));
    });

    test('toSafeJson should omit passwordHash', () {
      final user = UserModel.fromJson(validUserJson);
      final safeJson = user.toSafeJson();

      expect(safeJson.containsKey('passwordHash'), isFalse);
      expect(safeJson['id'], 'usr_001');
      expect(safeJson['name'], 'Budi Santoso');
      expect(safeJson['email'], 'budi@nusafood.id');
      expect(safeJson['createdAt'], fixedDate.toIso8601String());
    });

    test('copyWith modifies targeted properties', () {
      final user = UserModel.fromJson(validUserJson);
      final updated = user.copyWith(name: 'Budi Pratama');

      expect(updated.name, 'Budi Pratama');
      expect(updated.id, user.id);
      expect(updated.email, user.email);
      expect(updated.passwordHash, user.passwordHash);
      expect(updated.createdAt, user.createdAt);
    });

    test('equality works across identical values', () {
      final userA = UserModel.fromJson(validUserJson);
      final userB = UserModel.fromJson(validUserJson);

      expect(userA == userB, isTrue);
      expect(userA.hashCode, equals(userB.hashCode));
    });
  });

  group('AuthSessionModel Unit Tests', () {
    test('unauthenticated factory creates guest session', () {
      final session = AuthSessionModel.unauthenticated();
      expect(session.isLoggedIn, isFalse);
      expect(session.userId, isNull);
      expect(session.userName, isNull);
      expect(session.email, isNull);
    });

    test('authenticated factory creates active session', () {
      final now = DateTime.now();
      final session = AuthSessionModel.authenticated(
        userId: 'usr_100',
        userName: 'Siti Rahma',
        email: 'siti@nusafood.id',
        lastActiveAt: now,
      );
      expect(session.isLoggedIn, isTrue);
      expect(session.userId, 'usr_100');
      expect(session.userName, 'Siti Rahma');
      expect(session.email, 'siti@nusafood.id');
      expect(session.lastActiveAt, equals(now));
    });

    test('fromUser factory creates active session directly from UserModel', () {
      final user = UserModel(
        id: 'usr_200',
        name: 'Ahmad Dahlan',
        email: 'ahmad@nusafood.id',
        passwordHash: 'dummy_hash',
        createdAt: DateTime.now(),
      );
      final session = AuthSessionModel.fromUser(user);
      expect(session.isLoggedIn, isTrue);
      expect(session.userId, 'usr_200');
      expect(session.userName, 'Ahmad Dahlan');
      expect(session.email, 'ahmad@nusafood.id');
    });

    test('toJson -> fromJson round-trip preserves session state', () {
      final session = AuthSessionModel.authenticated(
        userId: 'usr_300',
        userName: 'Dewi Lestari',
        email: 'dewi@nusafood.id',
      );
      final jsonMap = session.toJson();
      final restored = AuthSessionModel.fromJson(jsonMap);

      expect(restored.isLoggedIn, session.isLoggedIn);
      expect(restored.userId, session.userId);
      expect(restored.userName, session.userName);
      expect(restored.email, session.email);
    });

    test('copyWith clearUserData resets to unauthenticated', () {
      final session = AuthSessionModel.authenticated(
        userId: 'usr_300',
        userName: 'Dewi Lestari',
      );
      final cleared = session.copyWith(clearUserData: true);

      expect(cleared.isLoggedIn, isFalse);
      expect(cleared.userId, isNull);
    });
  });

  group('FavoriteEntity Unit Tests', () {
    test('create factory automatically assigns current timestamp', () {
      final entity = FavoriteEntity.create(userId: 'usr_01', foodId: '3');
      expect(entity.userId, 'usr_01');
      expect(entity.foodId, '3');
      expect(entity.favoritedAt, isNotNull);
    });

    test('toJson -> fromJson round-trip preserves equality', () {
      final original = FavoriteEntity(
        userId: 'usr_02',
        foodId: '14',
        favoritedAt: DateTime.parse('2026-11-10T10:00:00.000Z'),
      );
      final jsonMap = original.toJson();
      final restored = FavoriteEntity.fromJson(jsonMap);

      expect(restored, equals(original));
      expect(restored.hashCode, equals(original.hashCode));
    });
  });
}
