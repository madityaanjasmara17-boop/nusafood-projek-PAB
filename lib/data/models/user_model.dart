import 'package:flutter/foundation.dart';

/// A registered user account stored in the local offline database.
@immutable
class UserModel {
  /// The unique identifier of this user.
  final String id;

  /// The full display name of this user.
  final String name;

  /// The normalized lowercase email address of this user.
  final String email;

  /// The salted SHA-256 hash of this user's password.
  final String passwordHash;

  /// The timestamp when this user account was created.
  final DateTime createdAt;

  /// An optional avatar style preset key chosen by this user on the profile screen.
  final String? avatarPreset;

  /// Creates a [UserModel] instance.
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
    this.avatarPreset,
  });

  /// Creates a [UserModel] from a JSON [json] map.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      email: (json['email'] as String? ?? '').trim().toLowerCase(),
      passwordHash: json['passwordHash'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      avatarPreset: json['avatarPreset'] as String?,
    );
  }

  /// Converts this user instance to JSON for local persistence.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'createdAt': createdAt.toIso8601String(),
      if (avatarPreset != null) 'avatarPreset': avatarPreset,
    };
  }

  /// Returns a safe JSON map that omits [passwordHash] for logs or UI state.
  Map<String, dynamic> toSafeJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'createdAt': createdAt.toIso8601String(),
      if (avatarPreset != null) 'avatarPreset': avatarPreset,
    };
  }

  /// Returns a copy of this [UserModel] with the specified fields replaced.
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? passwordHash,
    DateTime? createdAt,
    String? avatarPreset,
    bool clearAvatarPreset = false,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
      avatarPreset:
          clearAvatarPreset ? null : (avatarPreset ?? this.avatarPreset),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.name == name &&
        other.email == email &&
        other.passwordHash == passwordHash &&
        other.createdAt.isAtSameMomentAs(createdAt) &&
        other.avatarPreset == avatarPreset;
  }

  @override
  int get hashCode {
    return Object.hash(id, name, email, passwordHash, createdAt, avatarPreset);
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, createdAt: $createdAt)';
  }
}
