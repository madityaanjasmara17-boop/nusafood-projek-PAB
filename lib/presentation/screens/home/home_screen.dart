import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../logic/auth_provider.dart';
import '../../../logic/food_provider.dart';
import '../search/search_screen.dart';
import 'widgets/curated_carousel.dart';
import 'widgets/filter_bottom_sheet.dart';
import 'widgets/food_card.dart';

/// Luxury Home Dashboard for Nusa Food complying with GDD Section 3.2:
/// - Personalized time-aware greeting header with gradient user avatar
/// - Interactive quick search launcher with animated placeholder
/// - Curated cinematic carousel of Nusantara culinary masterpieces
/// - Horizontal island category filter chips with animated transitions
/// - Staggered 2-column food grid with 4:3 cards and hero transitions
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Ensure foods are loaded into memory
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final foodProvider = context.read<FoodProvider>();
      if (foodProvider.allFoods.isEmpty && !foodProvider.isLoading) {
        foodProvider.loadFoods();
      }
    });
  }

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) {
      return 'Selamat Pagi';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat Siang';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Consumer2<AuthProvider, FoodProvider>(
          builder: (context, authProvider, foodProvider, _) {
            final user = authProvider.currentUser;
            final userName = (user?.name != null && user!.name.trim().isNotEmpty)
                ? user.name.trim()
                : 'Pencinta Kuliner';

            final allFoods = foodProvider.allFoods;
            final recommendedFoods = foodProvider.recommendedFoods.isNotEmpty
                ? foodProvider.recommendedFoods
                : allFoods.take(5).toList();

            final filteredFoods = foodProvider.filteredFoods;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: ResponsiveUtils.maxContentWidth),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                // 1. Personalized User Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.wb_twilight_rounded,
                                    size: 14,
                                    color: AppColors.kunyitGold,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${_getTimeGreeting()}, $userName',
                                    style: AppTypography.labelSmall().copyWith(
                                      color: AppColors.kunyitGold,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Beranda Nusantara',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.headlineMedium().copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 22,
                                  color: isDark
                                      ? AppColors.textDarkPrimary
                                      : AppColors.textLightPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Gradient Avatar
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primaryTerracotta,
                                AppColors.kunyitGoldDark,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryTerracotta.withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.18),
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              userName.isNotEmpty ? userName[0].toUpperCase() : 'N',
                              style: AppTypography.titleMedium().copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. Interactive Quick Search Bar Launcher & Dedicated Filter Trigger
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardObsidian : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : AppColors.borderLight,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Search Launcher Area
                          Expanded(
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SearchScreen(),
                                    ),
                                  );
                                },
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(14),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 13,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.search_rounded,
                                        color: AppColors.primaryTerracotta,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Cari rendang, pempek, rawon, soto...',
                                          style: AppTypography.bodyMedium().copyWith(
                                            color: isDark
                                                ? AppColors.textDarkSecondary.withValues(alpha: 0.7)
                                                : AppColors.textLightSecondary,
                                            fontSize: 13.5,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Vertical divider
                          Container(
                            height: 24,
                            width: 1,
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.1)
                                : AppColors.borderLight,
                          ),

                          // Dedicated Filter Button
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              key: const Key('home_filter_button'),
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                CulinaryFilterBottomSheet.show(context);
                              },
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(14),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: (foodProvider.selectedTaste != 'Semua' ||
                                            foodProvider.selectedCategory != 'Semua')
                                        ? AppColors.primaryTerracotta
                                        : (isDark
                                            ? AppColors.elevatedObsidian
                                            : AppColors.surfaceLightSecondary),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.tune_rounded,
                                    size: 18,
                                    color: (foodProvider.selectedTaste != 'Semua' ||
                                            foodProvider.selectedCategory != 'Semua')
                                        ? Colors.white
                                        : AppColors.kunyitGold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Active Filter Badges Bar (if Taste or Category filter active)
                if (foodProvider.selectedTaste != 'Semua' ||
                    foodProvider.selectedCategory != 'Semua') ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Filter Aktif:',
                            style: AppTypography.labelSmall().copyWith(
                              color: AppColors.kunyitGold,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (foodProvider.selectedTaste != 'Semua')
                            Chip(
                              avatar: const Icon(Icons.restaurant_menu_rounded, size: 14, color: Colors.white),
                              label: Text('Rasa: ${foodProvider.selectedTaste}'),
                              labelStyle: const TextStyle(fontSize: 11, color: Colors.white),
                              backgroundColor: AppColors.primaryTerracotta,
                              deleteIcon: const Icon(Icons.close, size: 14, color: Colors.white),
                              onDeleted: () => foodProvider.selectTaste('Semua'),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                            ),
                          if (foodProvider.selectedCategory != 'Semua')
                            Chip(
                              avatar: const Icon(Icons.category_rounded, size: 14, color: Colors.white),
                              label: Text('Kategori: ${foodProvider.selectedCategory}'),
                              labelStyle: const TextStyle(fontSize: 11, color: Colors.white),
                              backgroundColor: AppColors.deepNavySlate,
                              deleteIcon: const Icon(Icons.close, size: 14, color: Colors.white),
                              onDeleted: () => foodProvider.selectCategory('Semua'),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SliverToBoxAdapter(child: SizedBox(height: 18)),

                // 3. Curated Carousel Header & Carousel
                if (recommendedFoods.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Rekomendasi Nusantara',
                            style: AppTypography.titleMedium().copyWith(
                              color: AppColors.textDarkPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Pilihan Kurator',
                            style: AppTypography.labelSmall().copyWith(
                              color: AppColors.kunyitGold,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  SliverToBoxAdapter(
                    child: CuratedCarousel(foods: recommendedFoods),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                ],

                // 4. Horizontal Island Category Filter Chips
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.explore_outlined,
                              size: 18,
                              color: AppColors.primaryTerracotta,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Jelajah Kepulauan',
                              style: AppTypography.titleMedium().copyWith(
                                color: AppColors.textDarkPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 38,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: FoodProvider.islandFilterChips.length,
                          itemBuilder: (context, index) {
                            final island = FoodProvider.islandFilterChips[index];
                            final isSelected =
                                foodProvider.selectedIsland.toLowerCase() ==
                                    island.toLowerCase();

                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOut,
                                child: ChoiceChip(
                                  key: ValueKey('island_chip_$island'),
                                  label: Text(
                                    island,
                                    style: AppTypography.labelSmall().copyWith(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textDarkSecondary,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      fontSize: 12,
                                    ),
                                  ),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    HapticFeedback.selectionClick();
                                    foodProvider.selectIsland(island);
                                  },
                                  selectedColor: AppColors.primaryTerracotta,
                                  backgroundColor: AppColors.cardObsidian,
                                  showCheckmark: false,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: BorderSide(
                                      color: isSelected
                                          ? AppColors.primaryTerracotta
                                          : Colors.white.withValues(alpha: 0.08),
                                      width: 1,
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // 5. Section Header for Food Grid
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Koleksi Tradisional (${filteredFoods.length})',
                          style: AppTypography.titleMedium().copyWith(
                            color: isDark
                                ? AppColors.textDarkPrimary
                                : AppColors.textLightPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        if (foodProvider.selectedIsland != 'Semua' ||
                            foodProvider.selectedTaste != 'Semua' ||
                            foodProvider.selectedCategory != 'Semua')
                          GestureDetector(
                            onTap: () {
                              foodProvider.resetFilters();
                            },
                            child: Text(
                              'Reset Filter',
                              style: AppTypography.labelSmall().copyWith(
                                color: AppColors.primaryTerracotta,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 8)),

                // 6. Staggered 2-Column Culinary Grid
                if (filteredFoods.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 40,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.ramen_dining_rounded,
                            size: 64,
                            color: AppColors.textDarkSecondary.withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Belum Ada Kuliner',
                            style: AppTypography.titleMedium().copyWith(
                              color: AppColors.textDarkPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tidak ada hidangan untuk wilayah ${foodProvider.selectedIsland}.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall().copyWith(
                              color: AppColors.textDarkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveUtils.getGridCrossAxisCount(context),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: ResponsiveUtils.getGridChildAspectRatio(context),
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final food = filteredFoods[index];
                          return FoodCard(food: food);
                        },
                        childCount: filteredFoods.length,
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
