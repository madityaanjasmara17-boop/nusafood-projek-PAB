import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../data/models/food_model.dart';
import '../../../widgets/cooking_mode_sheet.dart';

/// Modular detail information section for [FoodDetailScreen] (Pertemuan 11 & 12).
///
/// Organizes dish details into three clear tiers:
/// 1. Top header: dish title, island badge, and quick cooking overview strip.
/// 2. Middle metadata card: three color-coded rows (`Icons.place` red for
///    Lokasi, `Icons.calendar_month` blue for Jam Sajian, `Icons.restaurant`
///    green for Kategori) separated by a [Divider].
/// 3. Bottom narrative & interactive cards: expandable description, cultural
///    history, interactive ingredient checklist, step-by-step recipe checklist,
///    and fun fact highlight.
class DetailInfo extends StatefulWidget {
  /// Dish whose details are displayed.
  final FoodModel food;

  /// Indices of ingredients marked as ready by the user.
  final Set<int> checkedIngredients;

  /// Indices of recipe steps marked as completed by the user.
  final Set<int> completedSteps;

  /// Callback invoked when the user toggles an ingredient chip.
  final ValueChanged<int> onToggleIngredient;

  /// Callback invoked when the user toggles a recipe step.
  final ValueChanged<int> onToggleStep;

  /// Creates a [DetailInfo] section.
  const DetailInfo({
    super.key,
    required this.food,
    required this.checkedIngredients,
    required this.completedSteps,
    required this.onToggleIngredient,
    required this.onToggleStep,
  });

  @override
  State<DetailInfo> createState() => _DetailInfoState();
}

class _DetailInfoState extends State<DetailInfo> {
  bool _isDescriptionExpanded = true;

