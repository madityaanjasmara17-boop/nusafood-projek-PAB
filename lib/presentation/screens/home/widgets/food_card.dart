import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../data/models/food_model.dart';
import '../../../../logic/auth_provider.dart';
import '../../../../logic/favorite_provider.dart';
import '../../../widgets/heart_button.dart';
import '../../detail/food_detail_screen.dart';

/// Luxury culinary food card with tactile press-scale micro-interaction,
/// dynamic category color coding, quick taste indicator, and hero transition.
class FoodCard extends StatefulWidget {
  final FoodModel food;
  final VoidCallback? onTap;

  const FoodCard({
    super.key,
    required this.food,
    this.onTap,
  });

  @override
  State<FoodCard> createState() => _FoodCardState();
}

class _FoodCardState extends State<FoodCard> {
  bool _isPressed = false;

  Color _getCategoryColor(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('seafood')) return const Color(0xFF2B6CB0);
    if (lower.contains('kudapan') || lower.contains('kue')) {
      return const Color(0xFFC07A28);
    }
    if (lower.contains('jajanan')) return AppColors.forestEmeraldDark;
    return AppColors.primaryTerracotta;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final food = widget.food;
    final badgeColor = _getCategoryColor(food.category);

    return Consumer<FavoriteProvider>(
      builder: (context, favProvider, _) {
        final isFav = favProvider.isFavorite(food.id);

        return AnimatedScale(
          scale: _isPressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardObsidian : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.07)
                    : AppColors.borderLight,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.07),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onHighlightChanged: (val) {
                    if (mounted) setState(() => _isPressed = val);
                  },
                  onTap: widget.onTap ??
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FoodDetailScreen(food: food),
                          ),
                        );
                      },
                  splashColor:
                      AppColors.primaryTerracotta.withValues(alpha: 0.14),
                  highlightColor: Colors.transparent,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 1. Thumbnail Image Stack with AspectRatio 4:3
                      Stack(
                        children: [
                          AspectRatio(
                            aspectRatio: 4 / 3,
                            child: Hero(
                              tag: 'food-image-${food.id}',
                              child: Image.asset(
                                food.imagePath,
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, err, stack) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: isDark
                                            ? const [
                                                AppColors.elevatedObsidian,
                                                AppColors.cardObsidian,
                                              ]
                                            : const [
                                                AppColors.warmSand,
                                                AppColors.warmSandDark,
                                              ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.restaurant_rounded,
                                        size: 36,
                                        color: AppColors.kunyitGold
                                            .withValues(alpha: 0.5),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                          // Subtle contrast vignette
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withValues(alpha: 0.32),
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.48),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  stops: const [0.0, 0.48, 1.0],
                                ),
                              ),
                            ),
                          ),

                          // Category Badge (Top-Left)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.28),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Text(
                                food.category,
                                style: AppTypography.labelSmall().copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 9.5,
                                  letterSpacing: 0.25,
                                ),
                              ),
                            ),
                          ),

                          // Floating Interactive HeartButton (Top-Right)
                          Positioned(
                            top: 4,
                            right: 4,
                            child: HeartButton(
                              isFavorite: isFav,
                              size: 18,
                              useGlassmorphism: true,
                              onTap: () async {
                                if (favProvider.currentUserId == null ||
                                    favProvider.currentUserId!.isEmpty) {
                                  final auth = context.read<AuthProvider>();
                                  final uid = (auth.currentUser != null &&
                                          auth.currentUser!.id.isNotEmpty)
                                      ? auth.currentUser!.id
                                      : 'guest_user';
                                  await favProvider.loadFavorites(uid);
                                }
                                await favProvider.toggleFavorite(food);
                              },
                            ),
                          ),

                          // Island pill (Bottom-Left of Image)
                          Positioned(
                            bottom: 6,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.58),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                food.islandRegion,
                                style: AppTypography.labelSmall().copyWith(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 9.5,
                                ),
                              ),
                            ),
                          ),

                          // Rating Chip (Bottom-Right of Image)
                          Positioned(
                            bottom: 6,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.68),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 13,
                                    color: AppColors.kunyitGold,
                                  ),
                                  const SizedBox(width: 2.5),
                                  Text(
                                    food.rating.toStringAsFixed(1),
                                    style: AppTypography.labelSmall().copyWith(
                                      color: AppColors.kunyitGold,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      // 2. Dish Content Body (safe in both Grid & unbounded parents)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Dish Name
                            Text(
                              food.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleMedium().copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                height: 1.25,
                                color: isDark
                                    ? AppColors.textDarkPrimary
                                    : AppColors.textLightPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),

                            // Location Pin & Origin
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  size: 12.5,
                                  color: AppColors.primaryTerracotta,
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    '${food.originCity}, ${food.originProvince}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodySmall().copyWith(
                                      color: isDark
                                          ? AppColors.textDarkSecondary
                                          : AppColors.textLightSecondary,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Primary Taste & Ingredients Micro-Row
                            if (food.tasteCharacteristics.isNotEmpty) ...[
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.forestEmerald
                                            .withValues(
                                          alpha: isDark ? 0.14 : 0.15,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        food.tasteCharacteristics.first,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            AppTypography.labelSmall().copyWith(
                                          color: isDark
                                              ? AppColors.forestEmeraldLight
                                              : AppColors.forestEmeraldDark,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 9.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${food.ingredients.length} bahan',
                                    style: AppTypography.bodySmall().copyWith(
                                      color: isDark
                                          ? AppColors.textDarkTertiary
                                          : AppColors.textLightTertiary,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
