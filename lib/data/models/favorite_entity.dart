import 'package:flutter/foundation.dart';

/// Represents an individual bookmark relationship between a user and a culinary item.
/// Guarantees strict per-user favorite isolation (QA-05).
@immutable
class FavoriteEntity {
  final String userId;
  final String foodId;
  final DateTime favoritedAt;

  const FavoriteEntity({
    required this.userId,
    required this.foodId,
    required this.favoritedAt,
  });

  /// Factory helper that automatically stamps current time.
  factory FavoriteEntity.create({
    required String userId,
    required String foodId,
  }) {
    return FavoriteEntity(
      userId: userId,
      foodId: foodId,
      favoritedAt: DateTime.now(),
    );
  }

  /// Deserializes a [FavoriteEntity] from JSON.
  factory FavoriteEntity.fromJson(Map<String, dynamic> json) {
    return FavoriteEntity(
      userId: json['userId']?.toString() ?? '',
      foodId: json['foodId']?.toString() ?? '',
      favoritedAt: json['favoritedAt'] != null
          ? DateTime.parse(json['favoritedAt'] as String)
          : DateTime.now(),
    );
  }

  /// Serializes the entity to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'foodId': foodId,
      'favoritedAt': favoritedAt.toIso8601String(),
    };
  }

  FavoriteEntity copyWith({
    String? userId,
    String? foodId,
    DateTime? favoritedAt,
  }) {
    return FavoriteEntity(
      userId: userId ?? this.userId,
      foodId: foodId ?? this.foodId,
      favoritedAt: favoritedAt ?? this.favoritedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FavoriteEntity &&
        other.runtimeType == runtimeType &&
        other.userId == userId &&
        other.foodId == foodId &&
        other.favoritedAt.isAtSameMomentAs(favoritedAt);
  }

  @override
  int get hashCode => Object.hash(userId, foodId, favoritedAt);

  @override
  String toString() {
    return 'FavoriteEntity(userId: $userId, foodId: $foodId, favoritedAt: $favoritedAt)';
  }
}
