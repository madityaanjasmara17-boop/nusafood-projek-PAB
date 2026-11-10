import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_food/core/utils/crypto_utils.dart';

void main() {
  group('CryptoUtils Unit Tests', () {
    const testPassword = 'RempahNusantara2026!';
    const customSalt = 'test_salt_custom_123';

    group('1. Deterministic Hashing & Digest Format', () {
      test('hashPassword produces consistent 64-character lowercase hex string', () {
        final hash1 = CryptoUtils.hashPassword(testPassword);
        final hash2 = CryptoUtils.hashPassword(testPassword);

        expect(hash1, equals(hash2), reason: 'Hashing the same input must be deterministic');
        expect(hash1.length, equals(64), reason: 'SHA-256 hex digest must be exactly 64 characters');
        expect(
          RegExp(r'^[a-f0-9]{64}$').hasMatch(hash1),
          isTrue,
          reason: 'Digest must consist only of lowercase hex characters [a-f0-9]',
        );
      });

      test('matches direct standard crypto sha256 output with defaultAppSalt', () {
        final expectedDigest = sha256
            .convert(utf8.encode('$testPassword${CryptoUtils.defaultAppSalt}'))
            .toString();

        final computed = CryptoUtils.hashPassword(testPassword);
        expect(computed, equals(expectedDigest));
      });

      test('hashPassword supports custom salt parameter', () {
        final expectedCustom = sha256
            .convert(utf8.encode('$testPassword$customSalt'))
            .toString();

        final computedCustom = CryptoUtils.hashPassword(testPassword, salt: customSalt);
        expect(computedCustom, equals(expectedCustom));
      });
    });

    group('2. Salt Variation & Avalanche Effect', () {
      test('different salts with identical passwords yield completely distinct hashes', () {
        final hashDefault = CryptoUtils.hashPassword(testPassword);
        final hashCustom = CryptoUtils.hashPassword(testPassword, salt: customSalt);
        final hashSaltA = CryptoUtils.hashPassword(testPassword, salt: 'salt_a');
        final hashSaltB = CryptoUtils.hashPassword(testPassword, salt: 'salt_b');

        expect(hashDefault, isNot(equals(hashCustom)));
        expect(hashSaltA, isNot(equals(hashSaltB)));
      });

      test('one character difference in salt causes avalanche alteration', () {
        final hash1 = CryptoUtils.hashPassword(testPassword, salt: 'salt_token_1');
        final hash2 = CryptoUtils.hashPassword(testPassword, salt: 'salt_token_2');

        expect(hash1, isNot(equals(hash2)));

        // Verify avalanche effect: at least 20 hex positions differ
        var differences = 0;
        for (var i = 0; i < 64; i++) {
          if (hash1[i] != hash2[i]) differences++;
        }
        expect(differences, greaterThanOrEqualTo(20), reason: 'Avalanche effect must alter many bytes');
      });
    });

    group('3. Password Sensitivity & Collision Resistance', () {
      test('case sensitivity produces distinct hashes', () {
        final lower = CryptoUtils.hashPassword('rahasia123');
        final upper = CryptoUtils.hashPassword('RAHASIA123');
        final mixed = CryptoUtils.hashPassword('Rahasia123');

        expect(lower, isNot(equals(upper)));
        expect(lower, isNot(equals(mixed)));
        expect(upper, isNot(equals(mixed)));
      });

      test('whitespace differences produce distinct hashes', () {
        final regular = CryptoUtils.hashPassword('budi123');
        final padded = CryptoUtils.hashPassword('budi123 ');

        expect(regular, isNot(equals(padded)));
      });

      test('supports unicode and special characters without encoding failure', () {
        const complexPass = 'Bumbu Rendang Padang: Cabai, Lengkuas & Kapulaga 🌶️ 2026';
        final hash = CryptoUtils.hashPassword(complexPass);

        expect(hash.length, equals(64));
        expect(CryptoUtils.verifyPassword(complexPass, hash), isTrue);
      });
    });

    group('4. Password Verification (verifyPassword)', () {
      test('verifyPassword returns true for correct credentials', () {
        final hash = CryptoUtils.hashPassword(testPassword);
        expect(CryptoUtils.verifyPassword(testPassword, hash), isTrue);
      });

      test('verifyPassword returns false for incorrect password', () {
        final hash = CryptoUtils.hashPassword(testPassword);
        expect(CryptoUtils.verifyPassword('WrongPassword123', hash), isFalse);
      });

      test('verifyPassword returns false for empty input or empty hash', () {
        final hash = CryptoUtils.hashPassword(testPassword);
        expect(CryptoUtils.verifyPassword('', hash), isFalse);
        expect(CryptoUtils.verifyPassword(testPassword, ''), isFalse);
      });

      test('verifyPassword with mismatched salt returns false', () {
        final hash = CryptoUtils.hashPassword(testPassword, salt: 'salt_x');
        expect(CryptoUtils.verifyPassword(testPassword, hash, salt: 'salt_y'), isFalse);
        expect(CryptoUtils.verifyPassword(testPassword, hash, salt: 'salt_x'), isTrue);
      });
    });

    group('5. Defensive Argument Handling', () {
      test('hashPassword throws ArgumentError when password is empty', () {
        expect(
          () => CryptoUtils.hashPassword(''),
          throwsA(isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('Password cannot be empty'),
          )),
        );
      });
    });

    group('6. Unique Identifier Generation (generateUniqueId)', () {
      test('generateUniqueId starts with default prefix usr_ and contains timestamp', () {
        final id = CryptoUtils.generateUniqueId();
        expect(id, startsWith('usr_'));
        final parts = id.split('_');
        expect(parts.length, equals(3));
        expect(int.tryParse(parts[1]), isNotNull, reason: 'Middle segment must be milliseconds integer');
      });

      test('generateUniqueId supports custom prefix', () {
        final id = CryptoUtils.generateUniqueId('cust');
        expect(id, startsWith('cust_'));
      });

      test('subsequent calls generate distinct collision-resistant IDs', () {
        final idSet = <String>{};
        for (var i = 0; i < 100; i++) {
          idSet.add(CryptoUtils.generateUniqueId());
        }
        expect(idSet.length, equals(100), reason: 'All 100 generated IDs must be unique');
      });
    });
  });
}
