import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/crypto_utils.dart';
import '../models/auth_session_model.dart';
import '../models/user_model.dart';

/// An exception thrown when a local authentication operation fails.
class AuthException implements Exception {
  /// The human-readable error message explaining the failure.
  final String message;

  /// Creates an [AuthException] with the given [message].
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// A local offline authentication data source backed by [SharedPreferences].
///
/// Handles offline user registration, strict email uniqueness verification,
/// salted SHA-256 password verification, profile updates, and session persistence.
class LocalAuthSource {
  static const String _keyUsersStore = 'nusa_food_local_users_store';

  /// Storage key indicating whether an active session exists.
  static const String keyIsLoggedIn = 'isLoggedIn';

  /// Storage key for the active user's identifier.
  static const String keyCurrentUserId = 'currentUserId';

  /// Storage key for the active user's display name.
  static const String keyUserName = 'userName';

  /// Storage key for the active user's email address.
  static const String keyEmail = 'email';

  /// Storage key for the last active timestamp.
  static const String keyLastActiveAt = 'lastActiveAt';

  final SharedPreferences? _customPrefs;

  /// Creates a [LocalAuthSource] with an optional [SharedPreferences] instance.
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

  /// Persists the entire [users] list to [SharedPreferences].
  Future<void> _saveUsers(List<UserModel> users) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    await prefs.setString(_keyUsersStore, encoded);
  }

  /// Registers a new offline user and starts a session immediately.
  ///
  /// Throws an [AuthException] if a matching [email] already exists locally.
  Future<UserModel> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await getAllUsers();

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
    await saveSession(newUser);

    return newUser;
  }

  /// Authenticates an offline user against locally stored credentials.
  ///
  /// Throws an [AuthException] if the [email] is unregistered or [password] is invalid.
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

  /// Updates the display [name] and optional [avatarPreset] for [userId].
  ///
  /// Throws an [AuthException] if no user matches [userId].
  Future<UserModel> updateUserProfile({
    required String userId,
    required String name,
    String? avatarPreset,
    bool updateAvatar = false,
  }) async {
    final users = await getAllUsers();
    final index = users.indexWhere((u) => u.id == userId);
    if (index == -1) {
      throw const AuthException('Akun pengguna tidak ditemukan');
    }

    final existing = users[index];
    final updated = existing.copyWith(
      name: name.trim(),
      avatarPreset: updateAvatar ? avatarPreset : existing.avatarPreset,
      clearAvatarPreset: updateAvatar && avatarPreset == null,
    );

    users[index] = updated;
    await _saveUsers(users);
    await saveSession(updated);
    return updated;
  }

  /// Persists the active authentication session for [user].
  Future<void> saveSession(UserModel user) async {
    final prefs = await _prefs;
    final now = DateTime.now();

    await prefs.setBool(keyIsLoggedIn, true);
    await prefs.setString(keyCurrentUserId, user.id);
    await prefs.setString(keyUserName, user.name);
    await prefs.setString(keyEmail, user.email);
    await prefs.setString(keyLastActiveAt, now.toIso8601String());
  }

  /// Retrieves the persisted [AuthSessionModel] from local storage.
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
      lastActiveAt:
          lastActiveStr != null ? DateTime.tryParse(lastActiveStr) : null,
    );
  }

  /// Clears the active user session from [SharedPreferences] upon logout.
  Future<void> clearSession() async {
    final prefs = await _prefs;
    await prefs.setBool(keyIsLoggedIn, false);
    await prefs.remove(keyCurrentUserId);
    await prefs.remove(keyUserName);
    await prefs.remove(keyEmail);
    await prefs.remove(keyLastActiveAt);
  }

  /// Looks up a registered user by unique identifier [id].
  Future<UserModel?> getUserById(String id) async {
    final users = await getAllUsers();
    return users.cast<UserModel?>().firstWhere(
          (u) => u?.id == id,
          orElse: () => null,
        );
  }

  /// Looks up a registered user by case-insensitive [email] address.
  Future<UserModel?> getUserByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    final users = await getAllUsers();
    return users.cast<UserModel?>().firstWhere(
          (u) => u?.email.trim().toLowerCase() == normalized,
          orElse: () => null,
        );
  }

  /// Wipes all registered users from local storage for testing or hard resets.
  Future<void> clearAllUsers() async {
    final prefs = await _prefs;
    await prefs.remove(_keyUsersStore);
  }
}
