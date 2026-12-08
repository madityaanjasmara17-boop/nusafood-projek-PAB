import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../logic/auth_provider.dart';
import '../../../logic/favorite_provider.dart';
import '../../../logic/food_provider.dart';
import '../../navigation/main_navigation_bar.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/surprise_dish_modal.dart';
import '../home/widgets/food_card.dart';

/// User-first Favorites Screen with:
/// - Full Light & Dark theme fidelity
/// - Mini archipelago explorer progress & "Kocok dari Favorit" quick picker
/// - Inline island filter when favorites span multiple regions
/// - Warm, inviting empty state with "Jelajah Kuliner" CTA
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String _selectedRegion = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        final foodProvider = context.read<FoodProvider>();
        final favProvider = context.read<FavoriteProvider>();
        final auth = context.read<AuthProvider>();

        if (foodProvider.allFoods.isNotEmpty) {
          favProvider.updateAvailableFoods(foodProvider.allFoods);
        }
        final userId =
            (auth.currentUser != null && auth.currentUser!.id.isNotEmpty)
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
    final primaryText =
        isDark ? AppColors.textDarkPrimary : AppColors.textLightPrimary;
    final secondaryText =
        isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary;
    final cardBg = isDark ? AppColors.cardObsidian : AppColors.surfaceLight;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.08) : AppColors.borderLight;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Consumer<FavoriteProvider>(
          builder: (context, favProvider, _) {
            final favoriteFoods = favProvider.favoriteFoods;
            final uniqueIslands = favoriteFoods
                .map((f) => f.islandRegion)
                .where((r) => r.isNotEmpty)
                .toSet()
                .toList();

            // Reset region filter if that region no longer exists in favorites
            final effectiveRegion = (_selectedRegion == 'Semua' ||
                    uniqueIslands.contains(_selectedRegion))
                ? _selectedRegion
                : 'Semua';

            final displayedFoods = effectiveRegion == 'Semua'
                ? favoriteFoods
                : favoriteFoods
                    .where((f) => f.islandRegion == effectiveRegion)
                    .toList();

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ResponsiveUtils.maxContentWidth,
                ),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // 1. Header Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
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
                                  style: AppTypography.headlineLarge().copyWith(
                                    color: primaryText,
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
                                color: cardBg,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.primaryTerracotta
                                      .withValues(alpha: 0.4),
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

                    // 1.5 Quick Action & Island Progress Strip (when user has favorites)
                    if (favoriteFoods.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.public_rounded,
                                  size: 20,
                                  color: isDark
                                      ? AppColors.forestEmeraldLight
                                      : AppColors.forestEmeraldDark,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${uniqueIslands.length} dari 6 wilayah Nusantara terkumpul',
                                    style: AppTypography.bodySmall().copyWith(
                                      color: primaryText,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                if (favoriteFoods.length >= 2)
                                  TextButton.icon(
                                    onPressed: () {
                                      HapticFeedback.mediumImpact();
                                      SurpriseDishModal.show(
                                        context,
                                        customPool: favoriteFoods,
                                        title: 'Kocok dari Favoritmu',
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      backgroundColor: AppColors
                                          .primaryTerracotta
                                          .withValues(alpha: 0.14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.casino_rounded,
                                      size: 14,
                                      color: AppColors.primaryTerracotta,
                                    ),
                                    label: Text(
                                      'Acak',
                                      style:
                                          AppTypography.labelSmall().copyWith(
                                        color: AppColors.primaryTerracotta,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // Region Filter Pills when favorites span multiple islands
                    if (uniqueIslands.length >= 2)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SizedBox(
                            height: 36,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              children: ['Semua', ...uniqueIslands].map((reg) {
                                final isSelected = effectiveRegion == reg;
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  child: ChoiceChip(
                                    label: Text(
                                      reg,
                                      style: AppTypography.labelSmall().copyWith(
                                        color: isSelected
                                            ? Colors.white
                                            : secondaryText,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                      ),
                                    ),
                                    selected: isSelected,
                                    onSelected: (_) {
                                      HapticFeedback.selectionClick();
                                      setState(() => _selectedRegion = reg);
                                    },
                                    selectedColor: AppColors.primaryTerracotta,
                                    backgroundColor: cardBg,
                                    showCheckmark: false,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      side: BorderSide(
                                        color: isSelected
                                            ? AppColors.primaryTerracotta
                                            : borderColor,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),

                    // 2. Body: Empty State or Responsive Grid
                    if (favoriteFoods.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 36),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: cardBg,
                                  border: Border.all(
                                    color: borderColor,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: isDark ? 0.25 : 0.06,
                                      ),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.favorite_border_rounded,
                                    size: 48,
                                    color: AppColors.primaryTerracotta
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Belum Ada Favorit',
                                style: AppTypography.headlineSmall().copyWith(
                                  color: primaryText,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tandai kuliner tradisional yang Anda sukai dengan menekan tombol hati untuk menyimpannya di sini.',
                                textAlign: TextAlign.center,
                                style: AppTypography.bodyMedium().copyWith(
                                  color: secondaryText,
                                  height: 1.55,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 28),
                              SizedBox(
                                width: 210,
                                child: CustomButton(
                                  text: 'Jelajah Kuliner',
                                  iconData: Icons.explore_rounded,
                                  onPressed: () {
                                    MainNavigationScaffold.navigateToTab(
                                      context,
                                      0,
                                    );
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
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount:
                                ResponsiveUtils.getGridCrossAxisCount(context),
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio:
                                ResponsiveUtils.getGridChildAspectRatio(context),
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final food = displayedFoods[index];
                              return FoodCard(food: food);
                            },
                            childCount: displayedFoods.length,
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
