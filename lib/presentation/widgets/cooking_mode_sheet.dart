import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/responsive_utils.dart';
import '../../data/models/food_model.dart';

/// Distraction-free kitchen companion ("Mode Masak Fokus") allowing users to
/// follow recipe steps one by one with large, comfortable typography.
class CookingModeSheet extends StatefulWidget {
  final FoodModel food;
  final int initialStep;

  const CookingModeSheet({
    super.key,
    required this.food,
    this.initialStep = 0,
  });

  static Future<void> show(
    BuildContext context, {
    required FoodModel food,
    int initialStep = 0,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CookingModeSheet(
        food: food,
        initialStep: initialStep,
      ),
    );
  }

  @override
  State<CookingModeSheet> createState() => _CookingModeSheetState();
}

class _CookingModeSheetState extends State<CookingModeSheet> {
  late int _currentStep;
  bool _showIngredients = false;

  @override
  void initState() {
    super.initState();
    _currentStep = widget.initialStep.clamp(
      0,
      widget.food.recipeSteps.isEmpty ? 0 : widget.food.recipeSteps.length - 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = widget.food.recipeSteps;
    final total = steps.length;
    final progress = total > 0 ? (_currentStep + 1) / total : 1.0;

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
                  ? Colors.white.withValues(alpha: 0.1)
                  : AppColors.borderLight,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.22)
                        : Colors.black.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTerracotta.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.soup_kitchen_rounded,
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
                          'Mode Masak Fokus',
                          style: AppTypography.titleMedium().copyWith(
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.textDarkPrimary
                                : AppColors.textLightPrimary,
                          ),
                        ),
                        Text(
                          widget.food.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall().copyWith(
                            color: AppColors.primaryTerracotta,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _showIngredients = !_showIngredients);
                    },
                    icon: Icon(
                      _showIngredients
                          ? Icons.format_list_numbered_rounded
                          : Icons.kitchen_rounded,
                      size: 16,
                      color: AppColors.kunyitGoldDark,
                    ),
                    label: Text(
                      _showIngredients ? 'Langkah' : 'Bahan',
                      style: AppTypography.labelSmall().copyWith(
                        color: isDark
                            ? AppColors.kunyitGold
                            : AppColors.kunyitGoldDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textLightSecondary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : AppColors.warmSandDark,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primaryTerracotta,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (_showIngredients)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 260),
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.food.ingredients.map((ing) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.elevatedObsidian
                                : AppColors.surfaceLightSecondary,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : AppColors.borderLight,
                            ),
                          ),
                          child: Text(
                            '• $ing',
                            style: AppTypography.bodyMedium().copyWith(
                              color: isDark
                                  ? AppColors.textDarkPrimary
                                  : AppColors.textLightPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                )
              else if (total > 0) ...[
                // Step Counter Pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTerracotta.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'LANGKAH ${_currentStep + 1} DARI $total',
                    style: AppTypography.labelSmall().copyWith(
                      color: AppColors.primaryTerracotta,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Large Easy-to-Read Instruction Card
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Container(
                    key: ValueKey(_currentStep),
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 150),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.elevatedObsidian
                          : AppColors.surfaceLightSecondary,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : AppColors.borderLight,
                      ),
                    ),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      steps[_currentStep],
                      style: AppTypography.bodyLarge().copyWith(
                        fontSize: 18,
                        height: 1.65,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.textDarkPrimary
                            : AppColors.textLightPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Navigation Controls
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _currentStep > 0
                            ? () {
                                HapticFeedback.lightImpact();
                                setState(() => _currentStep--);
                              }
                            : null,
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: const Text('Sebelumnya'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          foregroundColor: isDark
                              ? AppColors.textDarkPrimary
                              : AppColors.textLightPrimary,
                          side: BorderSide(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.18)
                                : AppColors.borderLight,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          if (_currentStep < total - 1) {
                            setState(() => _currentStep++);
                          } else {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Selamat! ${widget.food.name} siap disajikan.',
                                ),
                              ),
                            );
                          }
                        },
                        icon: Icon(
                          _currentStep < total - 1
                              ? Icons.arrow_forward_rounded
                              : Icons.check_circle_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _currentStep < total - 1
                              ? 'Langkah Berikutnya'
                              : 'Selesai Memasak',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _currentStep < total - 1
                              ? AppColors.primaryTerracotta
                              : AppColors.forestEmeraldDark,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
