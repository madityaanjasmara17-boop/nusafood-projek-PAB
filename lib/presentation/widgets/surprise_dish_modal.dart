import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/responsive_utils.dart';
import '../../data/models/food_model.dart';
import '../../logic/food_provider.dart';
import '../screens/detail/food_detail_screen.dart';

/// Interactive "Kocok Rasa Nusantara" surprise culinary discovery modal.
/// Solves user decision fatigue ("Bingung mau makan/masak apa hari ini?")
/// with a playful, tactile random dish roller.
class SurpriseDishModal extends StatefulWidget {
  final List<FoodModel>? customPool;
  final String title;

  const SurpriseDishModal({
    super.key,
    this.customPool,
    this.title = 'Kocok Rasa Nusantara',
  });

  static Future<void> show(
    BuildContext context, {
    List<FoodModel>? customPool,
    String title = 'Kocok Rasa Nusantara',
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SurpriseDishModal(
        customPool: customPool,
        title: title,
      ),
    );
  }

  @override
  State<SurpriseDishModal> createState() => _SurpriseDishModalState();
}

class _SurpriseDishModalState extends State<SurpriseDishModal> {
  FoodModel? _currentDish;
  bool _isShuffling = false;
  Timer? _shuffleTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _shuffleDish();
    });
  }

  @override
  void dispose() {
    _shuffleTimer?.cancel();
    super.dispose();
  }

  List<FoodModel> _getPool() {
    if (widget.customPool != null && widget.customPool!.isNotEmpty) {
      return widget.customPool!;
    }
    return context.read<FoodProvider>().allFoods;
  }

  void _shuffleDish() {
    final pool = _getPool();
    if (pool.isEmpty) return;

    HapticFeedback.mediumImpact();
    _shuffleTimer?.cancel();

    if (pool.length == 1) {
      setState(() {
        _currentDish = pool.first;
        _isShuffling = false;
      });
      return;
    }

    setState(() => _isShuffling = true);
    int ticks = 0;
    const totalTicks = 7;

    _shuffleTimer = Timer.periodic(const Duration(milliseconds: 70), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      ticks++;
      final next = (pool.toList()..shuffle()).firstWhere(
        (f) => f.id != _currentDish?.id,
        orElse: () => pool.first,
      );
      setState(() {
        _currentDish = next;
        if (ticks >= totalTicks) {
          _isShuffling = false;
          timer.cancel();
          HapticFeedback.lightImpact();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dish = _currentDish;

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
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.22)
                      : Colors.black.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryButtonGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.casino_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: AppTypography.titleMedium().copyWith(
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.textDarkPrimary
                                : AppColors.textLightPrimary,
                          ),
                        ),
                        Text(
                          'Takdir kuliner Nusantara untukmu hari ini',
                          style: AppTypography.bodySmall().copyWith(
                            color: isDark
                                ? AppColors.textDarkSecondary
                                : AppColors.textLightSecondary,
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
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              if (dish != null)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Container(
                    key: ValueKey(dish.id),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.elevatedObsidian
                          : AppColors.surfaceLightSecondary,
                      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                      border: Border.all(
                        color: AppColors.primaryTerracotta.withValues(alpha: 0.25),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Image.asset(
                                dish.imagePath,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: AppColors.deepNavySlate,
                                  child: const Center(
                                    child: Icon(
                                      Icons.restaurant_rounded,
                                      size: 48,
                                      color: AppColors.kunyitGold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.65),
                                    ],
                                    stops: const [0.45, 1.0],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryTerracotta,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  dish.islandRegion,
                                  style: AppTypography.labelSmall().copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: AppColors.kunyitGold,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      dish.rating.toStringAsFixed(1),
                                      style: AppTypography.labelSmall().copyWith(
                                        color: AppColors.kunyitGold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 14,
                              right: 14,
                              bottom: 12,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dish.name,
                                    style: AppTypography.titleLarge().copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${dish.originCity}, ${dish.originProvince}',
                                    style: AppTypography.bodySmall().copyWith(
                                      color: AppColors.kunyitGold,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dish.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodySmall().copyWith(
                                  color: isDark
                                      ? AppColors.textDarkSecondary
                                      : AppColors.textLightSecondary,
                                  height: 1.5,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: dish.tasteCharacteristics.take(3).map((t) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.forestEmerald
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      t,
                                      style: AppTypography.labelSmall().copyWith(
                                        color: isDark
                                            ? AppColors.forestEmeraldLight
                                            : AppColors.forestEmeraldDark,
                                        fontSize: 11,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 18),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isShuffling ? null : _shuffleDish,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(
                        'Kocok Lagi',
                        style: AppTypography.labelMedium().copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.textDarkPrimary
                              : AppColors.textLightPrimary,
                        ),
                      ),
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
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: (dish == null || _isShuffling)
                          ? null
                          : () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FoodDetailScreen(food: dish),
                                ),
                              );
                            },
                      icon: const Icon(Icons.menu_book_rounded, size: 18),
                      label: Text(
                        'Lihat Resep & Cerita',
                        style: AppTypography.labelMedium().copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTerracotta,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
