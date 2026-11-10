import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../data/models/food_model.dart';
import '../../../logic/auth_provider.dart';
import '../../../logic/favorite_provider.dart';
import '../../widgets/heart_button.dart';

/// Michelin-grade luxury FoodDetailScreen complying with GDD Section 3.3:
/// - Parallax SliverAppBar with 45% screen coverage and hero photo transition
/// - Floating HeartButton with heartbeat animation synchronized to FavoriteProvider
/// - Core heritage metadata (City, Province, Island chip, Category badge, Star rating)
/// - Complete History & Philosophy narrative section
/// - Sensory taste characteristics & aromatic description section
/// - Traditional staple ingredients & spice chips section
/// - Step-by-step traditional culinary recipe steps
/// - Vintage fun fact quote card
class FoodDetailScreen extends StatelessWidget {
  final FoodModel? food;

  const FoodDetailScreen({super.key, this.food});

  @override
  Widget build(BuildContext context) {
    if (food == null) {
      return Scaffold(
        backgroundColor: AppColors.darkOled,
        appBar: AppBar(
          backgroundColor: AppColors.darkOled,
          title: const Text('Detail Kuliner'),
        ),
        body: const Center(
          child: Text(
            'Informasi kuliner tidak ditemukan',
            style: TextStyle(color: AppColors.textDarkSecondary),
          ),
        ),
      );
    }

    final item = food!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ResponsiveUtils.maxDetailWidth),
          child: Consumer<FavoriteProvider>(
            builder: (context, favProvider, _) {
              final isFav = favProvider.isFavorite(item.id);

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // 1. Parallax SliverAppBar with Hero Photo
                  SliverAppBar(
                    expandedHeight: ResponsiveUtils.isDesktop(context)
                        ? 400.0
                        : (ResponsiveUtils.isTablet(context) ? 360.0 : 340.0),
                    pinned: true,
                    stretch: true,
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    elevation: 0,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ClipOval(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.40),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                            width: 1,
                          ),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: HeartButton(
                      isFavorite: isFav,
                      size: 22,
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
                        await favProvider.toggleFavorite(item);
                        if (context.mounted) {
                          final isNowFav = favProvider.isFavorite(item.id);
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(
                                    isNowFav
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    color: isNowFav
                                        ? AppColors.heartActive
                                        : Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      isNowFav
                                          ? '${item.name} disimpan ke Favorit'
                                          : '${item.name} dihapus dari Favorit',
                                    ),
                                  ),
                                ],
                              ),
                              action: !isNowFav
                                  ? SnackBarAction(
                                      label: 'Batalkan',
                                      textColor: AppColors.kunyitGold,
                                      onPressed: () {
                                        favProvider.undoRemoveFavorite();
                                      },
                                    )
                                  : null,
                            ),
                          );
                        }
                      },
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
                      // Hero Photographic Dish Asset
                      Hero(
                        tag: 'food-image-${item.id}',
                        child: Image.asset(
                          item.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) {
                            return Container(
                              color: AppColors.cardObsidian,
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

                      // Gradient overlay for readability of back & favorite buttons and bottom title
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.60),
                              Colors.transparent,
                              AppColors.darkOled.withValues(alpha: 0.85),
                              AppColors.darkOled,
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.40, 0.85, 1.0],
                          ),
                        ),
                      ),

                      // Rating & Island Badges at bottom of cover
                      Positioned(
                        bottom: 16,
                        left: 20,
                        right: 20,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryTerracotta,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                item.category,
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
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.kunyitGold.withValues(alpha: 0.4),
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
                                    '${item.rating.toStringAsFixed(1)} / 5.0',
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
              ),

              // 2. Dish Detail Content Body
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Dish Title
                      Text(
                        item.name,
                        style: AppTypography.headlineLarge().copyWith(
                          color: AppColors.textDarkPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 26,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Origin & Island Metadata Chips
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color: AppColors.errorRed,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${item.originCity}, ${item.originProvince}',
                            style: AppTypography.bodyMedium().copyWith(
                              color: AppColors.textDarkSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.elevatedObsidian,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Text(
                              item.islandRegion,
                              style: AppTypography.labelSmall().copyWith(
                                color: AppColors.kunyitGold,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Sensory Taste Characteristics Chips
                      if (item.tasteCharacteristics.isNotEmpty) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: item.tasteCharacteristics.map((taste) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cardObsidian,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.forestEmerald.withValues(alpha: 0.35),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.restaurant_menu_rounded,
                                    size: 13,
                                    color: AppColors.forestEmerald,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    taste,
                                    style: AppTypography.labelSmall().copyWith(
                                      color: AppColors.forestEmerald,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Description Section
                      _buildSectionCard(
                        icon: Icons.notes_rounded,
                        iconColor: AppColors.kunyitGold,
                        title: 'Karakteristik & Sensasi Rasa',
                        child: Text(
                          item.description,
                          style: AppTypography.bodyMedium().copyWith(
                            color: AppColors.textDarkSecondary,
                            height: 1.65,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // History & Heritage Narrative Section
                      _buildSectionCard(
                        icon: Icons.auto_stories_rounded,
                        iconColor: AppColors.primaryTerracotta,
                        title: 'Sejarah & Filosofi Nusantara',
                        child: Text(
                          item.history,
                          style: AppTypography.bodyMedium().copyWith(
                            color: AppColors.textDarkPrimary,
                            height: 1.7,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Ingredients Section
                      if (item.ingredients.isNotEmpty) ...[
                        _buildSectionCard(
                          icon: Icons.kitchen_rounded,
                          iconColor: AppColors.forestEmerald,
                          title: 'Bahan Pokok & Bumbu Tradisional',
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: item.ingredients.map((ing) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.elevatedObsidian,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.08),
                                  ),
                                ),
                                child: Text(
                                  '• $ing',
                                  style: AppTypography.bodySmall().copyWith(
                                    color: AppColors.textDarkPrimary,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12.5,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Traditional Recipe Steps Section
                      if (item.recipeSteps.isNotEmpty) ...[
                        _buildSectionCard(
                          icon: Icons.format_list_numbered_rounded,
                          iconColor: AppColors.kunyitGold,
                          title: 'Tata Cara Penyajian & Resep',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: item.recipeSteps.asMap().entries.map((entry) {
                              final stepNumber = entry.key + 1;
                              final stepText = entry.value;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      margin: const EdgeInsets.only(top: 2, right: 12),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primaryTerracotta,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '$stepNumber',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        stepText,
                                        style: AppTypography.bodyMedium().copyWith(
                                          color: AppColors.textDarkSecondary,
                                          height: 1.5,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Vintage Fun Fact Box
                      if (item.funFact != null && item.funFact!.trim().isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.cardObsidian,
                            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                            border: Border.all(
                              color: AppColors.kunyitGold.withValues(alpha: 0.35),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.kunyitGold.withValues(alpha: 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.lightbulb_rounded,
                                    color: AppColors.kunyitGold,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Tahukah Anda?',
                                    style: AppTypography.titleMedium().copyWith(
                                      color: AppColors.kunyitGold,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.funFact!,
                                style: AppTypography.bodyMedium().copyWith(
                                  color: AppColors.textDarkPrimary,
                                  fontStyle: FontStyle.italic,
                                  height: 1.55,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  ),
);
  }

  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardObsidian,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTypography.titleMedium().copyWith(
                  color: AppColors.textDarkPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
