import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../data/models/food_model.dart';
import '../../../widgets/heart_button.dart';

/// Modular parallax header for [FoodDetailScreen] (Pertemuan 11 & 12).
///
/// Renders the full-bleed hero image inside a [Stack] overlaid with frosted
/// custom back and copy-recipe buttons, an animated [HeartButton], and bottom
/// category/rating badges.
class DetailHeader extends StatelessWidget {
  /// Dish whose hero photo and metadata badges are displayed.
  final FoodModel food;

  /// Whether [food] is currently saved in the user's favorites.
  final bool isFavorite;

  /// Callback triggered when the user taps the copy-recipe button.
  final VoidCallback onCopyRecipe;

  /// Callback triggered when the user toggles the favorite button.
  final VoidCallback onToggleFavorite;

  /// Creates a [DetailHeader] sliver.
  const DetailHeader({
    super.key,
    required this.food,
    required this.isFavorite,
    required this.onCopyRecipe,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final cardBg = isDark ? AppColors.cardObsidian : AppColors.surfaceLight;

    return SliverAppBar(
      expandedHeight: ResponsiveUtils.isDesktop(context)
          ? 400.0
          : (ResponsiveUtils.isTablet(context) ? 360.0 : 340.0),
      pinned: true,
      stretch: true,
      backgroundColor: scaffoldBg,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: _FrostedCircleButton(
          tooltip: 'Kembali',
          icon: Icons.arrow_back_ios_new_rounded,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 6.0),
          child: _FrostedCircleButton(
            tooltip: 'Salin Resep',
            icon: Icons.copy_rounded,
            onPressed: onCopyRecipe,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12.0),
          child: HeartButton(
            isFavorite: isFavorite,
            size: 22,
            useGlassmorphism: true,
            onTap: onToggleFavorite,
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'food-image-${food.id}',
              child: Image.asset(
                food.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) {
                  return Container(
                    color: cardBg,
                    child: const Center(
                      child: Icon(
                        Icons.restaurant_rounded,
                        size: 64,
                        color: AppColors.kunyitGold,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Adaptive transition gradient into scaffold surface
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.55),
                    Colors.transparent,
                    scaffoldBg.withValues(alpha: 0.80),
                    scaffoldBg,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.42, 0.86, 1.0],
                ),
              ),
            ),

            // Category & Rating badges anchored to bottom of hero photo
            Positioned(
              bottom: 16,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTerracotta,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryTerracotta
                              .withValues(alpha: 0.35),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Text(
                      food.category,
                      style: AppTypography.labelSmall().copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.68),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.kunyitGold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: AppColors.kunyitGold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${food.rating.toStringAsFixed(1)} / 5.0',
                          style: AppTypography.labelSmall().copyWith(
                            color: AppColors.kunyitGold,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FrostedCircleButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  const _FrostedCircleButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.42),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: IconButton(
            tooltip: tooltip,
            icon: Icon(icon, size: 18, color: Colors.white),
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }
}
