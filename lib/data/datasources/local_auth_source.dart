import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/crypto_utils.dart';
import '../models/user_model.dart';
import '../models/auth_session_model.dart';

/// Exception thrown during local authentication errors.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Local offline authentication data source backed by SharedPreferences.
///
/// Handles offline user registration, strict email uniqueness verification,
/// password hash verification (SHA-256 + salt), and active session persistence.
class LocalAuthSource {
  // Storage keys
  static const String _keyUsersStore = 'nusa_food_local_users_store';
  static const String keyIsLoggedIn = 'isLoggedIn';
  static const String keyCurrentUserId = 'currentUserId';
  static const String keyUserName = 'userName';
  static const String keyEmail = 'email';
  static const String keyLastActiveAt = 'lastActiveAt';

  final SharedPreferences? _customPrefs;

  LocalAuthSource([this._customPrefs]);

  Future<SharedPreferences> get _prefs async =>
      _customPrefs ?? await SharedPreferences.getInstance();

  /// Retrieves all registered users from local storage.
  Future<List<UserModel>> getAllUsers() async {
    final prefs = await _prefs;
    final rawJson = prefs.getString(_keyUsersStore);
    if (rawJson == null || rawJson.trim().isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decodedList = jsonDecode(rawJson) as List<dynamic>;
      return decodedList
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Internal helper to persist the entire list of users to SharedPreferences.
  Future<void> _saveUsers(List<UserModel> users) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    await prefs.setString(_keyUsersStore, encoded);
  }

  /// Registers a new offline user.
  ///
  /// Enforces unique email check against existing local users.
  /// Throws [AuthException] with message: "Email ini telah terdaftar di perangkat ini"
  /// if a matching email (case-insensitive) already exists.
  Future<UserModel> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await getAllUsers();

    // Check for duplicate email
    final isDuplicate = users.any(
      (u) => u.email.trim().toLowerCase() == normalizedEmail,
    );
    if (isDuplicate) {
      throw const AuthException('Email ini telah terdaftar di perangkat ini');
    }

    final passwordHash = CryptoUtils.hashPassword(password);
    final newUser = UserModel(
      id: CryptoUtils.generateUniqueId('usr'),
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: passwordHash,
      createdAt: DateTime.now(),
    );

    users.add(newUser);
    await _saveUsers(users);

    // Persist session immediately (auto-login upon registration)
    await saveSession(newUser);

    return newUser;
  }

  /// Authenticates an offline user against locally stored credentials.
  ///
  /// Throws [AuthException] if user does not exist or password hash does not match.
  Future<UserModel> loginUser({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await getAllUsers();

    final user = users.cast<UserModel?>().firstWhere(
          (u) => u?.email.trim().toLowerCase() == normalizedEmail,
          orElse: () => null,
        );

    if (user == null) {
      throw const AuthException('Email tidak terdaftar');
    }

    final isPasswordValid = CryptoUtils.verifyPassword(
      password,
      user.passwordHash,
    );
    if (!isPasswordValid) {
      throw const AuthException('Kata sandi salah');
    }

    await saveSession(user);
    return user;
  }

  /// Persists active authentication session in SharedPreferences.
  Future<void> saveSession(UserModel user) async {
    final prefs = await _prefs;
    final now = DateTime.now();

    await prefs.setBool(keyIsLoggedIn, true);
    await prefs.setString(keyCurrentUserId, user.id);
    await prefs.setString(keyUserName, user.name);
    await prefs.setString(keyEmail, user.email);
    await prefs.setString(keyLastActiveAt, now.toIso8601String());
  }

  /// Retrieves the persisted session state.
  Future<AuthSessionModel> getSession() async {
    final prefs = await _prefs;
    final isLoggedIn = prefs.getBool(keyIsLoggedIn) ?? false;
    if (!isLoggedIn) {
      return AuthSessionModel.unauthenticated();
    }

    final userId = prefs.getString(keyCurrentUserId);
    final userName = prefs.getString(keyUserName);
    final email = prefs.getString(keyEmail);
    final lastActiveStr = prefs.getString(keyLastActiveAt);

    return AuthSessionModel(
      isLoggedIn: true,
      userId: userId,
      userName: userName,
      email: email,
      lastActiveAt: lastActiveStr != null ? DateTime.tryParse(lastActiveStr) : null,
    );
  }

  /// Clears active user session from SharedPreferences upon logout.
  Future<void> clearSession() async {
    final prefs = await _prefs;
    await prefs.setBool(keyIsLoggedIn, false);
    await prefs.remove(keyCurrentUserId);
    await prefs.remove(keyUserName);
    await prefs.remove(keyEmail);
    await prefs.remove(keyLastActiveAt);
  }

  /// Looks up a registered user by unique user identifier.
  Future<UserModel?> getUserById(String id) async {
    final users = await getAllUsers();
    return users.cast<UserModel?>().firstWhere(
          (u) => u?.id == id,
          orElse: () => null,
        );
  }

  /// Looks up a registered user by email address.
  Future<UserModel?> getUserByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    final users = await getAllUsers();
    return users.cast<UserModel?>().firstWhere(
          (u) => u?.email.trim().toLowerCase() == normalized,
          orElse: () => null,
        );
  }

  /// Wipes all registered users (used for testing and hard resets).
  Future<void> clearAllUsers() async {
    final prefs = await _prefs;
    await prefs.remove(_keyUsersStore);
  }
}