  @override
  Widget build(BuildContext context) {
    final item = widget.food;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.textDarkPrimary : AppColors.textLightPrimary;
    final secondaryText =
        isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary;
    final cardBg = isDark ? AppColors.cardObsidian : AppColors.surfaceLight;
    final elevatedBg =
        isDark ? AppColors.elevatedObsidian : AppColors.surfaceLightSecondary;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.07) : AppColors.borderLight;
    final goldAccent = isDark ? AppColors.kunyitGold : AppColors.kunyitGoldDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Info Atas: Title & Island Region Badge
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item.name,
                style: AppTypography.displaySmall().copyWith(
                  color: primaryText,
                  fontWeight: FontWeight.w800,
                  fontSize: 27,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: elevatedBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor),
              ),
              child: Text(
                item.islandRegion,
                style: AppTypography.labelSmall().copyWith(
                  color: goldAccent,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // 2. Info Tengah: Structured 3-Row Colored Icon Metadata Card (Pertemuan 11)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            border: Border.all(color: borderColor),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Column(
            children: [
              _MetadataRow(
                icon: Icons.place,
                iconColor: Colors.red,
                label: 'Lokasi',
                value: '${item.originCity}, ${item.originProvince}',
                separateColon: true,
                primaryText: primaryText,
                secondaryText: secondaryText,
              ),
              const SizedBox(height: 10),
              _MetadataRow(
                icon: Icons.calendar_month,
                iconColor: Colors.blue,
                label: 'Jam Sajian',
                value: item.servingHours,
                primaryText: primaryText,
                secondaryText: secondaryText,
              ),
              const SizedBox(height: 10),
              _MetadataRow(
                icon: Icons.restaurant_rounded,
                iconColor: Colors.green,
                label: 'Kategori',
                value: item.category,
                primaryText: primaryText,
                secondaryText: secondaryText,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Quick Scannable Overview Strip (Ingredients, Steps, Cooking Mode)
        Row(
          children: [
            Expanded(
              child: _QuickInfoPill(
                icon: Icons.kitchen_rounded,
                label: '${item.ingredients.length} Bahan',
                color: AppColors.forestEmeraldDark,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickInfoPill(
                icon: Icons.format_list_numbered_rounded,
                label: '${item.recipeSteps.length} Langkah',
                color: goldAccent,
                isDark: isDark,
              ),
            ),
            if (item.recipeSteps.isNotEmpty) ...[
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      CookingModeSheet.show(context, food: item);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryButtonGradient,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryTerracotta
                                .withValues(alpha: 0.30),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.soup_kitchen_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Mode Masak',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelSmall().copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),

        const SizedBox(height: 16),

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
                  color: AppColors.forestEmerald.withValues(
                    alpha: isDark ? 0.14 : 0.12,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.forestEmerald.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.restaurant_menu_rounded,
                      size: 13,
                      color: isDark
                          ? AppColors.forestEmeraldLight
                          : AppColors.forestEmeraldDark,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      taste,
                      style: AppTypography.labelSmall().copyWith(
                        color: isDark
                            ? AppColors.forestEmeraldLight
                            : AppColors.forestEmeraldDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
        ],

        Divider(color: borderColor, height: 1),
        const SizedBox(height: 18),

        // 3. Info Bawah: Description Card with Expand/Collapse Toggle (Pertemuan 11)
        _buildSectionCard(
          isDark: isDark,
          icon: Icons.notes_rounded,
          iconColor: goldAccent,
          title: 'Karakteristik & Sensasi Rasa',
          trailing: InkWell(
            key: const Key('detail_description_toggle'),
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                _isDescriptionExpanded = !_isDescriptionExpanded;
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                _isDescriptionExpanded ? 'Ringkas' : 'Selengkapnya',
                style: AppTypography.labelSmall().copyWith(
                  color: AppColors.primaryTerracotta,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          child: Text(
            item.description,
            maxLines: _isDescriptionExpanded ? null : 2,
            overflow: _isDescriptionExpanded
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
            style: AppTypography.bodyMedium().copyWith(
              color: secondaryText,
              height: 1.68,
              fontSize: 14,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // History & Heritage Narrative Section
        _buildSectionCard(
          isDark: isDark,
          icon: Icons.auto_stories_rounded,
          iconColor: AppColors.primaryTerracotta,
          title: 'Sejarah & Filosofi Nusantara',
          child: Text(
            item.history,
            style: AppTypography.bodyMedium().copyWith(
              color: primaryText,
              height: 1.72,
              fontSize: 14,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Interactive Ingredients Checklist Section
        if (item.ingredients.isNotEmpty) ...[
          _buildSectionCard(
            isDark: isDark,
            icon: Icons.kitchen_rounded,
            iconColor: isDark
                ? AppColors.forestEmerald
                : AppColors.forestEmeraldDark,
            title: 'Bahan Pokok & Bumbu Tradisional',
            trailing: Text(
              '${widget.checkedIngredients.length}/${item.ingredients.length} siap',
              style: AppTypography.labelSmall().copyWith(
                color: widget.checkedIngredients.isNotEmpty
                    ? AppColors.forestEmeraldDark
                    : secondaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ketuk bahan untuk menandai sudah disiapkan',
                  style: AppTypography.bodySmall().copyWith(
                    color: secondaryText,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: item.ingredients.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final ing = entry.value;
                    final isChecked = widget.checkedIngredients.contains(idx);

                    return InkWell(
                      onTap: () => widget.onToggleIngredient(idx),
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isChecked
                              ? AppColors.forestEmerald.withValues(alpha: 0.16)
                              : elevatedBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isChecked
                                ? AppColors.forestEmerald
                                : borderColor,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isChecked) ...[
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 14,
                                color: AppColors.forestEmerald,
                              ),
                              const SizedBox(width: 5),
                            ],
                            Text(
                              '• $ing',
                              style: AppTypography.bodySmall().copyWith(
                                color: isChecked ? secondaryText : primaryText,
                                decoration: isChecked
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                fontWeight: FontWeight.w500,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Interactive Traditional Recipe Steps Section
        if (item.recipeSteps.isNotEmpty) ...[
          _buildSectionCard(
            isDark: isDark,
            icon: Icons.format_list_numbered_rounded,
            iconColor: goldAccent,
            title: 'Tata Cara Penyajian & Resep',
            trailing: Text(
              '${widget.completedSteps.length}/${item.recipeSteps.length} selesai',
              style: AppTypography.labelSmall().copyWith(
                color: widget.completedSteps.length == item.recipeSteps.length
                    ? AppColors.forestEmeraldDark
                    : goldAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...item.recipeSteps.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final stepNumber = idx + 1;
                  final stepText = entry.value;
                  final isDone = widget.completedSteps.contains(idx);

                  return InkWell(
                    onTap: () => widget.onToggleStep(idx),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 2,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 26,
                            height: 26,
                            margin: const EdgeInsets.only(top: 1, right: 12),
                            decoration: BoxDecoration(
                              color: isDone
                                  ? AppColors.forestEmerald
                                  : AppColors.primaryTerracotta,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: isDone
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 15,
                                      color: Colors.white,
                                    )
                                  : Text(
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
                                color: isDone
                                    ? secondaryText.withValues(alpha: 0.7)
                                    : primaryText,
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                height: 1.55,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Vintage Fun Fact Box
        if (item.funFact != null && item.funFact!.trim().isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.cardObsidian
                  : AppColors.kunyitGoldLight.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              border: Border.all(
                color: goldAccent.withValues(alpha: 0.40),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: goldAccent.withValues(alpha: 0.08),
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
                    Icon(
                      Icons.lightbulb_rounded,
                      color: goldAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Tahukah Anda?',
                      style: AppTypography.titleMedium().copyWith(
                        color: goldAccent,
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
                    color: primaryText,
                    fontStyle: FontStyle.italic,
                    height: 1.58,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSectionCard({
    required bool isDark,
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardObsidian : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : AppColors.borderLight,
          width: 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.titleMedium().copyWith(
                    color: isDark
                        ? AppColors.textDarkPrimary
                        : AppColors.textLightPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool separateColon;
  final Color primaryText;
  final Color secondaryText;

  const _MetadataRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.separateColon = false,
    required this.primaryText,
    required this.secondaryText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 17, color: iconColor),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 86,
          child: Text(
            label,
            style: AppTypography.bodySmall().copyWith(
              color: secondaryText,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        if (separateColon) ...[
          Text(
            ': ',
            style: AppTypography.bodyMedium().copyWith(
              color: secondaryText,
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodyMedium().copyWith(
                color: primaryText,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
        ] else
          Expanded(
            child: Text(
              ': $value',
              style: AppTypography.bodyMedium().copyWith(
                color: primaryText,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickInfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;

  const _QuickInfoPill({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardObsidian : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : AppColors.borderLight,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall().copyWith(
                color: isDark
                    ? AppColors.textDarkPrimary
                    : AppColors.textLightPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
