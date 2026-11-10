import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../logic/auth_provider.dart';
import '../../../logic/favorite_provider.dart';
import '../../../logic/food_provider.dart';
import '../../navigation/main_navigation_bar.dart';
import '../../widgets/custom_button.dart';
import '../home/widgets/food_card.dart';

/// Luxury Favorites Screen complying with GDD Section 3.5:
/// - Isolated per logged-in user (QA-05 compliance)
/// - Responsive 2-column grid of bookmarked dishes
/// - Instant sync when toggling favorite states
/// - Elegant empty state with warm culinary invitation and "Jelajah Kuliner" CTA
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    // Ensure the favorite provider's food registry and active user are updated
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        final foodProvider = context.read<FoodProvider>();
        final favProvider = context.read<FavoriteProvider>();
        final auth = context.read<AuthProvider>();

        if (foodProvider.allFoods.isNotEmpty) {
          favProvider.updateAvailableFoods(foodProvider.allFoods);
        }
        final userId = (auth.currentUser != null && auth.currentUser!.id.isNotEmpty)
            ? auth.currentUser!.id
            : 'guest_user';
        if (favProvider.currentUserId != userId) {
          favProvider.loadFavorites(userId);
        }
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Consumer<FavoriteProvider>(
          builder: (context, favProvider, _) {
            final favoriteFoods = favProvider.favoriteFoods;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: ResponsiveUtils.maxContentWidth),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                // 1. Header Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.favorite_rounded,
                                  size: 16,
                                  color: AppColors.primaryTerracotta,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Koleksi Pribadi',
                                  style: AppTypography.labelSmall().copyWith(
                                    color: AppColors.primaryTerracotta,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Koleksi Favorit',
                              style: AppTypography.headlineMedium().copyWith(
                                color: isDark
                                    ? AppColors.textDarkPrimary
                                    : AppColors.textLightPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 24,
                              ),
                            ),
                          ],
                        ),

                        // Count Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.cardObsidian
                                : AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primaryTerracotta.withValues(alpha: 0.35),
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            '${favoriteFoods.length} Hidangan',
                            style: AppTypography.labelSmall().copyWith(
                              color: AppColors.primaryTerracotta,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. Body: Empty State or 2-Column Grid
                if (favoriteFoods.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Luxury Empty Illustration Circle
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.cardObsidian,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                Icons.favorite_border_rounded,
                                size: 48,
                                color: AppColors.primaryTerracotta.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          Text(
                            'Belum Ada Favorit',
                            style: AppTypography.headlineSmall().copyWith(
                              color: AppColors.textDarkPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Text(
                            'Tandai kuliner tradisional yang Anda sukai dengan menekan tombol hati untuk menyimpannya di sini.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyMedium().copyWith(
                              color: AppColors.textDarkSecondary,
                              height: 1.55,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 28),

                          // CTA Button
                          SizedBox(
                            width: 200,
                            child: CustomButton(
                              text: 'Jelajah Kuliner',
                              iconData: Icons.explore_rounded,
                              onPressed: () {
                                MainNavigationScaffold.navigateToTab(context, 0);
                              },
                            ),
                          ),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveUtils.getGridCrossAxisCount(context),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: ResponsiveUtils.getGridChildAspectRatio(context),
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final food = favoriteFoods[index];
                          return FoodCard(food: food);
                        },
                        childCount: favoriteFoods.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
        ),
      ),
    );
  }
}
