import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// Cryptographic utilities providing SHA-256 salted hashing and verification
/// for 100% offline local authentication in Nusa Food.
class CryptoUtils {
  CryptoUtils._();

  /// Default application salt token adhering to GDD specification: sha256(password + app_salt).
  static const String defaultAppSalt = 'nusa_food_rempah_secret_salt_2026';

  /// Hashes a plaintext password using SHA-256 combined with [salt].
  ///
  /// Output is a 64-character lowercase hexadecimal string digest.
  /// Throws [ArgumentError] if [password] is empty.
  static String hashPassword(String password, {String salt = defaultAppSalt}) {
    if (password.isEmpty) {
      throw ArgumentError('Password cannot be empty');
    }
    final bytes = utf8.encode('$password$salt');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Verifies whether the provided plaintext [password] matches the [storedHash].
  ///
  /// Returns `true` if the salted SHA-256 digest matches [storedHash].
  static bool verifyPassword(
    String password,
    String storedHash, {
    String salt = defaultAppSalt,
  }) {
    if (password.isEmpty || storedHash.isEmpty) {
      return false;
    }
    final computedHash = hashPassword(password, salt: salt);
    return computedHash == storedHash;
  }

  /// Generates a timestamp-based collision-resistant identifier for local user accounts.
  /// Example output: `usr_1731234567890_a1b2`
  static String generateUniqueId([String prefix = 'usr']) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomPart = Random().nextInt(0xFFFF).toRadixString(16).padLeft(4, '0');
    return '${prefix}_${timestamp}_$randomPart';
  }
}
