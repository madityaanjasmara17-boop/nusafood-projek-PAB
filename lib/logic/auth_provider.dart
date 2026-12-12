import 'package:flutter/foundation.dart';
import '../core/utils/validator.dart';
import '../data/datasources/local_auth_source.dart';
import '../data/models/auth_session_model.dart';
import '../data/models/user_model.dart';

/// Contract defining authentication state and operations for Nusa Food.
abstract class IAuthProvider {
  /// Whether a user is currently signed in.
  bool get isLoggedIn;

  /// The currently authenticated [UserModel], or `null` when browsing as guest.
  UserModel? get currentUser;

  /// The latest authentication error message, or `null` when there is no error.
  String? get errorMessage;

  /// Registers a new local user account and signs in upon success.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  });

  /// Signs in an existing local user account using [email] and [password].
  Future<bool> login({
    required String email,
    required String password,
  });

  /// Signs out the active user and clears the persisted session.
  Future<void> logout();

  /// Restores any persisted user session on application startup.
  Future<void> checkSession();
}

/// State provider managing authentication, profile editing, and session hydration.
class AuthProvider extends ChangeNotifier implements IAuthProvider {
  final LocalAuthSource _localAuthSource;

  bool _isLoggedIn = false;
  UserModel? _currentUser;
  String? _errorMessage;
  bool _isLoading = false;
  AuthSessionModel _session = AuthSessionModel.unauthenticated();

  /// Creates an [AuthProvider] backed by [localAuthSource].
  AuthProvider({LocalAuthSource? localAuthSource})
      : _localAuthSource = localAuthSource ?? LocalAuthSource();

  @override
  bool get isLoggedIn => _isLoggedIn;

  @override
  UserModel? get currentUser => _currentUser;

  @override
  String? get errorMessage => _errorMessage;

  /// Whether an authentication or profile update request is currently running.
  bool get isLoading => _isLoading;

  /// The active [AuthSessionModel] snapshot.
  AuthSessionModel get session => _session;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Clears any existing [errorMessage] and notifies listeners.
  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  @override
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    _setLoading(true);

    final nameError = Validator.validateName(name);
    if (nameError != null) {
      _errorMessage = nameError;
      _setLoading(false);
      return false;
    }

    final emailError = Validator.validateEmail(email);
    if (emailError != null) {
      _errorMessage = emailError;
      _setLoading(false);
      return false;
    }

    final passwordError = Validator.validatePassword(password);
    if (passwordError != null) {
      _errorMessage = passwordError;
      _setLoading(false);
      return false;
    }

    try {
      final user = await _localAuthSource.registerUser(
        name: name,
        email: email,
        password: password,
      );

      _currentUser = user;
      _isLoggedIn = true;
      _session = AuthSessionModel.fromUser(user);
      _errorMessage = null;
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _isLoggedIn = false;
      _currentUser = null;
      _session = AuthSessionModel.unauthenticated();
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Gagal mendaftar: $e';
      _isLoggedIn = false;
      _currentUser = null;
      _session = AuthSessionModel.unauthenticated();
      _setLoading(false);
      return false;
    }
  }

  @override
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    _setLoading(true);

    final emailError = Validator.validateEmail(email);
    if (emailError != null) {
      _errorMessage = emailError;
      _setLoading(false);
      return false;
    }

    if (password.isEmpty) {
      _errorMessage = 'Kata sandi tidak boleh kosong';
      _setLoading(false);
      return false;
    }

    try {
      final user = await _localAuthSource.loginUser(
        email: email,
        password: password,
      );

      _currentUser = user;
      _isLoggedIn = true;
      _session = AuthSessionModel.fromUser(user);
      _errorMessage = null;
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _isLoggedIn = false;
      _currentUser = null;
      _session = AuthSessionModel.unauthenticated();
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Gagal masuk: $e';
      _isLoggedIn = false;
      _currentUser = null;
      _session = AuthSessionModel.unauthenticated();
      _setLoading(false);
      return false;
    }
  }

  /// Updates the active user's display [name] and optional [avatarPreset].
  ///
  /// Returns `true` when the profile is updated and persisted locally.
  Future<bool> updateProfile({
    required String name,
    String? avatarPreset,
    bool updateAvatar = false,
  }) async {
    final user = _currentUser;
    if (user == null) {
      _errorMessage = 'Silakan masuk terlebih dahulu untuk mengedit profil';
      notifyListeners();
      return false;
    }

    final nameError = Validator.validateName(name);
    if (nameError != null) {
      _errorMessage = nameError;
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    _setLoading(true);

    try {
      final updated = await _localAuthSource.updateUserProfile(
        userId: user.id,
        name: name,
        avatarPreset: avatarPreset,
        updateAvatar: updateAvatar,
      );
      _currentUser = updated;
      _session = AuthSessionModel.fromUser(updated);
      _errorMessage = null;
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui profil: $e';
      _setLoading(false);
      return false;
    }
  }

  @override
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _localAuthSource.clearSession();
    } finally {
      _isLoggedIn = false;
      _currentUser = null;
      _session = AuthSessionModel.unauthenticated();
      _errorMessage = null;
      _setLoading(false);
    }
  }

  @override
  Future<void> checkSession() async {
    _setLoading(true);
    try {
      final activeSession = await _localAuthSource.getSession();
      if (activeSession.isLoggedIn && activeSession.userId != null) {
        final user = await _localAuthSource.getUserById(activeSession.userId!);
        if (user != null) {
          _currentUser = user;
          _isLoggedIn = true;
          _session = activeSession;
          _errorMessage = null;
        } else {
          await _localAuthSource.clearSession();
          _currentUser = null;
          _isLoggedIn = false;
          _session = AuthSessionModel.unauthenticated();
        }
      } else {
        _currentUser = null;
        _isLoggedIn = false;
        _session = AuthSessionModel.unauthenticated();
      }
    } catch (e) {
      _currentUser = null;
      _isLoggedIn = false;
      _session = AuthSessionModel.unauthenticated();
    } finally {
      _setLoading(false);
    }
  }
}
