import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../logic/auth_provider.dart';
import '../../../logic/food_provider.dart';
import '../../navigation/main_navigation_bar.dart';
import '../../widgets/batik_pattern_painter.dart';
import '../../widgets/surprise_dish_modal.dart';
import '../search/search_screen.dart';
import 'widgets/curated_carousel.dart';
import 'widgets/filter_bottom_sheet.dart';
import 'widgets/food_card.dart';

/// User-first Home Dashboard for Nusa Food:
/// - Full Light & Dark theme contrast fidelity
/// - Time-aware personalized greeting with tappable profile avatar
/// - Quick Search bar + Filter button with active filter badge
/// - Interactive "Kocok Rasa Nusantara" surprise culinary discovery banner
/// - Curated cinematic carousel of top-rated Nusantara masterpieces
/// - Horizontal island filter chips + inline sorting selector
/// - Responsive culinary grid with smooth empty state recovery
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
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

  IconData _getGreetingIcon() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 11) return Icons.wb_sunny_rounded;
    if (hour >= 11 && hour < 15) return Icons.light_mode_rounded;
    if (hour >= 15 && hour < 18) return Icons.wb_twilight_rounded;
    return Icons.nights_stay_rounded;
  }

  void _showSortMenu(BuildContext context, FoodProvider foodProvider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ResponsiveUtils.maxBottomSheetWidth,
            ),
            child: Container(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(sheetCtx).padding.bottom + 20,
              ),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardObsidian : AppColors.surfaceLight,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppDimens.radiusXl),
                ),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : AppColors.borderLight,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.22)
                            : Colors.black.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    'Urutkan Hidangan',
                    style: AppTypography.titleMedium().copyWith(
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppColors.textDarkPrimary
                          : AppColors.textLightPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...FoodProvider.sortOptions.entries.map((entry) {
                    final isSelected = foodProvider.sortBy == entry.key;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      tileColor: isSelected
                          ? AppColors.primaryTerracotta.withValues(alpha: 0.12)
                          : Colors.transparent,
                      leading: Icon(
                        isSelected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: isSelected
                            ? AppColors.primaryTerracotta
                            : (isDark
                                ? AppColors.textDarkSecondary
                                : AppColors.textLightSecondary),
                        size: 20,
                      ),
                      title: Text(
                        entry.value,
                        style: AppTypography.bodyMedium().copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isDark
                              ? AppColors.textDarkPrimary
                              : AppColors.textLightPrimary,
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        foodProvider.setSortBy(entry.key);
                        Navigator.pop(sheetCtx);
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.textDarkPrimary : AppColors.textLightPrimary;
    final secondaryText =
        isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary;
    final accentGold = isDark ? AppColors.kunyitGold : AppColors.kunyitGoldDark;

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
            final activeFilterCount =
                (foodProvider.selectedTaste != 'Semua' ? 1 : 0) +
                    (foodProvider.selectedCategory != 'Semua' ? 1 : 0);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ResponsiveUtils.maxContentWidth,
                ),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // 1. Personalized User Header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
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
                                      Icon(
                                        _getGreetingIcon(),
                                        size: 14,
                                        color: accentGold,
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          '${_getTimeGreeting()}, $userName',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.labelSmall()
                                              .copyWith(
                                            color: accentGold,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Beranda Nusantara',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        AppTypography.headlineLarge().copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 24,
                                      color: primaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Tappable Gradient Avatar -> Navigates to Profile Tab
                            Tooltip(
                              message: 'Lihat Profil & Paspor Rasa',
                              child: InkWell(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  MainNavigationScaffold.navigateToTab(
                                    context,
                                    3,
                                  );
                                },
                                customBorder: const CircleBorder(),
                                child: Container(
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
                                        color: AppColors.primaryTerracotta
                                            .withValues(alpha: 0.35),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.25),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      userName.isNotEmpty
                                          ? userName[0].toUpperCase()
                                          : 'N',
                                      style:
                                          AppTypography.titleMedium().copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 18,
                                      ),
                                    ),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 4,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.cardObsidian
                                : AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : AppColors.borderLight,
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withValues(alpha: isDark ? 0.22 : 0.06),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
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
                                      left: Radius.circular(16),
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
                                              style: AppTypography.bodyMedium()
                                                  .copyWith(
                                                color: secondaryText,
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

                              // Dedicated Filter Button with active count badge
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  key: const Key('home_filter_button'),
                                  onTap: () {
                                    HapticFeedback.mediumImpact();
                                    CulinaryFilterBottomSheet.show(context);
                                  },
                                  borderRadius: const BorderRadius.horizontal(
                                    right: Radius.circular(16),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            color: activeFilterCount > 0
                                                ? AppColors.primaryTerracotta
                                                : (isDark
                                                    ? AppColors.elevatedObsidian
                                                    : AppColors
                                                        .surfaceLightSecondary),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            Icons.tune_rounded,
                                            size: 18,
                                            color: activeFilterCount > 0
                                                ? Colors.white
                                                : accentGold,
                                          ),
                                        ),
                                        if (activeFilterCount > 0)
                                          Positioned(
                                            top: -4,
                                            right: -4,
                                            child: Container(
                                              width: 16,
                                              height: 16,
                                              decoration: const BoxDecoration(
                                                color: AppColors.kunyitGoldDark,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Center(
                                                child: Text(
                                                  '$activeFilterCount',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w800,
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
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Active Filter Badges Bar (if Taste or Category filter active)
                    if (activeFilterCount > 0) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Filter Aktif:',
                                style: AppTypography.labelSmall().copyWith(
                                  color: accentGold,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (foodProvider.selectedTaste != 'Semua')
                                Chip(
                                  avatar: const Icon(
                                    Icons.restaurant_menu_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  label:
                                      Text('Rasa: ${foodProvider.selectedTaste}'),
                                  labelStyle: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                  ),
                                  backgroundColor: AppColors.primaryTerracotta,
                                  deleteIcon: const Icon(
                                    Icons.close,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  onDeleted: () =>
                                      foodProvider.selectTaste('Semua'),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                ),
                              if (foodProvider.selectedCategory != 'Semua')
                                Chip(
                                  avatar: const Icon(
                                    Icons.category_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  label: Text(
                                    'Kategori: ${foodProvider.selectedCategory}',
                                  ),
                                  labelStyle: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                  ),
                                  backgroundColor: AppColors.deepNavySlate,
                                  deleteIcon: const Icon(
                                    Icons.close,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  onDeleted: () =>
                                      foodProvider.selectCategory('Semua'),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SliverToBoxAdapter(child: SizedBox(height: 16)),

                    // 3. Curated Carousel Header & Carousel
                    if (recommendedFoods.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Rekomendasi Nusantara',
                                style: AppTypography.titleMedium().copyWith(
                                  color: primaryText,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16.5,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: accentGold.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Pilihan Kurator',
                                  style: AppTypography.labelSmall().copyWith(
                                    color: accentGold,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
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
                      const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    ],

                    // 3.5 Interactive "Kocok Rasa Nusantara" Surprise Discovery Banner
                    if (allFoods.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              key: const Key('home_surprise_dish_button'),
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                SurpriseDishModal.show(context);
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: isDark
                                          ? const [
                                              Color(0xFF28232A),
                                              Color(0xFF1F2433),
                                            ]
                                          : const [
                                              Color(0xFF3D405B),
                                              Color(0xFF2B2D42),
                                            ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.kunyitGold
                                          .withValues(alpha: 0.28),
                                      width: 1,
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned.fill(
                                        child: CustomPaint(
                                          painter: BatikKawungPainter(
                                            color: AppColors.kunyitGold
                                                .withValues(alpha: 0.06),
                                            spacing: 34,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 14,
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 44,
                                              height: 44,
                                              decoration: BoxDecoration(
                                                gradient: AppColors
                                                    .primaryButtonGradient,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: AppColors
                                                        .primaryTerracotta
                                                        .withValues(alpha: 0.4),
                                                    blurRadius: 10,
                                                    offset: const Offset(0, 3),
                                                  ),
                                                ],
                                              ),
                                              child: const Icon(
                                                Icons.casino_rounded,
                                                color: Colors.white,
                                                size: 24,
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Bingung Mau Masak Apa?',
                                                    style: AppTypography
                                                            .titleSmall()
                                                        .copyWith(
                                                      color: AppColors.warmSand,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      fontSize: 14.5,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    'Kocok Rasa untuk kejutan kuliner Nusantara',
                                                    style: AppTypography
                                                            .bodySmall()
                                                        .copyWith(
                                                      color: AppColors.warmSand
                                                          .withValues(
                                                              alpha: 0.78),
                                                      fontSize: 11.5,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.kunyitGold,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                'Kocok',
                                                style:
                                                    AppTypography.labelSmall()
                                                        .copyWith(
                                                  color:
                                                      const Color(0xFF1E1B18),
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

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
                                    color: primaryText,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 40,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: FoodProvider.islandFilterChips.length,
                              itemBuilder: (context, index) {
                                final island =
                                    FoodProvider.islandFilterChips[index];
                                final isSelected =
                                    foodProvider.selectedIsland.toLowerCase() ==
                                        island.toLowerCase();

                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  child: ChoiceChip(
                                    key: ValueKey('island_chip_$island'),
                                    label: Text(
                                      island,
                                      style: AppTypography.labelSmall().copyWith(
                                        color: isSelected
                                            ? Colors.white
                                            : secondaryText,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                    selected: isSelected,
                                    onSelected: (selected) {
                                      HapticFeedback.selectionClick();
                                      foodProvider.selectIsland(island);
                                    },
                                    selectedColor: AppColors.primaryTerracotta,
                                    backgroundColor: isDark
                                        ? AppColors.cardObsidian
                                        : AppColors.surfaceLight,
                                    showCheckmark: false,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      side: BorderSide(
                                        color: isSelected
                                            ? AppColors.primaryTerracotta
                                            : (isDark
                                                ? Colors.white
                                                    .withValues(alpha: 0.10)
                                                : AppColors.borderLight),
                                        width: 1,
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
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

                    // 5. Section Header for Food Grid + Sort Pill
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Koleksi Tradisional (${filteredFoods.length})',
                                style: AppTypography.titleMedium().copyWith(
                                  color: primaryText,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (foodProvider.hasActiveFilters) ...[
                                  GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      foodProvider.resetFilters();
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 10),
                                      child: Text(
                                        'Reset Filter',
                                        style: AppTypography.labelSmall()
                                            .copyWith(
                                          color: AppColors.primaryTerracotta,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                InkWell(
                                  onTap: () =>
                                      _showSortMenu(context, foodProvider),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.cardObsidian
                                          : AppColors.surfaceLight,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: foodProvider.sortBy != 'default'
                                            ? AppColors.primaryTerracotta
                                            : (isDark
                                                ? Colors.white
                                                    .withValues(alpha: 0.10)
                                                : AppColors.borderLight),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.sort_rounded,
                                          size: 14,
                                          color: foodProvider.sortBy != 'default'
                                              ? AppColors.primaryTerracotta
                                              : secondaryText,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          FoodProvider.sortOptions[
                                                  foodProvider.sortBy] ??
                                              'Urutkan',
                                          style: AppTypography.labelSmall()
                                              .copyWith(
                                            color:
                                                foodProvider.sortBy != 'default'
                                                    ? AppColors.primaryTerracotta
                                                    : secondaryText,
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
                          ],
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 10)),

                    // 6. Responsive Culinary Grid
                    if (filteredFoods.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 40,
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 84,
                                height: 84,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDark
                                      ? AppColors.cardObsidian
                                      : AppColors.surfaceLight,
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : AppColors.borderLight,
                                  ),
                                ),
                                child: Icon(
                                  Icons.ramen_dining_rounded,
                                  size: 42,
                                  color: AppColors.primaryTerracotta
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Belum Ada Kuliner',
                                style: AppTypography.titleMedium().copyWith(
                                  color: primaryText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tidak ada hidangan untuk filter ${foodProvider.selectedIsland}.',
                                textAlign: TextAlign.center,
                                style: AppTypography.bodySmall().copyWith(
                                  color: secondaryText,
                                ),
                              ),
                              const SizedBox(height: 16),
                              OutlinedButton.icon(
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  foodProvider.resetFilters();
                                },
                                icon: const Icon(Icons.refresh_rounded, size: 16),
                                label: const Text('Tampilkan Semua Kuliner'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primaryTerracotta,
                                  side: const BorderSide(
                                    color: AppColors.primaryTerracotta,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 108),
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
