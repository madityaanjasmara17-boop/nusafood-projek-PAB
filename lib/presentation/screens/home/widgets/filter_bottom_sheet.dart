import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../logic/food_provider.dart';

/// Interactive modal sheet enabling users to filter culinary catalog by:
/// - Origin region / Island (Asal Daerah)
/// - Taste characteristics (Rasa: Pedas, Manis, Gurih, Asam, dll.)
/// - Culinary category (Makanan Berat, Jajanan Khas, dll.)
/// Shows live matching dish count so users never hit blind empty states.
class CulinaryFilterBottomSheet extends StatefulWidget {
  const CulinaryFilterBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CulinaryFilterBottomSheet(),
    );
  }

  @override
  State<CulinaryFilterBottomSheet> createState() =>
      _CulinaryFilterBottomSheetState();
}

class _CulinaryFilterBottomSheetState extends State<CulinaryFilterBottomSheet> {
  late String _tempIsland;
  late String _tempTaste;
  late String _tempCategory;

  @override
  void initState() {
    super.initState();
    final foodProvider = context.read<FoodProvider>();
    _tempIsland = foodProvider.selectedIsland;
    _tempTaste = foodProvider.selectedTaste;
    _tempCategory = foodProvider.selectedCategory;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foodProvider = context.watch<FoodProvider>();
    final matchCount = foodProvider.countMatchingFilters(
      island: _tempIsland,
      category: _tempCategory,
      taste: _tempTaste,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ResponsiveUtils.maxBottomSheetWidth,
        ),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            AppDimens.paddingLg,
            AppDimens.paddingMd,
            AppDimens.paddingLg,
            MediaQuery.of(context).padding.bottom + AppDimens.paddingLg,
          ),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardObsidian : AppColors.surfaceLight,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppDimens.radiusXl),
            ),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : AppColors.borderLight,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 30,
                offset: Offset(0, -8),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Drag Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.25)
                          : Colors.black.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Sheet Title & Close Action
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTerracotta
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              color: AppColors.primaryTerracotta,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Filter Kuliner Nusantara',
                                  style: AppTypography.titleMedium().copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 17,
                                    color: isDark
                                        ? AppColors.textDarkPrimary
                                        : AppColors.textLightPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Sesuaikan asal daerah, rasa, dan kategori',
                                  style: AppTypography.bodySmall().copyWith(
                                    color: isDark
                                        ? AppColors.textDarkSecondary
                                        : AppColors.textLightSecondary,
                                    fontSize: 11.5,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textLightSecondary,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Live Match Preview Banner
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: matchCount > 0
                        ? AppColors.forestEmerald.withValues(alpha: 0.12)
                        : AppColors.warning.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: matchCount > 0
                          ? AppColors.forestEmerald.withValues(alpha: 0.3)
                          : AppColors.kunyitGoldDark.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        matchCount > 0
                            ? Icons.check_circle_outline_rounded
                            : Icons.info_outline_rounded,
                        size: 16,
                        color: matchCount > 0
                            ? (isDark
                                ? AppColors.forestEmeraldLight
                                : AppColors.forestEmeraldDark)
                            : AppColors.kunyitGoldDark,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          matchCount > 0
                              ? '$matchCount hidangan cocok dengan pilihan Anda'
                              : 'Kombinasi ini belum ada — coba longgarkan filter',
                          style: AppTypography.labelSmall().copyWith(
                            color: isDark
                                ? AppColors.textDarkPrimary
                                : AppColors.textLightPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 1. FILTER ASAL DAERAH / WILAYAH
                _buildSectionHeader(
                  title: 'Asal Daerah / Wilayah',
                  icon: Icons.map_rounded,
                  isDark: isDark,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: FoodProvider.islandFilterChips.map((island) {
                    final isSelected =
                        _tempIsland.toLowerCase() == island.toLowerCase();
                    return _buildFilterChip(
                      label: island,
                      isSelected: isSelected,
                      isDark: isDark,
                      onSelected: () {
                        HapticFeedback.selectionClick();
                        setState(() => _tempIsland = island);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 2. FILTER KARAKTER RASA
                _buildSectionHeader(
                  title: 'Karakter Rasa',
                  icon: Icons.restaurant_menu_rounded,
                  isDark: isDark,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: FoodProvider.tasteFilterChips.map((taste) {
                    final isSelected =
                        _tempTaste.toLowerCase() == taste.toLowerCase();
                    return _buildFilterChip(
                      label: taste,
                      isSelected: isSelected,
                      isDark: isDark,
                      onSelected: () {
                        HapticFeedback.selectionClick();
                        setState(() => _tempTaste = taste);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 3. FILTER KATEGORI KULINER
                _buildSectionHeader(
                  title: 'Kategori Makanan',
                  icon: Icons.category_rounded,
                  isDark: isDark,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    'Semua',
                    'Makanan Berat',
                    'Jajanan Khas',
                    'Kue Tradisional',
                    'Seafood',
                    'Kudapan Manis',
                  ].map((category) {
                    final isSelected =
                        _tempCategory.toLowerCase() == category.toLowerCase();
                    return _buildFilterChip(
                      label: category,
                      isSelected: isSelected,
                      isDark: isDark,
                      onSelected: () {
                        HapticFeedback.selectionClick();
                        setState(() => _tempCategory = category);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // BUTTONS: RESET & TERAPKAN
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _tempIsland = 'Semua';
                            _tempTaste = 'Semua';
                            _tempCategory = 'Semua';
                          });
                          foodProvider.resetFilters();
                          Navigator.of(context).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.2)
                                : AppColors.borderLight,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Reset',
                          style: AppTypography.button.copyWith(
                            color: isDark
                                ? AppColors.textDarkPrimary
                                : AppColors.textLightPrimary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          foodProvider.applyFilters(
                            island: _tempIsland,
                            taste: _tempTaste,
                            category: _tempCategory,
                          );
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryTerracotta,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Terapkan Filter',
                              style: AppTypography.button.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$matchCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                ),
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
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    required bool isDark,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 15,
          color: isDark ? AppColors.kunyitGold : AppColors.kunyitGoldDark,
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: AppTypography.labelMedium().copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: isDark ? AppColors.warmSand : AppColors.textLightPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onSelected,
  }) {
    const activeBg = AppColors.primaryTerracotta;
    final inactiveBg = isDark
        ? AppColors.elevatedObsidian
        : AppColors.surfaceLightSecondary;
    const activeTextColor = Colors.white;
    final inactiveTextColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.textLightSecondary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? activeBg : inactiveBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryTerracotta
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : AppColors.borderLight),
              width: 1.2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primaryTerracotta.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTypography.labelSmall().copyWith(
              color: isSelected ? activeTextColor : inactiveTextColor,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
