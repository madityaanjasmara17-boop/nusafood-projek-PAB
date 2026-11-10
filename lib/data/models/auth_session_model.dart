import 'package:flutter/foundation.dart';
import 'user_model.dart';

/// Encapsulates the active authentication session state persisted in SharedPreferences.
@immutable
class AuthSessionModel {
  final bool isLoggedIn;
  final String? userId;
  final String? userName;
  final String? email;
  final DateTime? lastActiveAt;

  const AuthSessionModel({
    required this.isLoggedIn,
    this.userId,
    this.userName,
    this.email,
    this.lastActiveAt,
  });

  /// Factory creating an unauthenticated guest state.
  factory AuthSessionModel.unauthenticated() {
    return const AuthSessionModel(
      isLoggedIn: false,
      userId: null,
      userName: null,
      email: null,
      lastActiveAt: null,
    );
  }

  /// Factory creating an active authenticated session.
  factory AuthSessionModel.authenticated({
    required String userId,
    required String userName,
    String? email,
    DateTime? lastActiveAt,
  }) {
    return AuthSessionModel(
      isLoggedIn: true,
      userId: userId,
      userName: userName,
      email: email,
      lastActiveAt: lastActiveAt ?? DateTime.now(),
    );
  }

  /// Factory initializing an authenticated session directly from a [UserModel].
  factory AuthSessionModel.fromUser(UserModel user) {
    return AuthSessionModel(
      isLoggedIn: true,
      userId: user.id,
      userName: user.name,
      email: user.email,
      lastActiveAt: DateTime.now(),
    );
  }

  /// Deserializes session state from SharedPreferences JSON map.
  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      isLoggedIn: json['isLoggedIn'] as bool? ?? false,
      userId: json['userId'] as String?,
      userName: json['userName'] as String?,
      email: json['email'] as String?,
      lastActiveAt: json['lastActiveAt'] != null
          ? DateTime.tryParse(json['lastActiveAt'] as String)
          : null,
    );
  }

  /// Serializes session state for persistence.
  Map<String, dynamic> toJson() {
    return {
      'isLoggedIn': isLoggedIn,
      'userId': userId,
      'userName': userName,
      'email': email,
      'lastActiveAt': lastActiveAt?.toIso8601String(),
    };
  }

  AuthSessionModel copyWith({
    bool? isLoggedIn,
    String? userId,
    String? userName,
    String? email,
    DateTime? lastActiveAt,
    bool clearUserData = false,
  }) {
    if (clearUserData) {
      return AuthSessionModel.unauthenticated();
    }
    return AuthSessionModel(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthSessionModel &&
        other.runtimeType == runtimeType &&
        other.isLoggedIn == isLoggedIn &&
        other.userId == userId &&
        other.userName == userName &&
        other.email == email &&
        (lastActiveAt == null && other.lastActiveAt == null ||
            lastActiveAt != null &&
                other.lastActiveAt != null &&
                lastActiveAt!.isAtSameMomentAs(other.lastActiveAt!));
  }

  @override
  int get hashCode {
    return Object.hash(isLoggedIn, userId, userName, email, lastActiveAt);
  }

  @override
  String toString() {
    return 'AuthSessionModel(isLoggedIn: $isLoggedIn, userId: $userId, userName: $userName)';
  }
}
