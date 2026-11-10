import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_food/core/utils/validator.dart';

void main() {
  group('Validator Unit Tests', () {
    group('1. Email Validation (isValidEmail & validateEmail)', () {
      test('validates standard email formats conforming to RFC 5322', () {
        expect(Validator.isValidEmail('user@domain.com'), isTrue);
        expect(Validator.isValidEmail('user.name+tag@sub.domain.co.id'), isTrue);
        expect(Validator.isValidEmail('budi.santoso@nusafood.id'), isTrue);
        expect(Validator.isValidEmail('admin123@nusantara.org'), isTrue);
      });

      test('rejects invalid email formats', () {
        expect(Validator.isValidEmail(''), isFalse);
        expect(Validator.isValidEmail(null), isFalse);
        expect(Validator.isValidEmail('plainaddress'), isFalse);
        expect(Validator.isValidEmail('@missingusername.com'), isFalse);
        expect(Validator.isValidEmail('username@.com'), isFalse);
        expect(Validator.isValidEmail('user space@domain.com'), isFalse);
        expect(Validator.isValidEmail('user@domain'), isFalse);
      });

      test('validateEmail form validator returns accurate localized error strings', () {
        expect(Validator.validateEmail(null), equals('Email tidak boleh kosong'));
        expect(Validator.validateEmail('   '), equals('Email tidak boleh kosong'));
        expect(Validator.validateEmail('invalid-email'), equals('Format email tidak valid'));
        expect(Validator.validateEmail('budi@nusafood.id'), isNull);
      });
    });

    group('2. Password Validation (isValidPassword & validatePassword)', () {
      test('validates alphanumeric passwords with at least 6 characters', () {
        expect(Validator.isValidPassword('pass12'), isTrue);
        expect(Validator.isValidPassword('Rempah2026!'), isTrue);
        expect(Validator.isValidPassword('BudiSantoso99'), isTrue);
      });

      test('rejects passwords failing criteria', () {
        expect(Validator.isValidPassword(null), isFalse);
        expect(Validator.isValidPassword(''), isFalse);
        expect(Validator.isValidPassword('12345'), isFalse); // < 6 chars
        expect(Validator.isValidPassword('abc12'), isFalse); // < 6 chars
        expect(Validator.isValidPassword('abcdef'), isFalse); // no digits
        expect(Validator.isValidPassword('123456'), isFalse); // no letters
      });

      test('validatePassword form validator returns accurate localized error strings', () {
        expect(Validator.validatePassword(null), equals('Kata sandi tidak boleh kosong'));
        expect(Validator.validatePassword(''), equals('Kata sandi tidak boleh kosong'));
        expect(Validator.validatePassword('abc'), equals('Kata sandi minimal 6 karakter'));
        expect(
          Validator.validatePassword('abcdef'),
          equals('Kata sandi harus mengandung kombinasi huruf dan angka'),
        );
        expect(
          Validator.validatePassword('123456'),
          equals('Kata sandi harus mengandung kombinasi huruf dan angka'),
        );
        expect(Validator.validatePassword('Rempah2026'), isNull);
      });
    });

    group('3. Name Validation (isValidName & validateName)', () {
      test('validates name with minimum 3 characters', () {
        expect(Validator.isValidName('Ali'), isTrue);
        expect(Validator.isValidName('Budi Santoso'), isTrue);
        expect(Validator.isValidName('  Siti  '), isTrue);
      });

      test('rejects names with less than 3 characters or whitespace', () {
        expect(Validator.isValidName(null), isFalse);
        expect(Validator.isValidName(''), isFalse);
        expect(Validator.isValidName('Ed'), isFalse);
        expect(Validator.isValidName('   '), isFalse);
      });

      test('validateName form validator returns accurate localized error strings', () {
        expect(Validator.validateName(null), equals('Nama lengkap tidak boleh kosong'));
        expect(Validator.validateName('  '), equals('Nama lengkap tidak boleh kosong'));
        expect(Validator.validateName('Al'), equals('Nama lengkap minimal 3 karakter'));
        expect(Validator.validateName('Budi Santoso'), isNull);
      });
    });

    group('4. Password Confirmation (isPasswordMatch & validateConfirmPassword)', () {
      test('validates matching passwords', () {
        expect(Validator.isPasswordMatch('Password123', 'Password123'), isTrue);
        expect(Validator.isPasswordMatch('Password123', 'DifferentPassword'), isFalse);
        expect(Validator.isPasswordMatch(null, 'Password123'), isFalse);
        expect(Validator.isPasswordMatch('Password123', null), isFalse);
      });

      test('validateConfirmPassword form validator returns accurate localized error strings', () {
        expect(
          Validator.validateConfirmPassword('Pass123', null),
          equals('Konfirmasi kata sandi tidak boleh kosong'),
        );
        expect(
          Validator.validateConfirmPassword('Pass123', ''),
          equals('Konfirmasi kata sandi tidak boleh kosong'),
        );
        expect(
          Validator.validateConfirmPassword('Pass123', 'Pass456'),
          equals('Konfirmasi kata sandi tidak cocok'),
        );
        expect(
          Validator.validateConfirmPassword('Pass123', 'Pass123'),
          isNull,
        );
      });
    });
  });
}
