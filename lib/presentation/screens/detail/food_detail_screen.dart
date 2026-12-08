import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../data/models/food_model.dart';
import '../../../logic/auth_provider.dart';
import '../../../logic/favorite_provider.dart';
import '../../../logic/food_provider.dart';
import '../../widgets/cooking_mode_sheet.dart';
import '../../widgets/heart_button.dart';

/// Interactive FoodDetailScreen designed from the user's cooking & reading POV:
/// - Adaptive Light & Dark Mode hero gradient & cards
/// - Quick scannable summary bar (ingredients count, steps count, 1-tap Copy Recipe)
/// - Interactive ingredient checklist (tap to mark ready)
/// - Interactive step-by-step checklist + distraction-free "Mode Masak Fokus"
/// - Related dishes strip for continuous exploration
class FoodDetailScreen extends StatefulWidget {
  final FoodModel? food;

  const FoodDetailScreen({super.key, this.food});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  final Set<int> _checkedIngredients = <int>{};
  final Set<int> _completedSteps = <int>{};

  Future<void> _copyRecipeToClipboard(FoodModel item) async {
    HapticFeedback.lightImpact();
    final buffer = StringBuffer()
      ..writeln('${item.name} (${item.originCity}, ${item.originProvince})')
      ..writeln('Kategori: ${item.category} • Rating: ${item.rating}/5.0')
      ..writeln()
      ..writeln('Bahan-bahan:')
      ..writeln(item.ingredients.map((e) => '- $e').join('\n'))
      ..writeln()
      ..writeln('Cara Membuat:')
      ..writeln(
        item.recipeSteps
            .asMap()
            .entries
            .map((e) => '${e.key + 1}. ${e.value}')
            .join('\n'),
      )
      ..writeln()
      ..writeln('— Disalin dari Nusa Food');

    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.forestEmerald,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Resep ${item.name} disalin ke papan klip'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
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

    if (widget.food == null) {
      return Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          backgroundColor: scaffoldBg,
          title: const Text('Detail Kuliner'),
        ),
        body: Center(
          child: Text(
            'Informasi kuliner tidak ditemukan',
            style: TextStyle(color: secondaryText),
          ),
        ),
      );
    }

    final item = widget.food!;
    List<FoodModel> relatedFoods = const [];
    try {
      relatedFoods = context.read<FoodProvider>().getRelatedFoods(item, limit: 6);
    } catch (_) {}

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ResponsiveUtils.maxDetailWidth,
          ),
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
                    backgroundColor: scaffoldBg,
                    elevation: 0,
                    leading: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ClipOval(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.42),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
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
                      // Quick Copy Recipe Action
                      Padding(
                        padding: const EdgeInsets.only(right: 6.0),
                        child: ClipOval(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.40),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  width: 1,
                                ),
                              ),
                              child: IconButton(
                                tooltip: 'Salin Resep',
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                onPressed: () => _copyRecipeToClipboard(item),
                              ),
                            ),
                          ),
                        ),
                      ),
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
                              ScaffoldMessenger.of(context)
                                  .hideCurrentSnackBar();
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
                          Hero(
                            tag: 'food-image-${item.id}',
                            child: Image.asset(
                              item.imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, stack) {
                                return Container(
                                  color: cardBg,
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

                          // Adaptive smooth transition gradient
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withValues(alpha: 0.55),
                                  Colors.transparent,
                                  scaffoldBg.withValues(alpha: 0.80),
                                  scaffoldBg,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [0.0, 0.42, 0.86, 1.0],
                              ),
                            ),
                          ),

                          // Category & Rating Badges at bottom of cover
                          Positioned(
                            bottom: 16,
                            left: 20,
                            right: 20,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryTerracotta,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryTerracotta
                                            .withValues(alpha: 0.35),
                                        blurRadius: 8,
                                      ),
                                    ],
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
                                    color: Colors.black.withValues(alpha: 0.68),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.kunyitGold
                                          .withValues(alpha: 0.45),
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
                                        style:
                                            AppTypography.labelSmall().copyWith(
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
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 48),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Dish Title
                          Text(
                            item.name,
                            style: AppTypography.displaySmall().copyWith(
                              color: primaryText,
                              fontWeight: FontWeight.w800,
                              fontSize: 27,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Origin & Island Metadata
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 6,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    size: 16,
                                    color: AppColors.primaryTerracotta,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${item.originCity}, ${item.originProvince}',
                                    style: AppTypography.bodyMedium().copyWith(
                                      color: secondaryText,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: elevatedBg,
                                  borderRadius: BorderRadius.circular(8),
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
                                        CookingModeSheet.show(
                                          context,
                                          food: item,
                                        );
                                      },
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient:
                                              AppColors.primaryButtonGradient,
                                          borderRadius:
                                              BorderRadius.circular(12),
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
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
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
                                                style: AppTypography
                                                        .labelSmall()
                                                    .copyWith(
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

                          const SizedBox(height: 18),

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
                                      color: AppColors.forestEmerald
                                          .withValues(alpha: 0.35),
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
                                        style:
                                            AppTypography.labelSmall().copyWith(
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
                            const SizedBox(height: 20),
                          ],

                          // Description Section
                          _buildSectionCard(
                            isDark: isDark,
                            icon: Icons.notes_rounded,
                            iconColor: goldAccent,
                            title: 'Karakteristik & Sensasi Rasa',
                            child: Text(
                              item.description,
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
                                '${_checkedIngredients.length}/${item.ingredients.length} siap',
                                style: AppTypography.labelSmall().copyWith(
                                  color: _checkedIngredients.isNotEmpty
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
                                    children: item.ingredients
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                      final idx = entry.key;
                                      final ing = entry.value;
                                      final isChecked =
                                          _checkedIngredients.contains(idx);

                                      return InkWell(
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          setState(() {
                                            if (isChecked) {
                                              _checkedIngredients.remove(idx);
                                            } else {
                                              _checkedIngredients.add(idx);
                                            }
                                          });
                                        },
                                        borderRadius: BorderRadius.circular(10),
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 180),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 11,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isChecked
                                                ? AppColors.forestEmerald
                                                    .withValues(alpha: 0.16)
                                                : elevatedBg,
                                            borderRadius:
                                                BorderRadius.circular(10),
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
                                                  color:
                                                      AppColors.forestEmerald,
                                                ),
                                                const SizedBox(width: 5),
                                              ],
                                              Text(
                                                '• $ing',
                                                style: AppTypography.bodySmall()
                                                    .copyWith(
                                                  color: isChecked
                                                      ? secondaryText
                                                      : primaryText,
                                                  decoration: isChecked
                                                      ? TextDecoration
                                                          .lineThrough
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
                                '${_completedSteps.length}/${item.recipeSteps.length} selesai',
                                style: AppTypography.labelSmall().copyWith(
                                  color: _completedSteps.length ==
                                          item.recipeSteps.length
                                      ? AppColors.forestEmeraldDark
                                      : goldAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ...item.recipeSteps
                                      .asMap()
                                      .entries
                                      .map((entry) {
                                    final idx = entry.key;
                                    final stepNumber = idx + 1;
                                    final stepText = entry.value;
                                    final isDone =
                                        _completedSteps.contains(idx);

                                    return InkWell(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        setState(() {
                                          if (isDone) {
                                            _completedSteps.remove(idx);
                                          } else {
                                            _completedSteps.add(idx);
                                          }
                                        });
                                      },
                                      borderRadius: BorderRadius.circular(10),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 6,
                                          horizontal: 2,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              width: 26,
                                              height: 26,
                                              margin: const EdgeInsets.only(
                                                top: 1,
                                                right: 12,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isDone
                                                    ? AppColors.forestEmerald
                                                    : AppColors
                                                        .primaryTerracotta,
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
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                stepText,
                                                style:
                                                    AppTypography.bodyMedium()
                                                        .copyWith(
                                                  color: isDone
                                                      ? secondaryText
                                                          .withValues(
                                                              alpha: 0.7)
                                                      : primaryText,
                                                  decoration: isDone
                                                      ? TextDecoration
                                                          .lineThrough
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
                          if (item.funFact != null &&
                              item.funFact!.trim().isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.cardObsidian
                                    : AppColors.kunyitGoldLight
                                        .withValues(alpha: 0.45),
                                borderRadius:
                                    BorderRadius.circular(AppDimens.radiusCard),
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
                                        style: AppTypography.titleMedium()
                                            .copyWith(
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

                          // Related Dishes Horizontal Strip
                          if (relatedFoods.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            Text(
                              'Hidangan Serupa dari Nusantara',
                              style: AppTypography.titleMedium().copyWith(
                                color: primaryText,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 148,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                itemCount: relatedFoods.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (ctx, index) {
                                  final rel = relatedFoods[index];
                                  return InkWell(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              FoodDetailScreen(food: rel),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      width: 155,
                                      decoration: BoxDecoration(
                                        color: cardBg,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: borderColor),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            height: 84,
                                            width: double.infinity,
                                            child: Image.asset(
                                              rel.imagePath,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  Container(
                                                color: elevatedBg,
                                                child: const Icon(
                                                  Icons.restaurant_rounded,
                                                  color: AppColors.kunyitGold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  rel.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      AppTypography.labelMedium()
                                                          .copyWith(
                                                    color: primaryText,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  rel.originProvince,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      AppTypography.bodySmall()
                                                          .copyWith(
                                                    color: secondaryText,
                                                    fontSize: 10.5,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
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
