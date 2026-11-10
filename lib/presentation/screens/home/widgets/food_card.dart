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

/// Luxury 2-column food card complying with GDD Section 3.2:
/// - 4:3 Aspect ratio photographic thumbnail with soft drop shadow
/// - Hero image transition (`'food-image-${food.id}'`)
/// - Culinary category badge with dynamic heritage tints
/// - Heritage title with location pin and star rating
/// - Floating interactive HeartButton with heartbeat animation
class FoodCard extends StatelessWidget {
  final FoodModel food;
  final VoidCallback? onTap;

  const FoodCard({
    super.key,
    required this.food,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<FavoriteProvider>(
      builder: (context, favProvider, _) {
        final isFav = favProvider.isFavorite(food.id);

        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardObsidian : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : AppColors.borderLight,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap ??
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FoodDetailScreen(food: food),
                        ),
                      );
                    },
                splashColor: AppColors.primaryTerracotta.withValues(alpha: 0.15),
                highlightColor: Colors.white.withValues(alpha: 0.03),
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
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.elevatedObsidian,
                                        AppColors.cardObsidian,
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
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        // Gradient shadow at bottom of image for contrast
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withValues(alpha: 0.35),
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.45),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [0.0, 0.5, 1.0],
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
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTerracotta.withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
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
                                fontSize: 10,
                                letterSpacing: 0.3,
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
                              color: Colors.black.withValues(alpha: 0.65),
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
                                const SizedBox(width: 3),
                                Text(
                                  food.rating.toStringAsFixed(1),
                                  style: AppTypography.labelSmall().copyWith(
                                    color: AppColors.kunyitGold,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    // 2. Dish Content Body
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Dish Name
                          Text(
                            food.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium().copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                              color: isDark
                                  ? AppColors.textDarkPrimary
                                  : AppColors.textLightPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Location Pin & Origin
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 13,
                                color: AppColors.errorRed,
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
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
